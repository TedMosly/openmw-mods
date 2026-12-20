-- Reads mwscript global variables for the player script (only global scripts can). Used by quest starts whose
-- starting dialogue is gated on a global (data/start_fixes.lua requireGlobals).
-- Request: core.sendGlobalEvent('WayfinderGetGlobals', { player = <player>, names = { 'vampclan', ... } })
-- Answer:  player:sendEvent('WayfinderGlobals', { values = { vampclan = 2, ... } })  (unreadable names are left out)
local world = require('openmw.world')
local types = require('openmw.types')

-- One fixed cell and one named container. Never change its contents.
local tower = {
  en = 'ghostgate, tower of dusk lower level',
  de = 'geisterpforte, turm der abenddämmerung, untere ebene',
  fr = 'la porte des ames, tour du crépuscule, niveau inférieur',
}
local function readChest(locale)
  local cell = world.getCellByName(tower[locale] or tower.en)
  if not cell then
    return
  end
  for _, chest in ipairs(cell:getAll(types.Container)) do
    if chest.recordId == 'de_p_chest_02salynsaret' and chest.enabled ~= false then
      local inv = types.Container.inventory(chest)
      return {
        glass_dagger_enamor = inv:countOf('glass_dagger_enamor') > 0,
        bk_enamor = inv:countOf('bk_enamor') > 0,
      }
    end
  end
end

local ritual = require('scripts.wayfinder.logic.isobel').new(world)
return {
  engineHandlers = { onUpdate = ritual.update, onLoad = ritual.reset },
  eventHandlers = {
    WayfinderIsobel = ritual.request,
    WayfinderFindBerries = function(req)
      require('scripts.wayfinder.logic.belladonna').read(world, types, req)
    end,
    WayfinderReadSalyn = function(req)
      if
        type(req) ~= 'table'
        or not req.player
        or req.player ~= world.players[1]
        or type(req.seq) ~= 'number'
      then
        return
      end
      local ok, contents = pcall(readChest, req.locale)
      req.player:sendEvent('WayfinderSalyn', { seq = req.seq, contents = ok and contents or false })
    end,
    WayfinderGetGlobals = function(req)
      if type(req) ~= 'table' or type(req.names) ~= 'table' then
        return
      end
      local okV, valid = pcall(function()
        return req.player and req.player:isValid()
      end)
      if not okV or not valid then
        return
      end
      local okG, vars = pcall(function()
        return world.mwscript.getGlobalVariables(req.player)
      end)
      local values = {}
      if okG and vars then
        for _, name in ipairs(req.names) do
          if type(name) == 'string' then
            local ok, v = pcall(function()
              return vars[name]
            end)
            if ok and type(v) == 'number' then
              values[name] = v
            end
          end
        end
      end
      req.player:sendEvent('WayfinderGlobals', { values = values, seq = req.seq })
    end,
  },
}
