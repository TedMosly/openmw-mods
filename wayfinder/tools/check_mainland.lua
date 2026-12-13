-- TSV columns: result, group ID, title, starter action, steps, destination ID. Run from the Wayfinder directory.
local H = dofile('tests/helper.lua')
local data = require('scripts.wayfinder.logic.data').new({ prefix = H.dataPrefix })
local state = require('scripts.wayfinder.logic.state').new({ data = data })
state:resync({})
local nav = require('scripts.wayfinder.logic.nav').new({ world = data:world() })
assert(nav.real, 'Missing world data')
assert(data:groupOf('tr_m3_oe_breadcrumbtrailjournal'), 'Generate mainland data first')
local res = require('scripts.wayfinder.logic.resolver').new(data)
local ctx = {
  space = '@ext',
  from = { space = '@ext', x = 58285, y = -152383, z = 824 },
  stageOf = function(id)
    return state:stageOf(id)
  end,
  count = function()
    return 0
  end,
}
local n, total = 0, 0
for _, g in ipairs(state:unstartedGroups()) do
  if g.mainland and g.status == 'available' then
    total = total + 1
    local obj = res:resolve(g, ctx)
    local _chosen, route = nav:routeFor(ctx.from, obj, { allow_travel = true, allow_teleport = true })
    if route then
      n = n + 1
    end
    print(table.concat({
      route and 'route' or 'none',
      g.id,
      g.name,
      data:starts()[g.id].action,
      route and #route.steps or 0,
      route and route.target.id or '-',
    }, '\t'))
  end
end
print('total', n, total)
