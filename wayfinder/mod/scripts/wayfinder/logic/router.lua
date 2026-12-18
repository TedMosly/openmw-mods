-- Wayfinder router: multi-target Dijkstra over data/world.lua. Pure Lua 5.1, no openmw.* requires, no globals.
--
--   local router = Router.new(world)
--   local route  = router:route(from, targets, opts)            -- one shot
--   local st     = router:start(from, targets, opts)            -- incremental
--   repeat local done, route = router:route_step(st, 400) until done
--
-- from    = { space=, x=, y=, z= }
-- targets = { { space=, x=, y=, z=, id=<anything> }, ... }
-- opts    = { allow_travel=true, allow_teleport=true, has_item=function(id) -> bool,
--             blocked={ [node]=true } (nodes whose actions are not usable: door missing in game, or out of walking reach),
--             max_expansions=N, walk_waypoints=false (also emit exterior "walk" steps for road nodes),
--             lock_base=1500, lock_per_level=40 (cost penalty added when leaving through a locked door
--             without owning its key), direct_max=8000 }
-- result  = nil, reason  |  { cost=, target=, steps={ {kind=,space=,x=,y=,z=,node=,ref=,label=,node_label=,lock=,to_space=,
--             to_node=,requires=}, ... }, expansions= }
-- Step kinds: "door" | "travel" | "teleport" (do something at x,y,z in `space`) and "walk" (the final step: go to the
-- target; with walk_waypoints also intermediate exterior waypoints). steps[1] is always what to head for next.

local Heap = require('scripts.wayfinder.logic.heap')

local Router = {}
Router.__index = Router

local sqrt, floor = math.sqrt, math.floor

