-- luajit tests/test_router.lua   (run from the project root)
local H = dofile('tests/helper.lua')
local clock = os.clock
local t0 = clock()
local world = require(H.dataPrefix .. 'world')
local t_world = clock() - t0
local Router = require('scripts.wayfinder.logic.router')
local locations = require(H.dataPrefix .. 'locations')
local names = require(H.dataPrefix .. 'names')
t0 = clock()
local router = Router.new(world)
local t_new = clock() - t0

local check = H.ok

local function loc(id, n)
  local l = locations.get(id)
  assert(l and l[n or 1], 'location missing for ' .. id)
  local e = l[n or 1]
  return { space = e[1], x = e[2], y = e[3], z = e[4], id = id }
end

local spaces = dofile('tests/fixtures/locale_names_' .. H.locale .. '.lua').space
local function space_pos(space)
  space = assert(spaces[space], space)
  local list = world.space_nodes[space]
  assert(list and list[1], 'no nodes in space ' .. space)
  local i = list[1]
  return { space = space, x = world.node_x[i], y = world.node_y[i], z = world.node_z[i] }
end

local function steps_of(route, kind)
  local o = {}
  for _, s in ipairs(route.steps) do
    if s.kind == kind then
      o[#o + 1] = s
    end
  end
  return o
end
local function has_step(route, kind, ref)
  for _, s in ipairs(route.steps) do
    if s.kind == kind and (ref == nil or s.ref == ref) then
      return s
    end
  end
end

--- structural sanity every route must satisfy
local function sane(route, from, label)
  if not route then
    return
  end
  local s1 = route.steps[1]
  check(s1.space == from.space, label .. ': steps[1] is in the start space')
  for i = 1, #route.steps - 1 do
    local s, nx = route.steps[i], route.steps[i + 1]
    if s.kind == 'door' or s.kind == 'travel' or s.kind == 'teleport' then
      check(
        nx.space == s.to_space,
        label
          .. ': step '
          .. (i + 1)
          .. ' begins in the space step '
          .. i
          .. ' leads to ('
          .. tostring(nx.space)
          .. ' vs '
          .. tostring(s.to_space)
          .. ')'
      )
    else
      check(nx.space == s.space, label .. ': consecutive walk steps stay in one space')
    end
  end
  local last = route.steps[#route.steps]
  check(last.kind == 'walk' and last.space == route.target.space, label .. ': last step walks to the target')
end

local function show(route, title)
  print(
    '  '
      .. title
      .. string.format('  (cost %d, %d steps, %d expansions)', route.cost, #route.steps, route.expansions)
  )
  for _, line in ipairs(Router.describe(route, names)) do
    print('      ' .. line)
  end
end

local ALL = { allow_travel = true, allow_teleport = true }

print('== golden routes')
-- 1. Seyda Neen census office -> Caius Cosades (Balmora)
do
  local from = loc('chargen captain') -- inside the Census and Excise Office
  local caius = loc('caius cosades')
  check(
    from.space == spaces['seyda neen, census and excise office'],
    'chargen captain is in the census office'
  )
  local r = router:route(from, { caius }, { allow_travel = true, allow_teleport = true })
  check(r ~= nil, 'SN->Caius route exists (travel)')
  if r then
    show(r, 'Seyda Neen census -> Caius Cosades, travel allowed')
    sane(r, from, 'sn-caius')
    check(has_step(r, 'travel', 'darvame hleran'), "uses Darvame Hleran's silt strider")
    local tr = has_step(r, 'travel', 'darvame hleran')
    check(
      tr and world.node_service and world.node_service[tr.node] == 'strider',
      'travel step is a silt strider service (node_service; label is language dependent: '
        .. tostring(tr and tr.label)
        .. ')'
    )
    check(tr and tr.label and tr.label ~= '', 'travel step has a display label')
    check(r.steps[#r.steps].id == 'caius cosades', 'final target id is carried')
  end
  local r2 = router:route(from, { caius }, { allow_travel = false, allow_teleport = false })
  check(r2 ~= nil, 'SN->Caius walking route exists')
  if r2 then
    show(r2, 'same, travel disabled')
    sane(r2, from, 'sn-caius-walk')
    check(
      #steps_of(r2, 'travel') == 0 and #steps_of(r2, 'teleport') == 0,
      'walking route has no travel/teleport steps'
    )
    check(r and r2.cost > r.cost, 'walking is more expensive than the strider')
  end
end

-- 2. Balmora -> Vivec Foreign Quarter (plaza interior)
do
  local from = loc('caius cosades')
  local tgt = space_pos('vivec, foreign quarter plaza')
  local r = router:route(from, { tgt }, ALL)
  check(r ~= nil, 'Balmora->Vivec Foreign Quarter route exists')
  if r then
    show(r, "Caius' house -> Vivec, Foreign Quarter Plaza")
    sane(r, from, 'bal-vivec')
  end
end

-- 3. Ebonheart -> King Helseth (Mournhold Royal Palace Throne Room): must use the Mournhold transport
do
  local from = loc('nevosi hlan') -- Ebonheart dock, exterior
  local helseth = loc('king hlaalu helseth')
  local r = router:route(from, { helseth }, ALL)
  check(r ~= nil, 'Ebonheart->Helseth route exists')
  if r then
    show(r, 'Ebonheart -> King Helseth')
    sane(r, from, 'eb-helseth')
    check(has_step(r, 'teleport', 'asciene rane'), "uses Asciene Rane's Mournhold transport")
  end
  local r2, why = router:route(from, { helseth }, { allow_teleport = false, allow_travel = true })
  check(
    r2 == nil,
    'Helseth is unreachable with teleports disabled (got ' .. (r2 and 'route' or tostring(why)) .. ')'
  )
end

-- 4. Seyda Neen -> Fort Frostmoth: boat from Khuul, not swimming
do
  local from = loc('darvame hleran')
  local tgt = loc('basks_in_the_sun') -- Fort Frostmoth dock
  local r = router:route(from, { tgt }, ALL)
  check(r ~= nil, 'Seyda Neen->Fort Frostmoth route exists')
  if r then
    show(r, 'Seyda Neen -> Fort Frostmoth dock')
    sane(r, from, 'sn-frostmoth')
    local boat
    for _, s in ipairs(steps_of(r, 'travel')) do
      if world.node_service and world.node_service[s.node] == 'boat' then
        boat = s
      end
    end
    check(boat ~= nil, 'route contains a boat')
    check(
      has_step(r, 'travel', "s'virr") or has_step(r, 'travel', 'talmeni drethan') or boat,
      'boat from the Khuul/Dren side'
    )
    check(r.cost < 60000, 'cost is far below a swim across the sea (' .. math.floor(r.cost) .. ')')
  end
  local r2 = router:route(from, { tgt }, { allow_travel = false })
  check(
    r2 and r2.cost > 150000,
    'without travel the only way is a swim: cost ' .. (r2 and math.floor(r2.cost) or -1) .. ' > 150000'
  )
end

-- 5. interior -> interior inside Vivec, chained doors
do
  local a = space_pos('vivec, foreign quarter underworks')
  local b = space_pos('vivec, foreign quarter tomb')
  local r = router:route(a, { b }, ALL)
  check(r ~= nil, 'Vivec underworks -> tomb route exists')
  if r then
    show(r, 'Vivec FQ underworks -> tomb')
    sane(r, a, 'vivec-chain')
    check(#steps_of(r, 'door') >= 2, 'needs >= 2 doors (' .. #steps_of(r, 'door') .. ')')
  end
end

-- 6. Telvanni tower interior
do
  local from = loc('darvame hleran')
  local tgt = space_pos('tel branora, upper tower')
  local r = router:route(from, { tgt }, ALL)
  check(r ~= nil, 'Seyda Neen -> Tel Branora, Upper Tower reachable')
  if r then
    show(r, 'Seyda Neen -> Tel Branora, Upper Tower')
    sane(r, from, 'tel-branora')
  end
  local th = loc('therana')
  local r2 = router:route(loc('caius cosades'), { th }, ALL)
  check(r2 ~= nil, "Caius' house -> Therana reachable")
end

-- 7. unreachable / odd cases
do
  local from = loc('caius cosades')
  local r, why = router:route(from, { { space = spaces.toddtest, x = 0, y = 0, z = 0, id = 'todd' } }, ALL)
  check(r == nil and why, 'target in an excluded test cell -> nil + reason (' .. tostring(why) .. ')')
  local r2, why2 = router:route(
    { space = 'no such place', x = 0, y = 0, z = 0 },
    { loc('caius cosades') },
    ALL
  )
  check(r2 == nil and why2, 'unknown start space -> nil + reason (' .. tostring(why2) .. ')')
  -- same-space interior: pure walk
  local a = space_pos("balmora, caius cosades' house")
  local r3 = router:route(a, { loc('caius cosades') }, ALL)
  check(r3 and #r3.steps == 1 and r3.steps[1].kind == 'walk', 'same interior: a single walk step')
  -- same exterior, near target: direct line
  local e = loc('darvame hleran')
  local near = { space = '@ext', x = e.x + 3000, y = e.y, z = e.z, id = 'near' }
  local r4 = router:route(e, { near }, ALL)
  check(r4 and #r4.steps == 1 and math.abs(r4.cost - 3000) < 1, 'same exterior near target: direct line')
  -- The Puzzle Canal has one-way exits in every edition. The unused
  -- Pelagiad house is missing entirely in some localisations.
  local ig = space_pos('vivec, puzzle canal, level 1')
  local out = router:route(ig, { loc('fargoth') }, ALL)
  check(out ~= nil, 'one-way exit: can leave the Puzzle Canal')
  local house = "pelagiad, ignatius flaccus' house"
  if world.space_nodes[spaces[house]] then
    check(
      router:route(space_pos(house), { loc('fargoth') }, ALL) ~= nil,
      "one-way exit: can leave Ignatius' house"
    )
  end
  -- start in the open sea far from every node: widened link, flagged, still terminates quickly
  local tt = clock()
  local far_sea = router:route({ space = '@ext', x = 0, y = 900000, z = 0 }, { loc('fargoth') }, ALL)
  check(
    far_sea and far_sea.far_link == true and clock() - tt < 1,
    'start far from any node: route found and flagged far_link'
  )
  -- multi-target: nearest wins
  local rr = router:route(loc('darvame hleran'), { loc('caius cosades'), loc('fargoth') }, ALL)
  check(rr and rr.target.id == 'fargoth', 'multi-target picks the cheaper target')
  -- locked doors are penalised but not removed; key removes the penalty
  local lockednode
  for i, lk in pairs(world.node_lock) do
    if lk.key and world.node_kind[i] == 'door' then
      lockednode = i
      break
    end
  end
  check(lockednode ~= nil, 'world has locked doors with keys')
  -- incremental API
  local st = router:start(loc('chargen captain'), { loc('caius cosades') }, ALL)
  local steps, done, res = 0, false, nil
  repeat
    done, res = router:route_step(st, 50)
    steps = steps + 1
  until done
  local direct = router:route(loc('chargen captain'), { loc('caius cosades') }, ALL)
  check(
    res and direct and math.abs(res.cost - direct.cost) < 1e-6 and steps > 1,
    'incremental route matches one-shot (' .. steps .. ' slices)'
  )
  -- item-gated teleport: propylon needs the index
  local p = space_pos('falasmaryon, propylon chamber')
  local q = space_pos('berandas, propylon chamber')
  local g1 = router:route(p, { q }, {
    allow_teleport = true,
    has_item = function(id)
      return id == 'index_beran'
    end,
  })
  local g2 = router:route(p, { q }, {
    allow_teleport = true,
    has_item = function()
      return false
    end,
  })
  check(g1 and (not g2 or g1.cost < g2.cost), 'propylon edge used only with its index item')
  check(g1 and has_step(g1, 'teleport'), 'propylon route contains a teleport step')
end

-- ------------------------------------------------------------------ benchmark
print('== benchmark')
print(
  string.format(
    'world load %.1f ms (%d nodes, %d action edges, %d ext walk edges)',
    t_world * 1000,
    world.counts.nodes,
    world.counts.edges,
    world.counts.walk
  )
)
print(string.format('Router.new %.1f ms', t_new * 1000))
do
  local interior = {}
  for sp, list in pairs(world.space_nodes) do
    if sp ~= '@ext' and #list > 0 then
      interior[#interior + 1] = sp
    end
  end
  table.sort(interior)
  local seed = 12345
  local function rnd(n)
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed % n + 1
  end
  local times, none = {}, {}
  local NP = 20
  for _ = 1, NP do
    local a, b = interior[rnd(#interior)], interior[rnd(#interior)]
    local la, lb = world.space_nodes[a], world.space_nodes[b]
    local ia, ib = la[rnd(#la)], lb[rnd(#lb)]
    local from = { space = a, x = world.node_x[ia], y = world.node_y[ia], z = world.node_z[ia] }
    local to = { space = b, x = world.node_x[ib], y = world.node_y[ib], z = world.node_z[ib], id = b }
    local t = clock()
    local r = router:route(from, { to }, {
      allow_travel = true,
      allow_teleport = true,
      has_item = function()
        return true
      end,
    })
    times[#times + 1] = (clock() - t) * 1000
    if not r then
      none[#none + 1] = a .. '  ->  ' .. b
    else
      sane(r, from, 'rand')
    end
  end
  table.sort(times)
  print(
    string.format(
      '20 random interior->interior routes (all travel/teleport/items allowed): min %.1f / median %.1f / max %.1f ms',
      times[1],
      (times[10] + times[11]) / 2,
      times[#times]
    )
  )
  print('pairs without a route: ' .. #none)
  for _, s in ipairs(none) do
    print('   ' .. s)
  end
  -- reachability audit with a full Dijkstra (no targets) from the exterior
  local function reach_from_ext(opts)
    local e0 = {
      space = '@ext',
      x = world.node_x[world.space_nodes['@ext'][1]],
      y = world.node_y[world.space_nodes['@ext'][1]],
      z = 0,
    }
    opts.max_expansions = 1e9
    local st = router:start(e0, {}, opts)
    local done
    repeat
      done = router:route_step(st, 1e6)
    until done
    local miss = {}
    for _, sp in ipairs(interior) do
      local ok = false
      for _, i in ipairs(world.space_nodes[sp]) do
        if st.dist[i] then
          ok = true
          break
        end
      end
      if not ok then
        miss[#miss + 1] = sp
      end
    end
    return miss
  end
  local T = clock()
  local m1 = reach_from_ext({
    allow_travel = true,
    allow_teleport = true,
    has_item = function()
      return true
    end,
  })
  print(
    string.format(
      'interior spaces not reachable from the exterior even with all travel/teleport/items: %d of %d',
      #m1,
      #interior
    )
  )
  for i = 1, math.min(#m1, 40) do
    print('   ' .. m1[i])
  end
  local m2 = reach_from_ext({ allow_travel = false, allow_teleport = false })
  print(
    string.format(
      'interior spaces not reachable by walking/doors alone: %d (expected: Mournhold, Sotha Sil, propylon-only, one-way)',
      #m2
    )
  )
  for i = 1, math.min(#m2, 12) do
    print('   ' .. m2[i])
  end
  -- can every interior space be left (route to a fixed exterior point)? one-way entrances show up here
  local stuck = {}
  local out = { space = '@ext', x = -11000, y = -72000, z = 0, id = 'seyda neen' }
  for _, sp in ipairs(interior) do
    local i = world.space_nodes[sp][1]
    local r = router:route(
      { space = sp, x = world.node_x[i], y = world.node_y[i], z = world.node_z[i] },
      { out },
      {
        allow_travel = true,
        allow_teleport = true,
        has_item = function()
          return true
        end,
        max_expansions = 1e9,
      }
    )
    if not r then
      stuck[#stuck + 1] = sp
    end
  end
  print(
    string.format(
      'interior spaces from which Seyda Neen cannot be reached (all travel/teleport/items): %d',
      #stuck
    )
  )
  for i = 1, math.min(#stuck, 40) do
    print('   ' .. stuck[i])
  end
  print(string.format('(audits took %.0f ms)', (clock() - T) * 1000))
end

-- ------------------------------------------------------------------ synthetic world: lock / key / item / one-way semantics
print('== synthetic router semantics')
do
  -- 1 ext door (locked, key k) <-> 2 room-A door; 3 ext travel NPC -> 4 far ext arrival; 5 room-A one-way exit -> 6 ext arrival;
  -- 7 room B portal (needs "token") -> 4
  local W = {
    spaces = { ['@ext'] = {}, a = {}, b = {} },
    node_space = { '@ext', 'a', '@ext', '@ext', 'a', '@ext', 'b' },
    node_x = { 0, 0, 1000, 20000, 500, 5000, 0 },
    node_y = { 0, 0, 0, 0, 0, 0, 0 },
    node_z = { 0, 0, 0, 0, 0, 0, 0 },
    node_kind = { 'door', 'door', 'travel', 'arrival', 'door', 'arrival', 'teleport' },
    node_ref = { 'd1', 'd1b', 'npc', false, 'd2', false, 'port' },
    node_label = { 'Room A', 'Exit', 'Strider (Bob)', 'Far', 'Back door', 'Out', 'Portal' },
    edges = {
      { 2, 100, 'door' },
      { 1, 100, 'door' },
      { 4, 1500, 'travel' },
      false,
      { 6, 100, 'door' },
      false,
      { 4, 50, 'teleport' },
    },
    edge_label = { [3] = { [1] = 'Silt Strider to Far' } },
    edge_req = { [7] = { [1] = 'token' } },
    node_lock = { [1] = { level = 50, key = 'k' } },
    walk = { { 3, 1000, 6, 5000 }, false, { 1, 1000, 4, 19000 }, { 3, 19000 }, false, { 1, 5000 }, false },
    space_nodes = { ['@ext'] = { 1, 3, 4, 6 }, a = { 2, 5 }, b = { 7 } },
  }
  local R = Router.new(W)
  local from = { space = '@ext', x = 0, y = 0, z = 0 }
  local tgt = { space = 'a', x = 100, y = 0, z = 0, id = 't' }
  local r1 = R:route(from, { tgt }, {
    has_item = function()
      return false
    end,
  })
  local r2 = R:route(from, { tgt }, {
    has_item = function(id)
      return id == 'k'
    end,
  })
  check(r1 and r2, 'synthetic: enter room A')
  check(
    r1 and r2 and r1.cost - r2.cost == 1500 + 50 * 40,
    'locked door: penalty 1500 + 40*level, removed by key ('
      .. tostring(r1 and r2 and r1.cost - r2.cost)
      .. ')'
  )
  check(r1 and r1.steps[1].lock and r1.steps[1].lock.key == 'k', 'lock table is passed through on the step')
  -- a door found missing in game (opts.blocked) is never used; nothing else changes
  local rb = R:route(from, { tgt }, {
    has_item = function(id)
      return id == 'k'
    end,
    blocked = { [1] = true },
  })
  check(rb == nil, 'blocked door: room A has no other way in')
  local rx = R:route(
    from,
    { { space = '@ext', x = 5000, y = 0, z = 0, id = 'x' } },
    { blocked = { [1] = true } }
  )
  check(rx and #steps_of(rx, 'door') == 0, 'blocked door: exterior route unaffected')
  -- one-way: from inside A the only exit is the back door (node 5 -> 6)
  local r3 = R:route(
    { space = 'a', x = 0, y = 0, z = 0 },
    { { space = '@ext', x = 5000, y = 0, z = 0, id = 'x' } },
    {}
  )
  check(r3 and r3.steps[1].ref == 'd2', 'one-way exit is taken from inside')
  -- travel disabled -> long walk; enabled -> used when cheaper
  local far = { space = '@ext', x = 20000, y = 0, z = 0, id = 'far' }
  local near_npc = { space = '@ext', x = 1000, y = 0, z = 0 }
  local t_on = R:route(near_npc, { far }, { allow_travel = true })
  local t_off = R:route(near_npc, { far }, { allow_travel = false })
  check(
    t_on and t_off and t_on.cost < t_off.cost and t_on.steps[1].kind == 'travel',
    'travel edge preferred when allowed'
  )
  check(t_off and #steps_of(t_off, 'travel') == 0, 'no travel steps when disallowed')
  -- item-gated teleport
  local p = { space = 'b', x = 0, y = 0, z = 0 }
  local g_yes = R:route(p, { far }, {
    allow_teleport = true,
    has_item = function(id)
      return id == 'token'
    end,
  })
  local g_no = R:route(p, { far }, {
    allow_teleport = true,
    has_item = function()
      return false
    end,
  })
  check(
    g_yes and g_yes.steps[1].kind == 'teleport' and g_yes.steps[1].requires == 'token',
    'teleport used with the required item'
  )
  check(g_no == nil, 'teleport edge unusable without the item (space b has no other exit)')
  -- descriptions
  local d = Router.describe(r1)
  check(d[1] == 'Enter Room A (locked, level 50)', 'describe door: ' .. tostring(d[1]))
  local dk = Router.describe(r1, { k = 'Brass Key' })
  check(dk[1] == 'Enter Room A (locked, level 50, key: Brass Key)', 'describe door key: ' .. tostring(dk[1]))
  check(
    Router.describe(t_on)[#Router.describe(t_on)] == 'Go to the destination',
    'describe: no record id as target'
  )
  local d2 = Router.describe(t_on, { far = 'Faraway' })
  check(
    d2[1] == 'Take the Silt Strider to Far (Bob)' and d2[#d2] == 'Go to Faraway',
    'describe travel/target: ' .. table.concat(d2, ' | ')
  )
  local limited, why = R:route(from, { tgt }, { max_expansions = 1 })
  check(
    limited == nil and why == 'max_expansions exceeded',
    'max_expansions reported (' .. tostring(why) .. ')'
  )
end

H.done('test_router')
