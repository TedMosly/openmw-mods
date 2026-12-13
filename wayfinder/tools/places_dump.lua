-- luajit tools/places_dump.lua <locale> : dumps what build_places.py needs from the generated Lua data as JSON on stdout
-- (door edges + interior space keys of world.lua, quest start objectives, locations of the givers, categories.forGroup).
package.path = 'mod/?.lua;' .. package.path
local locale = arg[1] or 'en'
local pre = 'scripts.wayfinder.data.' .. locale .. '.'
local function esc(s)
  return '"'
    .. s:gsub('[%c"\\]', function(c)
      local m = { ['"'] = '\\"', ['\\'] = '\\\\', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }
      return m[c] or string.format('\\u%04x', c:byte())
    end)
    .. '"'
end
local function enc(v, out)
  local t = type(v)
  if t == 'string' then
    out[#out + 1] = esc(v)
  elseif t == 'number' then
    out[#out + 1] = string.format('%.10g', v)
  elseif t == 'boolean' then
    out[#out + 1] = tostring(v)
  elseif t == 'table' then
    if #v > 0 or next(v) == nil then
      out[#out + 1] = '['
      for i = 1, #v do
        if i > 1 then
          out[#out + 1] = ','
        end
        enc(v[i], out)
      end
      out[#out + 1] = ']'
    else
      out[#out + 1] = '{'
      local first = true
      for k, x in pairs(v) do
        if not first then
          out[#out + 1] = ','
        end
        first = false
        out[#out + 1] = esc(tostring(k)) .. ':'
        enc(x, out)
      end
      out[#out + 1] = '}'
    end
  else
    out[#out + 1] = 'null'
  end
end

local W = require(pre .. 'world')
local data = require('scripts.wayfinder.logic.data').new({ prefix = pre })
local idx = data:index()
local loc = require(pre .. 'locations')
local cats = require('scripts.wayfinder.logic.categories')

local res = { spaces = {}, doors = {}, groups = {}, loc = {} }
for k in pairs(W.spaces) do
  if k ~= '@ext' then
    res.spaces[#res.spaces + 1] = k
  end
end
table.sort(res.spaces)
for i = 1, #W.node_space do
  local e = W.edges[i] or {}
  for j = 1, #e, 3 do
    if e[j + 2] == 'door' then
      local to = e[j]
      res.doors[#res.doors + 1] = { W.node_space[i], W.node_space[to], W.node_x[to], W.node_y[to] }
    end
  end
end
local gids = {}
for gid in pairs(idx.groups) do
  gids[#gids + 1] = gid
end
table.sort(gids)
for _, gid in ipairs(gids) do
  local g = idx.groups[gid]
  if not g.hidden and not g.unobtainable then
    local o
    for _, id in ipairs(g.ids) do
      local q = data:quest(id)
      if q and q.start and q.start.objectives and q.start.objectives[1] then
        o = q.start.objectives[1]
        break
      end
    end
    local r = { cat = cats.forGroup({ id = gid, mainland = g.mainland }), obj = o or false }
    if o then
      local ids = {}
      for i, t in ipairs(o.targets) do
        if i <= 8 then
          ids[#ids + 1] = t
          local l = loc.get(t)
          if l then
            res.loc[t] = l
          end
        end
      end
    end
    res.groups[gid] = r
  end
end
local out = {}
enc(res, out)
io.write(table.concat(out))
