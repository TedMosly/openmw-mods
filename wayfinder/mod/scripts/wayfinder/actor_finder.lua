-- Finds where a quest actor is now, anywhere in the world. Only global scripts can look into cells that are not
-- loaded, so the player script asks here when an actor is missing from the spot the data gives for it.
-- The search walks world.cells within a per-frame budget of objects looked at, so it never stalls the game.
-- An enabled, living copy ends the search at once; a disabled or dead copy is kept only as a fallback, because a
-- script often disables the old copy of an actor and enables another one elsewhere.
-- Request:  core.sendGlobalEvent('WayfinderFindActor', { player = <player>, id = '<record id>' })
-- Answer:   player:sendEvent('WayfinderActorFound', { id, found, isExterior, name, x, y, z, disabled, dead })
local world = require('openmw.world')
local types = require('openmw.types')

local OBJECTS_PER_FRAME = 1500 -- actors looked at per frame (a busy exterior cell has a few dozen)
local MAX_CELLS_PER_FRAME = 40
local queue, job = {}, nil

local function isActor(obj)
  local ok, r = pcall(function() return types.NPC.objectIsInstance(obj) or types.Creature.objectIsInstance(obj) end)
  return ok and r
end

local function status(obj)
  local okE, enabled = pcall(function() return obj.enabled end)
  local okD, dead = pcall(function() return isActor(obj) and types.Actor.isDead(obj) end)
  return okE and enabled == false or false, okD and dead or false
end

local function answer(player, id, obj)
  local okV, valid = pcall(function() return player and player:isValid() end)
  if not okV or not valid then return end
  if not obj then
    player:sendEvent('WayfinderActorFound', { id = id, found = false })
    return
  end
  local okC, cell = pcall(function() return obj.cell end)
  local okP, p = pcall(function() return obj.position end)
  if not okC or not cell or not okP or not p then
    player:sendEvent('WayfinderActorFound', { id = id, found = false })
    return
  end
  local disabled, dead = status(obj)
  player:sendEvent('WayfinderActorFound', {
    id = id, found = true, isExterior = cell.isExterior or false, name = cell.name or '',
    x = p.x, y = p.y, z = p.z, disabled = disabled, dead = dead,
  })
end

--- Look at one actor: returns 'best' (enabled and alive) or 'fallback' when it is the wanted record.
local function judge(obj, id)
  local okR, rid = pcall(function() return obj.recordId end)
  if not okR or rid ~= id then return nil end
  local disabled, dead = status(obj)
  if not disabled and not dead then return 'best' end
  return 'fallback'
end

local function start(req)
  local fallback = nil
  -- loaded cells first: cheap, and the actor is often nearby
  local okA, active = pcall(function() return world.activeActors end)
  if okA and active then
    for _, a in ipairs(active) do
      local j = judge(a, req.id)
      if j == 'best' then answer(req.player, req.id, a); return nil end
      if j == 'fallback' and not fallback then fallback = a end
    end
  end
  local ok, cells = pcall(function() return world.cells end)
  if not ok or not cells then answer(req.player, req.id, fallback); return nil end
  local okN, n = pcall(function() return #cells end)
  if not okN or not n or n == 0 then answer(req.player, req.id, fallback); return nil end
  return { player = req.player, id = req.id, cells = cells, i = 1, n = n, fallback = fallback }
end

--- Scan cells until the frame budget is spent. Returns true when the job is finished (answer sent).
local function step(j)
  local budget, done = OBJECTS_PER_FRAME, 0
  while j.i <= j.n and budget > 0 and done < MAX_CELLS_PER_FRAME do
    local okC, cell = pcall(function() return j.cells[j.i] end)
    j.i, done = j.i + 1, done + 1
    if okC and cell then
      for _, kind in ipairs({ types.NPC, types.Creature }) do
        local okL, list = pcall(function() return cell:getAll(kind) end)
        if okL and list then
          local okN, n = pcall(function() return #list end)
          n = okN and n or 0
          budget = budget - n
          for k = 1, n do
            local o = list[k]
            local verdict = o and judge(o, j.id)
            if verdict == 'best' then answer(j.player, j.id, o); return true end
            if verdict == 'fallback' and not j.fallback then j.fallback = o end
          end
        end
      end
    end
  end
  if j.i > j.n then answer(j.player, j.id, j.fallback); return true end
  return false
end

return {
  engineHandlers = {
    onUpdate = function()
      if not job then
        local req = table.remove(queue, 1)
        if not req then return end
        local okS, j = pcall(start, req)
        if not okS then answer(req.player, req.id, nil); return end
        job = j
        if not job then return end
      end
      local ok, finished = pcall(step, job)
      if not ok then
        -- an engine error must not leave the player waiting: answer with what we have and move on
        answer(job.player, job.id, job.fallback)
        job = nil
      elseif finished then
        job = nil
      end
    end,
  },
  eventHandlers = {
    WayfinderFindActor = function(req)
      if type(req) ~= 'table' or type(req.id) ~= 'string' then return end
      req.id = req.id:lower()
      if job and job.id == req.id then return end
      for _, q in ipairs(queue) do if q.id == req.id then return end end
      if #queue >= 16 then return end -- never pile up: the player asks again later
      queue[#queue + 1] = req
    end,
  },
}
