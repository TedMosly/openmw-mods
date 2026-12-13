-- Reads mwscript global variables for the player script (only global scripts can). Used by quest starts whose
-- starting dialogue is gated on a global (data/start_fixes.lua requireGlobals).
-- Request: core.sendGlobalEvent('WayfinderGetGlobals', { player = <player>, names = { 'vampclan', ... } })
-- Answer:  player:sendEvent('WayfinderGlobals', { values = { vampclan = 2, ... } })  (unreadable names are left out)
local world = require('openmw.world')

return {
  eventHandlers = {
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
      req.player:sendEvent('WayfinderGlobals', { values = values })
    end,
  },
}
