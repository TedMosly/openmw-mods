-- Quest discovery against the generated data (skipped when places/starts are absent). WF_LOCALE=en|ru.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local Places = require('scripts.wayfinder.logic.places')
local Discover = require('scripts.wayfinder.logic.discover')
local data = Data.new({ prefix = H.dataPrefix })
if not (data:places() and data:starts()) then
  print('test_discover_real: no places/starts data, skipped')
  return
end
local t0 = os.clock()
local starts = data:starts()
local pl = Places.new(data)
H.ok(pl:enabled(), 'places enabled')
local st = State.new({ data = data })
st:resync({})
local disc = Discover.new({ data = data, state = st, places = pl })
H.ok(disc:enabled(), 'discover enabled')

-- Fargoth's ring: unstarted, available, in Seyda Neen, start objective talks to fargoth
local census = require('fixtures.locale_names_' .. H.locale).space['seyda neen, census and excise office']
local startArea = assert(pl:areaOf(census), 'census office area')
local f = st:unstartedGroup('ms_fargothring')
H.ok(f, 'fargoth ring unstarted')
H.eq(f.status, 'available', 'fargoth available')
H.eq(starts.ms_fargothring.area, startArea, 'start area')
H.eq(pl:areaName(startArea) ~= nil and pl:areaName(startArea) ~= '', true, 'area has a name')
H.eq(disc:placeOf(f), startArea, 'placeOf')
local ids = {}
for _, g in ipairs(disc:hereUnstarted(startArea, true)) do
  ids[g.id] = true
end
H.ok(ids.ms_fargothring, 'listed as available in Seyda Neen')
H.ok(st:select('ms_fargothring'), 'selectable')
local ctx = {
  space = '@ext',
  from = { space = '@ext', x = 0, y = 0, z = 0 },
  stageOf = function(id)
    return st:stageOf(id)
  end,
  count = function()
    return 0
  end,
}
local list = Resolver.new(data):resolve(st:selectedGroup(), ctx)
H.ok(#list >= 1, 'start objectives resolved')
H.eq(list[1].action, 'talk', 'talk objective')
H.eq(list[1].targets[1] and list[1].targets[1].id, 'fargoth', 'targets fargoth')
H.eq(
  disc:placeOf(f),
  pl:areaOf(list[1].targets[1].space, list[1].targets[1].x, list[1].targets[1].y) or disc:placeOf(f),
  'marker area matches'
)

-- a gated quest: locked until its gate stage
local gid, gate
for k, s in pairs(starts) do
  if k == 'a1_2_antabolisinformant' then
    gid, gate = k, s.gates[1]
  end
end
H.ok(gate, 'a1_2 has a gate')
local u = st:unstartedGroup(gid)
H.eq(u.status, 'locked', 'main step locked')
H.ok(#u.locked > 0 and u.locked[1].name ~= '', 'locked names the gate quest')
H.eq(st:select(gid), false, 'locked is not selectable')
st:resync({ [gate.id] = { stage = gate.value, started = true, finished = false } })
H.eq(
  st:unstartedGroup(gid) and st:unstartedGroup(gid).status,
  'available',
  'available once the gate stage is reached'
)

-- every start: places exist, resolve never errors, by-place covers all
local noObj, noTargets, badArea, errors = 0, 0, 0, 0
local s2 = State.new({ data = data })
s2:resync({})
local d2 = Discover.new({ data = data, state = s2 })
local res = Resolver.new(data)
local all = s2:unstartedGroups()
H.ok(#all > 100, 'groups listed')
for _, g in ipairs(all) do
  local s = starts[g.id]
  if s.area and not pl:area(s.area) then
    badArea = badArea + 1
  end
  for _, a in ipairs(s.areas or {}) do
    if not pl:area(a) then
      badArea = badArea + 1
    end
  end
  local ok, objs = pcall(res.resolve, res, g, {
    space = '@ext',
    stageOf = function()
      return 0
    end,
    count = function()
      return 0
    end,
  })
  if not ok then
    errors = errors + 1
    if errors < 4 then
      print('ERR', g.id, objs)
    end
  elseif #objs == 0 then
    noObj = noObj + 1
  else
    local has = false
    for _, o in ipairs(objs) do
      if o.targets and #o.targets > 0 then
        has = true
      end
    end
    if not has then
      noTargets = noTargets + 1
    end
  end
end
H.eq(errors, 0, 'no resolve errors on unstarted groups')
H.eq(badArea, 0, 'all start areas exist in places')
print(string.format('unstarted=%d without start objectives=%d without targets=%d', #all, noObj, noTargets))
local tree = d2:byPlace(all)
local sum = 0
for _, r in ipairs(tree) do
  sum = sum + r.total
end
H.eq(sum, #all, 'by-place buckets hold every quest once')
local sm = d2:summary()
H.eq(sm.total, sm.notStarted, 'nothing started -> everything not started')

-- toast count == "available" in the here-view area header, for every area
local mism = 0
for _, a in
  ipairs((function()
    local t = {}
    for k in pairs(data:places().areas) do
      t[#t + 1] = k
    end
    return t
  end)())
do
  local n = #d2:hereUnstarted(a, true)
  if n > 0 then
    local av = 0
    for _, r in
      ipairs(d2:byPlace(
        (function()
          local l = {}
          for _, g in ipairs(all) do
            if d2:isHere(g, a) then
              l[#l + 1] = g
            end
          end
          return l
        end)(),
        a
      ))
    do
      for _, ar in ipairs(r.areas) do
        if ar.key == a then
          av = ar.counts.avail
        end
      end
    end
    if av ~= n then
      mism = mism + 1
    end
  end
end
H.eq(mism, 0, 'toast count equals header available count in every area')

-- active quests at every stage: current areas never error
local n, bad = 0, 0
local s3 = State.new({ data = data })
local d3 = Discover.new({ data = data, state = s3 })
for gid3, info in pairs(data:index().groups) do
  for _, qid in ipairs(info.ids) do
    local q = data:quest(qid)
    for stage in pairs(q and q.stages or {}) do
      s3:resync({ [qid] = { stage = stage, started = true, finished = false } })
      local g = s3.groups[gid3] or s3.groups[qid]
      if g then
        n = n + 1
        local ok = pcall(d3.currentAreas, d3, g)
        if not ok then
          bad = bad + 1
        end
      end
    end
  end
end
H.eq(bad, 0, 'currentAreas never errors')
print(string.format('checked %d active stages; total %.2fs', n, os.clock() - t0))
H.done('test_discover_real')
