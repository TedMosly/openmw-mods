-- Scenario B: teleports. Fort Frostmoth exterior -> chained interior doors; Mournhold palace.
local L = require('scripts.wayfinder.dbg_lib')
local function hop(c, pred, tag)
  local s = L.firstStep(c, pred)
  if not s then
    c.log('[' .. tag .. '] no matching step')
    return
  end
  local a = L.arrival(c, s)
  if not a then
    c.log('[' .. tag .. '] no arrival for step ' .. tostring(s.label))
    return
  end
  c.log(
    string.format(
      '[%s] hop via "%s" (%s) -> %s at %.0f,%.0f,%.0f',
      tag,
      tostring(s.label),
      tostring(s.kind),
      a.space,
      a.x,
      a.y,
      a.z
    )
  )
  L.teleport(c, a.space, a.x, a.y, a.z)
end
return {
  steps = {
    {
      at = 3,
      name = 'start bm_morale 10',
      run = function(c)
        L.start(c, 'bm_morale', 10)
      end,
    },
    {
      at = 4.5,
      name = 'select',
      run = function(c)
        L.select(c, 'bm_morale')
      end,
    },
    {
      at = 7,
      name = 'describe at Seyda Neen',
      run = function(c)
        L.describe(c, 'start')
      end,
    },
    {
      at = 8,
      name = 'ride to Fort Frostmoth (boat arrival)',
      run = function(c)
        hop(c, function(s)
          return s.kind == 'travel' and (s.label or ''):find('Fort Frostmoth')
        end, 'boat')
      end,
    },
    {
      at = 14,
      name = 'describe at Fort Frostmoth exterior',
      run = function(c)
        L.describe(c, 'Frostmoth-ext')
      end,
    },
    {
      at = 15,
      name = 'enter first door',
      run = function(c)
        hop(c, function(s)
          return s.kind == 'door'
        end, 'door1')
      end,
    },
    {
      at = 20,
      name = 'describe inside door 1',
      run = function(c)
        L.describe(c, 'chain-1')
      end,
    },
    {
      at = 21,
      name = 'enter second door',
      run = function(c)
        hop(c, function(s)
          return s.kind == 'door'
        end, 'door2')
      end,
    },
    {
      at = 26,
      name = 'describe inside door 2',
      run = function(c)
        L.describe(c, 'chain-2')
      end,
    },
    {
      at = 27,
      name = 'start tr_mhattack',
      run = function(c)
        L.start(c, 'tr_mhattack', 10)
      end,
    },
    {
      at = 28.5,
      name = 'select',
      run = function(c)
        L.select(c, 'tr_mhattack')
      end,
    },
    {
      at = 29,
      name = 'teleport to Mournhold palace',
      run = function(c)
        local key = 'mournhold, royal palace: reception area'
        local ns = c.world.space_nodes[key]
        if not ns then
          c.log('no such space in world: ' .. key)
          return
        end
        local n = ns[1]
        L.teleport(c, key, c.world.node_x[n], c.world.node_y[n], c.world.node_z[n])
      end,
    },
    {
      at = 35,
      name = 'describe in Mournhold',
      run = function(c)
        L.describe(c, 'Mournhold')
      end,
    },
    {
      at = 37,
      name = 'done',
      run = function(c)
        c.log('scenario B complete')
      end,
    },
  },
}
