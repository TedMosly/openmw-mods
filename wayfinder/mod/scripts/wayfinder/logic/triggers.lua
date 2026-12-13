-- Non-keyboard trigger state machine (pure Lua 5.1, no openmw.* requires).
-- Covers:
--   1. Settings menu quick-action button counters (ignores startup baseline and group Reset -> 0).
--   2. Zero-cost Wayfinder's Guide spell trigger (immediate removal + rising-edge fallback).
--   3. Built-in Journal UI integration (overlay buttons vs direct replacement + toggle-close).
local M = {}
M.__index = M

M.ACTIONS = {
  { key = 'actOpenLog', action = 'openLog', label = 'btn_action_open' },
  { key = 'actOpenHere', action = 'openHere', label = 'btn_action_open' },
  { key = 'actNextQuest', action = 'nextQuest', label = 'btn_action_switch' },
  { key = 'actPrevQuest', action = 'prevQuest', label = 'btn_action_switch' },
}

function M.new()
  local seen = {}
  for _, a in ipairs(M.ACTIONS) do
    seen[a.key] = 0
  end
  return setmetatable({ seen = seen, guideActive = false, pendingOpen = nil }, M)
end

-- Close Options first so its dismissal cannot also close the new quest window.
-- Quest cycling stays in Options. The last window request wins until gameplay resumes.
function M:onMenuAction(action, worldPaused)
  if action ~= 'openLog' and action ~= 'openHere' then
    return action
  end
  self.pendingOpen = worldPaused and action or nil
  return worldPaused and 'closeAll' or action
end

--- Flush any deferred Settings-menu window open once the game unpauses after closing MainMenu / Options.
--- @return string|nil ('openLog' | 'openHere' | nil)
function M:flushPendingOpen(worldPaused)
  if not self.pendingOpen or worldPaused then
    return nil
  end
  local act = self.pendingOpen
  self.pendingOpen = nil
  return act
end

--- Record persisted storage values at startup so previous-session counters never fire on load.
function M:seedActions(values)
  values = values or {}
  for _, a in ipairs(M.ACTIONS) do
    self.seen[a.key] = tonumber(values[a.key]) or 0
  end
end

--- Return newly clicked action names since the last poll; ignores group Reset (value == 0 or <= seen).
function M:pollActions(values)
  values = values or {}
  local fired = {}
  for _, a in ipairs(M.ACTIONS) do
    local v = tonumber(values[a.key]) or 0
    local prev = self.seen[a.key] or 0
    self.seen[a.key] = v
    if v > prev and v > 0 then
      fired[#fired + 1] = a.action
    end
  end
  return fired
end

--- Whether Wayfinder's Guide should be kept in the player's spellbook for `mode`
--- ('guide_quests' | 'guide_here' | 'guide_off').
function M.wantGuideSpell(mode)
  return mode == 'guide_quests' or mode == 'guide_here'
end

--- Handle Wayfinder's Guide spell active state.
--- When `wasRemoved` is true (activeSpell removed immediately), the next cast can trigger on the very next poll;
--- otherwise rising-edge gating prevents repeated firing while the short effect expires.
--- @return string|nil ('openLog' | 'openHere' | nil)
function M:onGuideSpell(mode, isActive, wasRemoved)
  local active = isActive and true or false
  if not M.wantGuideSpell(mode) then
    self.guideActive = active
    return nil
  end
  if not active then
    self.guideActive = false
    return nil
  end
  if self.guideActive then
    return nil
  end
  self.guideActive = not (wasRemoved and true or false)
  return (mode == 'guide_here') and 'openHere' or 'openLog'
end

--- Decide what `UiModeChanged` should do for the built-in Journal integration.
--- @param journalMode string 'journal_button' | 'journal_replace' | 'journal_here' | 'journal_off'
--- @param newUiMode string|nil e.g. 'Journal', 'Interface', nil
--- @param wasLogOpen boolean whether Wayfinder's quest window was open right before this mode change
--- @return string ('openLog' | 'openHere' | 'closeAll' | 'showBar' | 'hideBar')
function M.onJournalUiMode(journalMode, newUiMode, wasLogOpen)
  if newUiMode == 'Journal' then
    if journalMode == 'journal_replace' then
      return wasLogOpen and 'closeAll' or 'openLog'
    elseif journalMode == 'journal_here' then
      return wasLogOpen and 'closeAll' or 'openHere'
    elseif journalMode == 'journal_button' then
      return 'showBar'
    end
  end
  return 'hideBar'
end

return M
