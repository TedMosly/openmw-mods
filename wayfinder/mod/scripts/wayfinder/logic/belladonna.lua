-- TES3 Bloodmoon: the ingredient is rolled inside the mature plant, not
-- placed as a loose world object. Never resolve a levelled list to inspect it.
local B = {}
local item, plant = 'ingred_belladonna_01', 'flora_bm_belladonna_03'
-- Exterior door positions from Wayfinder's world graph, only in cells
-- containing Flora_BM_belladonna_03. These are area hints, NOT plant positions.
-- https://tr.resdayn.sevenseacat.net/containers/Flora_BM_belladonna_03
local sites = {
  { -185119, 176555, 882 }, -- Eddard
  { -193040, 184445, 1642 }, -- Jolgeirr
  { -159571, 168362, 1057 }, -- Valbrandr
  { -161877, 161820, 1159 }, -- Skogsdrake
  { -142416, 178187, 346 }, -- Connorflenge
  { -205811, 169230, 941 }, -- Bloodskal
  { -203679, 152161, 503 }, -- Kelsedolk
  { -189604, 145045, 1708 }, -- Kolbjorn
  { -183729, 147332, 1484 }, -- Stormpfund
  { -162513, 146335, 630 }, -- Frosselmane
  { -152453, 144876, 788 }, -- Himmelhost
  { -136189, 203862, 274 }, -- Gyldenhul
}

local function available(types, obj)
  local inv = types.Container.inventory(obj)
  return not inv:isResolved() or inv:countOf(item) > 0
end

local function collect(objects, types, skipped)
  local out = {}
  for _, obj in ipairs(objects) do
    if obj.recordId == plant then
      local p = obj.position
      local ok, usable = pcall(available, types, obj)
      -- For an unresolved harvest, guide to the mature plant, never promise loot.
      if obj.enabled ~= false and (not ok or usable) then
        out[#out + 1] = { space = '@ext', x = p.x, y = p.y, z = p.z, id = item, berrySite = 'plant' }
      elseif skipped then
        skipped[p.x .. '/' .. p.y] = true
      end
    end
  end
  return out
end

-- One whitelisted cell per request. Send only coordinates, never object handles.
function B.read(world, types, req)
  if
    type(req) ~= 'table'
    or not req.player
    or req.player ~= world.players[1]
    or type(req.seq) ~= 'number'
    or not sites[req.site]
  then
    return
  end
  local s = sites[req.site]
  local ok, points = pcall(function()
    local cell = world.getExteriorCell(math.floor(s[1] / 8192), math.floor(s[2] / 8192))
    return collect(cell:getAll(types.Container), types)
  end)
  req.player:sendEvent(
    'WayfinderBerries',
    { seq = req.seq, site = req.site, points = ok and points or false }
  )
end

function B.new()
  local seq, pending, known, retry = 0, nil, {}, 0
  local cache = {}
  function cache.reset()
    seq, pending, known, retry = seq + 1, nil, {}, 0
  end
  function cache.accept(d, now)
    if type(d) ~= 'table' or d.seq ~= seq or d.site ~= pending or not pending then
      return false
    end
    local old = known[pending]
    local changed = not old or not d.points or not old.points or #d.points ~= #old.points
    if not changed then
      for i, p in ipairs(d.points) do
        local prev = old.points[i]
        if p.x ~= prev.x or p.y ~= prev.y or p.z ~= prev.z then
          changed = true
          break
        end
      end
    end
    -- Recheck an exhausted patch later, including after a possible respawn.
    known[pending] = { points = d.points, expires = now + (d.points and #d.points > 0 and 15 or 60) }
    pending = nil
    return changed
  end
  function cache.targets(from, nearby, types, now, ask)
    local x, y = -178262, 184011 -- outside Gloomy Cave
    local skipped = {}
    if from.space == '@ext' then
      x, y = from.x, from.y
      -- This also picks up extra plants placed by mods outside the table.
      if nearby.containers then
        local ok, localPlants = pcall(collect, nearby.containers, types, skipped)
        if ok and #localPlants > 0 then
          return localPlants
        end
      end
    end
    local best, dist
    for i, s in ipairs(sites) do
      local found = known[i]
      -- An emptied/disabled plant in the active grid overrides the old snapshot.
      if found and found.points and next(skipped) then
        for _, pt in ipairs(found.points) do
          if skipped[pt.x .. '/' .. pt.y] then
            known[i], found = nil, nil
            break
          end
        end
      end
      if not found or found.expires <= now or found.points == false or #found.points > 0 then
        local d = (x - s[1]) ^ 2 + (y - s[2]) ^ 2
        if not dist or d < dist then
          best, dist = i, d
        end
      end
    end
    if not best then
      return {}
    end
    local found = known[best]
    if (not found or found.expires <= now) and (not pending or now >= retry) then
      seq, pending, retry = seq + 1, best, now + 4
      ask(best, seq)
    end
    if found and found.points and #found.points > 0 then
      return found.points
    end
    local s = sites[best]
    return { { space = '@ext', x = s[1], y = s[2], z = s[3], berrySite = 'area' } }
  end
  return cache
end
return B
