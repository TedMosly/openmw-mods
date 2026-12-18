-- Route step names: the name the journal uses, never a record id.
local H = dofile('tests/helper.lua')
local RouteText = require('scripts.wayfinder.logic.routetext')

local function tr(key, args)
  return key .. (args and args.name and (':' .. args.name) or '')
end
local function lines(names, id)
  return RouteText.describe(
    { steps = { { kind = 'walk', target = true, id = id } } },
    { names = names, tr = tr }
  )
end

-- a names accessor like player.lua's (data:name behind a metatable)
local names = setmetatable({}, {
  __index = function(_, id)
    if id == 'tharsten heart-fang' then
      return 'Tharsten Cuor-di-Zanna'
    end
  end,
})
H.eq(
  lines(names, 'tharsten heart-fang')[1],
  'rt_target:Tharsten Cuor-di-Zanna',
  'named target: the game name'
)
H.eq(
  lines(names, 'act_bm_pipe_05')[1],
  'rt_target_default',
  'unnamed marker: generic line, not the record id'
)
H.eq(lines(nil, 'act_bm_pipe_05')[1], 'rt_target_default', 'no names table: generic line')

H.done('test_routetext_names')
