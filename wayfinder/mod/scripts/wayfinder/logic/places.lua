-- Places (pure Lua 5.1): area lookup and region/area ordering on top of the generated places.lua (see DATA_CONTRACT.md).
local U = require('scripts.wayfinder.logic.utf8x')

local Places = {}
Places.__index = Places

Places.OTHER = '~other' -- bucket key of areas that belong to no region
Places.UNKNOWN = '~unknown' -- bucket key of quests without a known place
Places.CELL = 8192

function Places.new(data)
  local self = setmetatable({}, Places)
  self.data = data
  self.P = data and data:places() or nil
  self._groups = nil
  return self
end

function Places:enabled()
  return self.P ~= nil and type(self.P.areas) == 'table'
end

--- Area key of a location { space, x, y } (nil when unknown).
function Places:areaOf(space, x, y)
  local P = self.P
  if not P or not space then
    return nil
  end
  if space == '@ext' then
    if not (x and y) or not P.cell_area then
      return nil
    end
    return P.cell_area[math.floor(x / Places.CELL) .. ',' .. math.floor(y / Places.CELL)]
  end
  return P.space_area and P.space_area[space] or nil
end

function Places:area(key)
  return key and self.P and self.P.areas and self.P.areas[key] or nil
end

function Places:areaName(key)
  local a = self:area(key)
  return a and a.name or nil
end

--- Region key of an area (nil for region-less areas / unknown).
function Places:regionOf(areaKey)
  local a = self:area(areaKey)
  return a and a.region or nil
end

function Places:regionName(rkey)
  local r = rkey and self.P and self.P.regions and self.P.regions[rkey]
  return r and r.name or nil
end

--- Bucket (region key, or OTHER / UNKNOWN) an area is listed under.
function Places:bucketOf(areaKey)
  if not areaKey or not self:area(areaKey) then
    return Places.UNKNOWN
  end
  return self:regionOf(areaKey) or Places.OTHER
end

local function lessName(a, b)
  local la, lb = U.lowerMemo(a.name or ''), U.lowerMemo(b.name or '')
  if la ~= lb then
    return la < lb
  end
  return (a.key or '') < (b.key or '')
end

--- Sort key helper shared with the list builder: settlements by name, then the region wilderness.
function Places:areaLess(ka, kb)
  local a, b = self:area(ka) or {}, self:area(kb) or {}
  local wa, wb = a.wild and 1 or 0, b.wild and 1 or 0
  if wa ~= wb then
    return wa < wb
  end
  return lessName({ name = a.name, key = ka }, { name = b.name, key = kb })
end

--- All areas grouped by region: { { key, name|nil (OTHER bucket: caller supplies the label), areas = { {key,name,wild} } } }
-- sorted by region name, then area name (wilderness last); region-less areas form a final OTHER bucket.
function Places:groups()
  if self._groups then
    return self._groups
  end
  local out, byKey = {}, {}
  local P = self.P
  if not P then
    self._groups = out
    return out
  end
  for rk, r in pairs(P.regions or {}) do
    local g = { key = rk, name = r.name, areas = {} }
    out[#out + 1] = g
    byKey[rk] = g
  end
  table.sort(out, lessName)
  local other = { key = Places.OTHER, name = nil, areas = {} }
  for ak, a in pairs(P.areas or {}) do
    local g = a.region and byKey[a.region] or other
    g.areas[#g.areas + 1] = { key = ak, name = a.name, wild = a.wild and true or false }
  end
  for _, g in ipairs(out) do
    table.sort(g.areas, function(a, b)
      if a.wild ~= b.wild then
        return not a.wild
      end
      return lessName(a, b)
    end)
  end
  if #other.areas > 0 then
    table.sort(other.areas, lessName)
    out[#out + 1] = other
  end
  self._groups = out
  return out
end

return Places
