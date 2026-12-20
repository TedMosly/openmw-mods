-- Objective declutter for the quest window (pure Lua 5.1).
-- The resolver lists prerequisites (derived entries and explicit `prereq_of` objectives) BEFORE their parent.
-- Result: { primary = objective|nil, subs = prerequisites of the primary, alts = merged other ways to advance }.
local M = {}

local function isMain(o)
  return not o.derived and not o.prereqOf
end

---@param objectives table[]
function M.group(objectives)
  local res = { primary = nil, subs = {}, alts = {} }
  local pIdx
  for i, o in ipairs(objectives) do
    if isMain(o) then
      pIdx = i
      break
    end
  end
  pIdx = pIdx or #objectives
  if #objectives == 0 then
    return res
  end
  res.primary = objectives[pIdx]
  for i = 1, pIdx - 1 do
    res.subs[#res.subs + 1] = objectives[i]
  end
  -- display order of the current step: while the parent waits for a prerequisite, the actionable prerequisite
  -- (one with a target) is listed above it and is the highlighted current step
  res.rows = {}
  local lead
  if res.primary.waiting then
    for _, o in ipairs(res.subs) do
      if not o.waiting and not o.gold then
        lead = lead or o
        if o.targets and #o.targets > 0 then
          lead = o
          break
        end
      end
    end
  end
  if lead then
    res.rows[#res.rows + 1] = { o = lead, role = 'primary' }
    res.rows[#res.rows + 1] = { o = res.primary, role = 'then' }
    for _, o in ipairs(res.subs) do
      if o ~= lead then
        res.rows[#res.rows + 1] = { o = o, role = 'sub' }
      end
    end
  else
    res.rows[#res.rows + 1] = { o = res.primary, role = 'primary' }
    for _, o in ipairs(res.subs) do
      res.rows[#res.rows + 1] = { o = o, role = 'sub' }
    end
  end
  local seen = {}
  for i = pIdx + 1, #objectives do
    local o = objectives[i]
    if isMain(o) then
      local k = (o.action or '') .. '|' .. (o.hint or '') .. '|' .. (o.targetName or '')
      if not seen[k] then
        seen[k] = true
        res.alts[#res.alts + 1] = o
      end
    end
  end
  return res
end

--- Alternatives to show: at most `cap` unless `all`.
function M.visibleAlts(alts, all, cap)
  local n = all and #alts or math.min(cap or 3, #alts)
  local out = {}
  for i = 1, n do
    out[i] = alts[i]
  end
  return out, #alts - n
end

return M
