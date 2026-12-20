-- Only requested after a conversation with the correct NPC, once the game
-- has had a chance to apply its own greeting script. No passive repairs.
local types = require('openmw.types')
local core = require('openmw.core')
local M = {}
local aux = 'bm_wolfgiver_a'
local berries = 'ingred_belladonna_01'
local isobel = 'glenmoril_witch_cave_3'

function M.greeting(e)
  return e
      and e.type == 'greeting'
      and e.actor
      and e.actor:isValid()
      and e.actor.recordId == isobel
      and e.actor
    or nil
end

local function eligible(p, a)
  if
    not p
    or not a
    or not p:isValid()
    or not a:isValid()
    or a.recordId ~= isobel
    or not a.enabled
    or not a.cell
    or not p.cell
    or a.cell.isExterior
    or p.cell.isExterior
    or a.cell.name ~= p.cell.name
    or types.Actor.isDead(a)
    or types.Actor.isDead(p)
  then
    return
  end
  local x, y = p.position, a.position
  if (x.x - y.x) ^ 2 + (x.y - y.y) ^ 2 + (x.z - y.z) ^ 2 > 512 ^ 2 then
    return
  end
  local quests = types.Player.quests(p)
  local main, hand = quests.bm_wolfgiver, quests[aux]
  if
    main
    and main.started
    and not main.finished
    and main.stage == 70
    and hand
    and not hand.finished
    and hand.stage == 0
  then
    return hand
  end
end

-- Check the installed journal, not a localised sentence or Wayfinder's own
-- manual checkmarks. A missing record must never cost a player an item.
local function handInId()
  local rec = core.dialogue.journal.records[aux]
  if rec then
    for _, info in pairs(rec.infos) do
      if info.questStage == 10 and not info.isQuestName then
        return info.id
      end
    end
  end
end

function M.new(world)
  local pending
  local function check(p, a, verify)
    if p ~= world.players[1] then
      return
    end
    -- Journal writes may be applied by the engine on a later frame.
    -- Do not report success or reissue the write while it is outstanding.
    if verify and verify.status then
      local q = types.Player.quests(p)[aux]
      return q and q.stage == 10 and verify.status or 'wait'
    end
    local hand = eligible(p, a)
    if not hand then
      return
    end
    local entry = handInId()
    if not entry then
      return 'failed'
    end
    if not verify then
      local history = types.Player.journal(p).journalTextEntries
      for i = #history, 1, -1 do
        local line = history[i]
        if line.questId and line.questId:lower() == aux and line.id == entry then
          -- A reset index with an existing entry: never duplicate its text.
          hand.stage = 10
          return 'restored'
        end
      end
    end
    local dest = types.Actor.inventory(a)
    local have = dest:countOf(berries)
    if have > 0 then
      hand:addJournalEntry(10, a)
      return verify and 'given' or 'restored'
    end
    if verify then
      return 'wait'
    end
    if have ~= 0 then
      return 'failed'
    end
    local inv = types.Actor.inventory(p)
    local item = inv:find(berries)
    if not item then
      return 'missing'
    end
    if item.recordId ~= berries or item.count < 1 then
      return 'failed'
    end
    if item.count > 1 then
      item = item:split(1)
    end
    item:moveInto(dest)
    -- Recheck the receiving inventory on subsequent updates. Never retry
    -- the transfer, even if an engine update takes more than one frame.
    pending = { player = p, actor = a, left = 4 }
  end

  local function run(p, a, verify)
    local ok, status = pcall(check, p, a, verify)
    if not ok then
      print('[Wayfinder] Isobel: ' .. tostring(status))
      status = 'failed'
    end
    if (status == 'given' or status == 'restored') and not (verify and verify.status) then
      pending = { player = p, actor = a, left = 5, status = status }
      return
    end
    if status == 'wait' then
      if verify.left > 1 then
        verify.left = verify.left - 1
        pending = verify
        return
      end
      status = 'failed'
    end
    if status and p and p == world.players[1] and p:isValid() then
      p:sendEvent('WayfinderIsobelResult', status)
    end
  end

  return {
    request = function(req)
      if not pending and type(req) == 'table' and req.player == world.players[1] then
        run(req.player, req.actor)
      end
    end,
    update = function()
      if not pending then
        return
      end
      local v = pending
      pending = nil
      run(v.player, v.actor, v)
    end,
    reset = function()
      pending = nil
    end,
  }
end

return M