local CS = 2048 -- exterior spatial hash cell size
local WALK_LAND = 1.15 -- start/target link factor in the exterior (same as the generator's off-road factor)
local LINK_K = 6
local LINK_RADIUS = 8000
local LINK_FALLBACK_K = 4

local function dist3(ax, ay, az, bx, by, bz)
  local dx, dy, dz = ax - bx, ay - by, az - bz
  return sqrt(dx * dx + dy * dy + dz * dz)
end

function Router.new(world)
  assert(type(world) == 'table' and world.node_space, 'Router.new: world table expected')
  local self = setmetatable({}, Router)
  self.world = world
  self.n = #world.node_space
  -- exterior spatial hash (nodes of "@ext"); built once
  local grid = {}
  local ext = world.space_nodes['@ext'] or {}
  local nx, ny = world.node_x, world.node_y
  for _, i in ipairs(ext) do
    local key = floor(nx[i] / CS) * 65536 + floor(ny[i] / CS)
    local b = grid[key]
    if not b then
      b = {}
      grid[key] = b
    end
    b[#b + 1] = i
  end
  self.grid = grid
  local nb = 0
  for _ in pairs(grid) do
    nb = nb + 1
  end
  self.nbuckets = nb
  return self
end

--- k nearest exterior nodes within `maxd` of (x,y,z): returns array of {node, distance}, nearest first.
function Router:nearest_ext(x, y, z, k, maxd)
  local w, grid = self.world, self.grid
  local nx, ny, nz = w.node_x, w.node_y, w.node_z
  local cx, cy = floor(x / CS), floor(y / CS)
  local r = math.ceil(maxd / CS)
  local out = {}
  local function scan(b)
    for _, j in ipairs(b) do
      local d = dist3(x, y, z, nx[j], ny[j], nz[j])
      if d <= maxd then
        out[#out + 1] = { j, d }
      end
    end
  end
  if (2 * r + 1) * (2 * r + 1) > self.nbuckets then
    -- huge radius (fallback for points far from every node): scan every bucket instead of every grid cell
    for _, b in pairs(grid) do
      scan(b)
    end
  else
    for ax = cx - r, cx + r do
      for ay = cy - r, cy + r do
        local b = grid[ax * 65536 + ay]
        if b then
          scan(b)
        end
      end
    end
  end
  table.sort(out, function(a, b)
    if a[2] ~= b[2] then
      return a[2] < b[2]
    end
    return a[1] < b[1]
  end)
  for i = #out, k + 1, -1 do
    out[i] = nil
  end
  return out
end

local function links_for(self, p)
  -- returns array of {node, distance}; widened (and flagged) when nothing is near
  local found = self:nearest_ext(p.x, p.y, p.z, LINK_K, LINK_RADIUS)
  if #found > 0 then
    return found, false
  end
  return self:nearest_ext(p.x, p.y, p.z, LINK_FALLBACK_K, 1e9), true
end

-- ------------------------------------------------------------------------------------------------ search
local function relax(st, v, d, u, kind, k)
  local dist = st.dist
  local old = dist[v]
  if old == nil or d < old then
    dist[v] = d
    st.prev[v] = u
    st.pkind[v] = kind
    st.pk[v] = k
    st.heap:push(d, v)
  end
end

function Router:start(from, targets, opts)
  opts = opts or {}
  local w = self.world
  local st = {
    router = self,
    from = from,
    targets = targets,
    opts = opts,
    heap = Heap.new(),
    dist = {},
    prev = {},
    pkind = {},
    pk = {},
    expansions = 0,
    done = false,
    result = nil,
    reason = nil,
    max_exp = opts.max_expansions or 400000,
    allow_travel = opts.allow_travel ~= false,
    allow_teleport = opts.allow_teleport ~= false,
    has_item = opts.has_item or function()
      return false
    end,
    blocked = opts.blocked,
    lock_base = opts.lock_base or 1500,
    lock_per_level = opts.lock_per_level or 40,
    tspace = {},
    tlinks = {},
    far = false,
  }
  local n = self.n
  st.n = n
  if not from or not from.space or not w.space_nodes[from.space] and not w.spaces[from.space] then
    st.done, st.reason = true, 'unknown start space'
    return st
  end
  local direct_max = opts.direct_max or 8000
  local fx, fy, fz = from.x, from.y, from.z or 0
  -- target links
  for ti, t in ipairs(targets) do
    local tz = t.z or 0
    if t.space == '@ext' then
      local ls, far = links_for(self, { x = t.x, y = t.y, z = tz })
      if far then
        st.far = true
      end
      for _, l in ipairs(ls) do
        local lk = st.tlinks[l[1]]
        if not lk then
          lk = {}
          st.tlinks[l[1]] = lk
        end
        lk[#lk + 1] = { ti, l[2] * WALK_LAND }
      end
    else
      local lst = st.tspace[t.space]
      if not lst then
        lst = {}
        st.tspace[t.space] = lst
      end
      lst[#lst + 1] = ti
    end
    -- direct walk in the same space (virtual start -> virtual target)
    if t.space == from.space then
      local d = dist3(fx, fy, fz, t.x, t.y, tz)
      if t.space ~= '@ext' or d < direct_max then
        relax(st, n + ti, d, 0, 'walk', 0)
      end
    end
  end
  -- start links
  if from.space == '@ext' then
    local ls, far = links_for(self, { x = fx, y = fy, z = fz })
    if far then
      st.far = true
    end
    for _, l in ipairs(ls) do
      relax(st, l[1], l[2] * WALK_LAND, 0, 'walk', 0)
    end
  else
    local lst = w.space_nodes[from.space]
    if lst then
      local nx, ny, nz = w.node_x, w.node_y, w.node_z
      for _, i in ipairs(lst) do
        relax(st, i, dist3(fx, fy, fz, nx[i], ny[i], nz[i]), 0, 'walk', 0)
      end
    end
  end
  if st.heap:size() == 0 then
    st.done, st.reason = true, 'start space has no nodes and no direct target'
  end
  return st
end

local function build_result(st, tv, cost)
  local w = st.router.world
  local n = st.n
  local ti = tv - n
  local target = st.targets[ti]
  -- chain of nodes from start to target
  local chain = {}
  local v = tv
  while v ~= 0 do
    chain[#chain + 1] = v
    v = st.prev[v]
  end
  -- chain[#chain] is the first real node (or the virtual target if the walk was direct)
  local steps = {}
  local walk_wp = st.opts.walk_waypoints
  for idx = #chain, 1, -1 do
    local node = chain[idx]
    if node <= n then
      local nxt = chain[idx - 1]
      local kind = st.pkind[nxt] -- edge kind node -> nxt
      if kind == 'door' or kind == 'travel' or kind == 'teleport' then
        local k = st.pk[nxt]
        local label = w.edge_label and w.edge_label[node] and w.edge_label[node][k] or nil
        if not label then
          label = w.node_label[node] or nil
        end
        local req = w.edge_req and w.edge_req[node] and w.edge_req[node][k] or nil
        steps[#steps + 1] = {
          kind = kind,
          space = w.node_space[node],
          x = w.node_x[node],
          y = w.node_y[node],
          z = w.node_z[node],
          node = node,
          ref = w.node_ref[node] or nil,
          label = label,
          node_label = w.node_label[node] or nil,
          lock = w.node_lock[node],
          to_space = w.node_space[nxt],
          to_node = nxt,
          requires = req,
        }
      elseif walk_wp and w.node_kind[node] ~= 'door' and w.node_space[node] == '@ext' and nxt ~= nil then
        steps[#steps + 1] = {
          kind = 'walk',
          space = '@ext',
          x = w.node_x[node],
          y = w.node_y[node],
          z = w.node_z[node],
          node = node,
          ref = w.node_ref[node] or nil,
          label = w.node_label[node] or nil,
        }
      end
    end
  end
  steps[#steps + 1] = {
    kind = 'walk',
    space = target.space,
    x = target.x,
    y = target.y,
    z = target.z or 0,
    id = target.id,
    target = true,
  }
  return { cost = cost, target = target, steps = steps, expansions = st.expansions, far_link = st.far or nil }
end

--- Advance the search by at most `budget` node expansions. Returns done, result (result nil when no route).
function Router:route_step(st, budget)
  if st.done then
    return true, st.result, st.reason
  end
  budget = budget or 200
  local w = self.world
  local n = st.n
  local heap, dist = st.heap, st.dist
  local edges, walk, node_lock = w.edges, w.walk, w.node_lock
  local nspace, nx, ny, nz = w.node_space, w.node_x, w.node_y, w.node_z
  local space_nodes = w.space_nodes
  local edge_req = w.edge_req
  local has_item = st.has_item
  local targets = st.targets
  while budget > 0 do
    local d, u = heap:pop()
    if not d then
      st.done, st.reason = true, 'no route'
      return true, nil, st.reason
    end
    if d <= dist[u] then
      if u > n then
        st.done = true
        st.result = build_result(st, u, d)
        return true, st.result
      end
      budget = budget - 1
      st.expansions = st.expansions + 1
      if st.expansions > st.max_exp then
        st.done, st.reason = true, 'max_expansions exceeded'
        return true, nil, st.reason
      end
      local sp = nspace[u]
      -- 1. actions (doors, travel, teleports)
      local e = edges[u]
      if e then
        local lock_pen = 0
        local lk = node_lock[u]
        if lk and not (lk.key and has_item(lk.key)) then
          lock_pen = st.lock_base + (lk.level or 0) * st.lock_per_level
        end
        local k = 0
        for i = 1, #e, 3 do
          k = k + 1
          local kind = e[i + 2]
          local ok = true
          if kind == 'travel' then
            ok = st.allow_travel
          elseif kind == 'teleport' then
            ok = st.allow_teleport
          end
          if ok then
            local req = edge_req and edge_req[u] and edge_req[u][k]
            if req and not has_item(req) then
              ok = false
            end
          end
          -- an action the player can't use right now: a door missing or disabled in the game (a building not built
          -- yet), or a door/NPC in a part of the interior the navmesh says can't be walked to
          if ok and st.blocked and st.blocked[u] then
            ok = false
          end
          if ok then
            relax(st, e[i], d + e[i + 1] + (kind == 'door' and lock_pen or 0), u, kind, k)
          end
        end
      end
      -- 2. walking
      if sp == '@ext' then
        local wk = walk[u]
        if wk then
          for i = 1, #wk, 2 do
            relax(st, wk[i], d + wk[i + 1], u, 'walk', 0)
          end
        end
        local tl = st.tlinks[u]
        if tl then
          for _, l in ipairs(tl) do
            relax(st, n + l[1], d + l[2], u, 'walk', 0)
          end
        end
      else
        local ux, uy, uz = nx[u], ny[u], nz[u]
        local lst = space_nodes[sp]
        for _, v in ipairs(lst) do
          if v ~= u then
            relax(st, v, d + dist3(ux, uy, uz, nx[v], ny[v], nz[v]), u, 'walk', 0)
          end
        end
        local tl = st.tspace[sp]
        if tl then
          for _, ti in ipairs(tl) do
            local t = targets[ti]
            relax(st, n + ti, d + dist3(ux, uy, uz, t.x, t.y, t.z or 0), u, 'walk', 0)
          end
        end
      end
    end
  end
  return false
end

function Router:route(from, targets, opts)
  local st = self:start(from, targets, opts)
  local _done, res, reason = self:route_step(st, 1e9)
  return res, reason or st.reason
end

-- ------------------------------------------------------------------------------------------------ text
local function npc_of(label)
  return label and label:match('%((.-)%)%s*$')
end

--- Human summary: array of strings, one per step. `names` (optional) maps target id -> display name.
function Router.describe(route, names)
  local out = {}
  if not route then
    return out
  end
  for _, s in ipairs(route.steps) do
    local txt
    if s.kind == 'door' then
      local lab = s.label or 'the door'
      if s.to_space == '@ext' then
        txt = 'Leave through Door to ' .. lab
      else
        txt = 'Enter ' .. lab
      end
      if s.lock then
        txt = txt
          .. string.format(
            ' (locked, level %d%s)',
            s.lock.level or 0,
            s.lock.key and names and names[s.lock.key] and (', key: ' .. names[s.lock.key]) or ''
          )
      end
    elseif s.kind == 'travel' then
      local who = npc_of(s.node_label)
      txt = 'Take the ' .. (s.label or 'ride') .. (who and (' (' .. who .. ')') or '')
    elseif s.kind == 'teleport' then
      txt = s.label or 'Use the teleport'
      if s.requires and names and names[s.requires] then
        txt = txt .. ' (needs ' .. names[s.requires] .. ')'
      end
    else
      local nm = s.id ~= nil and names and names[s.id] or nil
      if s.target then
        txt = 'Go to ' .. (nm or 'the destination')
      else
        txt = 'Walk to ' .. (s.label or 'the next waypoint')
      end
    end
    out[#out + 1] = txt
  end
  return out
end

return Router
