-- Path display state machine (pure Lua 5.1).
-- mode: 'spell' (path only while Wayfinder's Sight is active), 'always', 'off'.
-- Produces a fade alpha (0..1) so dots fade in on cast and fade out when the effect ends.
local M = {}
M.__index = M

function M.new(opts)
  opts = opts or {}
  return setmetatable({
    fadeIn = opts.fadeIn or 0.4,
    fadeOut = opts.fadeOut or 1.2,
    alpha = 0,
    want = false,
    prevSpell = false,
  }, M)
end

---@return number alpha
---@return boolean want
---@return "cast"|"expired"|nil edge
function M:update(dt, mode, spellActive)
  local edge
  spellActive = spellActive and true or false
  if spellActive ~= self.prevSpell then
    if mode == 'spell' then
      edge = spellActive and 'cast' or 'expired'
    end
    self.prevSpell = spellActive
  end
  local want = (mode == 'always') or (mode == 'spell' and spellActive)
  self.want = want
  if want then
    self.alpha = math.min(1, self.alpha + dt / self.fadeIn)
  else
    self.alpha = math.max(0, self.alpha - dt / self.fadeOut)
  end
  return self.alpha, want, edge
end

--- 'off' | 'fadingIn' | 'on' | 'fadingOut'
function M:state()
  if self.want then
    return self.alpha >= 1 and 'on' or 'fadingIn'
  end
  return self.alpha <= 0 and 'off' or 'fadingOut'
end

return M
