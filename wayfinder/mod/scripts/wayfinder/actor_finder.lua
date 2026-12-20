-- Track a bounded set of recently active references. Reading a reference's
-- current cell also follows an actor teleported away by a quest script.
-- getAll loads an inactive cell, so only query documented quest destinations.
local world = require('openmw.world')
local types = require('openmw.types')
local locales = require('scripts.wayfinder.data.locales')
local Locale = require('scripts.wayfinder.logic.locale')
local ActorPlaces = require('scripts.wayfinder.logic.actorplaces')
local placesByLocale = {}
for _, code in ipairs(locales.available) do
  local prefix = Locale.prefix(code)
  if not require(prefix .. 'meta').fallback then
    placesByLocale[code] = ActorPlaces.merge(
      require(prefix .. 'actor_places'),
      require('scripts.wayfinder.data.actor_place_fixes')
    )
  end
end

local recent, cursor, capacity = {}, 1, 1024
local function remember(actor)
  recent[cursor] = { id = actor.recordId, actor = actor }
  cursor = cursor % capacity + 1
end

local function describe(actor, id)
  if not actor:isValid() or actor.recordId ~= id then
    return
  end
  local cell, p = actor.cell, actor.position
  if not cell or not p then
    return
  end
  return {
    id = id,
    found = true,
    isExterior = cell.isExterior,
    name = cell.name or '',
    x = p.x,
    y = p.y,
    z = p.z,
    disabled = not actor.enabled,
    dead = types.Actor.isDead(actor),
  }
end

local function find(id, places)
  local fallback
  local function consider(actor)
    local ok, result = pcall(describe, actor, id)
    if ok and result then
      if not result.disabled and not result.dead then
        return result
      end
      fallback = fallback or result
    end
  end
  for _, actor in ipairs(world.activeActors) do
    if actor.recordId == id then
      local result = consider(actor)
      if result then
        return result
      end
    end
  end
  for i = 1, #recent do
    local entry = recent[(cursor - i - 1) % #recent + 1]
    if entry.id == id then
      local result = consider(entry.actor)
      if result then
        return result
      end
    end
  end
  for _, name in ipairs(places[id] or {}) do
    local ok, actors = pcall(function()
      return world.getCellByName(name):getAll(types.NPC)
    end)
    if ok then
      for _, actor in ipairs(actors) do
        local result = consider(actor)
        if result then
          return result
        end
      end
    end
  end
  return fallback
end

return {
  engineHandlers = {
    onActorActive = remember,
    onLoad = function()
      recent, cursor = {}, 1
    end,
  },
  eventHandlers = {
    WayfinderFindActor = function(req)
      if type(req) ~= 'table' or type(req.id) ~= 'string' or req.player ~= world.players[1] then
        return
      end
      local id = req.id:lower()
      local ok, result = pcall(find, id, placesByLocale[req.locale] or placesByLocale[locales.default])
      local reply = ok and result or { id = id, found = false }
      reply.epoch = req.epoch
      req.player:sendEvent('WayfinderActorFound', reply)
    end,
  },
}
