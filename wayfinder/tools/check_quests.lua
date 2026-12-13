-- luajit tools/check_quests.lua [<locale data dir>...] : loads every generated quest file of each locale dir and checks shape invariants.
-- Without arguments: every locale listed in mod/scripts/wayfinder/data/locales.lua (data/<locale>/).
package.path = 'mod/?.lua;' .. package.path
local base = 'mod/scripts/wayfinder/data'
local dirs = {}
for i = 1, #arg do
  dirs[#dirs + 1] = arg[i]
end
if #dirs == 0 then
  local L = dofile(base .. '/locales.lua')
  local meta = {}
  for _, l in ipairs(L.available) do
    meta[l] = dofile(base .. '/' .. l .. '/meta.lua')
    assert(meta[l].locale == l, 'invalid metadata for ' .. l)
  end
  for _, l in ipairs(L.available) do
    local dir = base .. '/' .. l
    local source = meta[l].fallback
    if source then
      assert(meta[source] and not meta[source].fallback, 'invalid fallback for ' .. l)
      local tr = dofile(dir .. '/tr.lua')
      assert(type(tr.hints) == 'table' and next(tr.hints), 'missing translations for ' .. l)
      print(string.format('translation [%s] uses %s', l, source))
    else
      dirs[#dirs + 1] = dir -- run() must fail if the generated index is missing
    end
  end
  assert(#dirs > 0, 'no generated locales')
end
local failed = 0
for _, path in ipairs(dirs) do
  -- selene: allow(high_cyclomatic_complexity)
  local function run(dir)
    local ACT = {
      talk = 1,
      kill = 1,
      activate = 1,
      get = 1,
      bring = 1,
      ['goto'] = 1,
      equip = 1,
      escort = 1,
      wait = 1,
      note = 1,
    }
    local REQ = { item = 1, dead = 1, journal = 1, stat = 1, gold = 1 }
    local errs, nfiles, nstages, nobjs = {}, 0, 0, 0
    local function err(f, fmt, ...)
      errs[#errs + 1] = f .. ': ' .. string.format(fmt, ...)
    end
    local idx = dofile(dir .. '/quests_index.lua')
    assert(type(idx.groups) == 'table' and type(idx.quest_group) == 'table', 'bad index')
    local function checkobj(f, where, o)
      nobjs = nobjs + 1
      if not (o.next == false or type(o.next) == 'number') then
        err(f, '%s next', where)
      end
      if not ACT[o.action] then
        err(f, '%s action %s', where, tostring(o.action))
      end
      if type(o.targets) ~= 'table' then
        err(f, '%s targets', where)
      else
        for _, t in ipairs(o.targets) do
          if type(t) ~= 'string' or t ~= t:lower() then
            err(f, '%s target %s', where, tostring(t))
          end
        end
      end
      if not (o.space == false or type(o.space) == 'string') then
        err(f, '%s space', where)
      end
      if o.pos ~= nil and not (type(o.pos) == 'table' and #o.pos == 3) then
        err(f, '%s pos', where)
      end
      if not (o.topic == false or type(o.topic) == 'string') then
        err(f, '%s topic', where)
      end
      if not (o.choice == false or type(o.choice) == 'string') then
        err(f, '%s choice', where)
      end
      if type(o.any) ~= 'boolean' then
        err(f, '%s any', where)
      end
      if type(o.requires) ~= 'table' then
        err(f, '%s requires', where)
      else
        for _, r in ipairs(o.requires) do
          if not REQ[r.type] then
            err(f, '%s req type %s', where, tostring(r.type))
          end
        end
      end
      if type(o.hint) ~= 'string' or o.hint == '' then
        err(f, '%s hint', where)
      end
      if not (type(o.confidence) == 'number' and o.confidence >= 0 and o.confidence <= 3) then
        err(f, '%s confidence', where)
      end
    end
    local seen, packs = {}, {}
    for key, g in pairs(idx.groups) do
      if not packs[g.file] then
        nfiles = nfiles + 1
        packs[g.file] = { pcall(dofile, dir .. '/quests/' .. g.file .. '.lua') }
      end
      local ok, m = unpack(packs[g.file])
      if not ok then
        err(g.file, 'load failed: %s', tostring(m))
      else
        for _, id in ipairs(g.ids) do
          local q = m[id]
          seen[id] = true
          if idx.quest_group[id] ~= key then
            err(g.file, 'quest_group mismatch for %s', id)
          end
          if q == nil then
            err(g.file, 'missing quest %s', id)
          else
            if type(q.stages) ~= 'table' then
              err(g.file, '%s stages', id)
            end
            for n, st in pairs(q.stages or {}) do
              nstages = nstages + 1
              if type(n) ~= 'number' then
                err(g.file, '%s stage key', id)
              end
              if type(st.finished) ~= 'boolean' or type(st.objectives) ~= 'table' then
                err(g.file, '%s[%s] shape', id, tostring(n))
              end
              for i, o in ipairs(st.objectives) do
                checkobj(g.file, id .. '[' .. n .. ']#' .. i, o)
              end
            end
            if q.start then
              for i, o in ipairs(q.start.objectives) do
                checkobj(g.file, id .. '.start#' .. i, o)
              end
            end
          end
        end
      end
    end
    for id in pairs(idx.quest_group) do
      if not seen[id] then
        err('index', 'quest %s not in any group', id)
      end
    end
    -- places.lua / starts.lua (docs/DATA_CONTRACT.md, "Quest discovery"); skipped when env WF_SKIP_PLACES is set (build order)
    if not os.getenv('WF_SKIP_PLACES') then
      local okp, P = pcall(dofile, dir .. '/places.lua')
      local oks, S = pcall(dofile, dir .. '/starts.lua')
      if not okp then
        err('places', 'load failed: %s', tostring(P))
      end
      if not oks then
        err('starts', 'load failed: %s', tostring(S))
      end
      if okp then
        for _, f in ipairs({ 'regions', 'areas', 'space_area', 'cell_area' }) do
          if type(P[f]) ~= 'table' or next(P[f]) == nil then
            err('places', '%s missing/empty', f)
          end
        end
        for k, a in pairs(P.areas or {}) do
          if type(a.name) ~= 'string' or not (a.region == false or P.regions[a.region]) then
            err('places', 'area %s', k)
          end
        end
        for k, a in pairs(P.space_area or {}) do
          if not P.areas[a] then
            err('places', 'space_area %s -> %s', k, tostring(a))
          end
        end
        for k, a in pairs(P.cell_area or {}) do
          if not P.areas[a] then
            err('places', 'cell_area %s -> %s', k, tostring(a))
          end
        end
      end
      if okp and oks then
        local ns = 0
        for gid, e in pairs(S) do
          ns = ns + 1
          if not idx.groups[gid] or idx.groups[gid].hidden then
            err('starts', '%s not a visible group', gid)
          end
          if not (e.area == false or P.areas[e.area]) then
            err('starts', '%s area %s', gid, tostring(e.area))
          end
          for _, a in ipairs(e.areas) do
            if not P.areas[a] then
              err('starts', '%s areas %s', gid, tostring(a))
            end
          end
          if
            type(e.cat) ~= 'string'
            or type(e.gates) ~= 'table'
            or type(e.notes) ~= 'table'
            or type(e.hint) ~= 'string'
            or not ACT[e.action]
            or type(e.any) ~= 'boolean'
          then
            err('starts', '%s shape', gid)
          end
          for _, g in ipairs(e.gates) do
            if not idx.quest_group[g.id] or type(g.value) ~= 'number' then
              err('starts', '%s gate', gid)
            end
          end
        end
        print(string.format(
          'places/starts [%s]: %d areas, %d starts',
          dir,
          (function()
            local n = 0
            for _ in pairs(P.areas) do
              n = n + 1
            end
            return n
          end)(),
          ns
        ))
      end
    end
    print(
      string.format(
        'luajit load test [' .. dir .. ']: %d quest packs, %d stages, %d objectives, %d errors',
        nfiles,
        nstages,
        nobjs,
        #errs
      )
    )
    for i = 1, math.min(#errs, 30) do
      print('  ' .. errs[i])
    end
    return #errs
  end
  failed = failed + run(path)
end
os.exit(failed == 0 and 0 or 1)
