local H = dofile('tests/helper.lua')
local P = require('scripts.wayfinder.logic.profiles')
for _, row in ipairs({
  { 'wf_custom', false, true, true, 'spell', false },
  { 'wf_minimal', false, false, false, 'off', false },
  { 'wf_explorer', false, false, false, 'off', false },
  { 'wf_classic', true, true, false, 'spell', true },
  { 'wf_full', true, true, true, 'always', true },
}) do
  local cfg = {
    guidanceProfile = row[1],
    enableCompass = false,
    enableMarker = true,
    showSecondary = true,
    pathMode = 'spell',
    notifyHere = false,
  }
  P.apply(cfg)
  for i, k in ipairs({ 'enableCompass', 'enableMarker', 'showSecondary', 'pathMode', 'notifyHere' }) do
    H.eq(cfg[k], row[i + 1], row[1] .. ' ' .. k)
  end
end
local state = require('scripts.wayfinder.logic.state').new({ data = H.data() })
state:resync({})
local disc = require('scripts.wayfinder.logic.discover').new({ data = H.data(), state = state })
local done, total = disc:regionProgress('r:west gash region')
H.eq(total, 1, 'multiple starts counted once')
H.eq(done, 0, 'before completion')
state.groups.a1_1_findspymaster = { finished = true }
H.eq(disc:regionProgress('r:west gash region'), 1, 'after completion')
H.eq(disc:regionProgress(nil), 0, 'no region')
H.done('profiles')
