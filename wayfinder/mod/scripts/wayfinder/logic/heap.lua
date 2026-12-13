-- Binary min-heap keyed by (priority, insertion sequence): deterministic for equal priorities.
-- Pure Lua 5.1, no globals.
local Heap = {}
Heap.__index = Heap

function Heap.new()
  return setmetatable({ n = 0, seq = 0, pri = {}, sq = {}, val = {} }, Heap)
end

function Heap:size()
  return self.n
end

function Heap:push(priority, value)
  local pri, sq, val = self.pri, self.sq, self.val
  local n = self.n + 1
  self.n = n
  local s = self.seq + 1
  self.seq = s
  local i = n
  while i > 1 do
    local p = (i - (i % 2)) / 2
    local pp = pri[p]
    if pp < priority or (pp == priority and sq[p] < s) then
      break
    end
    pri[i], sq[i], val[i] = pp, sq[p], val[p]
    i = p
  end
  pri[i], sq[i], val[i] = priority, s, value
end

--- Returns priority, value of the smallest entry (nil when empty).
function Heap:pop()
  local n = self.n
  if n == 0 then
    return nil
  end
  local pri, sq, val = self.pri, self.sq, self.val
  local rp, rv = pri[1], val[1]
  local lp, ls, lv = pri[n], sq[n], val[n]
  pri[n], sq[n], val[n] = nil, nil, nil
  n = n - 1
  self.n = n
  if n > 0 then
    local i = 1
    while true do
      local c = i * 2
      if c > n then
        break
      end
      if c < n then
        local a, b = pri[c], pri[c + 1]
        if b < a or (b == a and sq[c + 1] < sq[c]) then
          c = c + 1
        end
      end
      local cp = pri[c]
      if lp < cp or (lp == cp and ls < sq[c]) then
        break
      end
      pri[i], sq[i], val[i] = cp, sq[c], val[c]
      i = c
    end
    pri[i], sq[i], val[i] = lp, ls, lv
  end
  return rp, rv
end

return Heap
