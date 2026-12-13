-- Shared test helper: run from the project root (`luajit tests/test_x.lua`).
package.path = './mod/?.lua;./tests/?.lua;' .. package.path
local H = { passed = 0, failed = 0 }
--- Locale of the generated data the suites run against (WF_LOCALE, default en) and its module prefix.
H.locale = os.getenv('WF_LOCALE') or 'en'
H.dataPrefix = 'scripts.wayfinder.data.' .. H.locale .. '.'
local sources = require('scripts.wayfinder.data.locales').sources
H.mainland = false
for _, plugin in ipairs(sources.en) do
  if plugin:lower() == 'tr_mainland.esm' then
    H.mainland = true
  end
end
function H.eq(a, b, msg)
  if a == b then
    H.passed = H.passed + 1
  else
    H.failed = H.failed + 1
    print(string.format('FAIL %s: expected %s, got %s', msg or '?', tostring(b), tostring(a)))
  end
end
function H.near(a, b, eps, msg)
  H.eq(
    math.abs(a - b) <= (eps or 1e-6),
    true,
    (msg or '?') .. ' (' .. tostring(a) .. ' vs ' .. tostring(b) .. ')'
  )
end
function H.ok(v, msg)
  H.eq(not not v, true, msg)
end
function H.done(name)
  print(string.format('%s: %d passed, %d failed', name, H.passed, H.failed))
  if H.failed > 0 then
    os.exit(1)
  end
end
function H.data()
  local Data = require('scripts.wayfinder.logic.data')
  return Data.new({ prefix = 'fixtures.' })
end
return H
