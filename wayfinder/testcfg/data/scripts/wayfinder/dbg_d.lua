-- Scenario C: the spell. no-target message, activation, cell transitions during the effect, expiry.
local L = require('scripts.wayfinder.dbg_lib')
local ID = 'wayfinders_sight'
local function active(c)
  return c.types.Actor.activeSpells(c.self):isSpellActive(ID)
end
local function status(c, tag)
  local info = ''
  for _, sp in pairs(c.types.Actor.activeSpells(c.self)) do
    if sp.id == ID then
      local e = sp.effects[1]
      info = string.format(
        ' activeSpell id=%s name=%s effect=%s durationLeft=%.1f',
        tostring(sp.activeSpellId),
        tostring(sp.name),
        tostring(e.id),
        e.durationLeft or -1
      )
    end
  end
  c.log(string.format('[%s] isSpellActive=%s%s', tag, tostring(active(c)), info))
end
return {
  steps = {
    { at = 2.5, name = 'noop', run = function(_c) end },
    {
      at = 3.5,
      name = 'status (no quest yet -> expect no-target message)',
      run = function(c)
        status(c, 'cast-no-quest')
      end,
    },
    {
      at = 4,
      name = 'end the effect early',
      run = function(c)
        for _, sp in pairs(c.types.Actor.activeSpells(c.self)) do
          if sp.id == ID then
            c.types.Actor.activeSpells(c.self):remove(sp.activeSpellId)
          end
        end
      end,
    },
    {
      at = 5,
      name = 'status after remove',
      run = function(c)
        status(c, 'removed')
        L.describe(c, 'no-quest')
      end,
    },
    {
      at = 6,
      name = 'start quest',
      run = function(c)
        L.start(c, 'ms_fargothring', 10)
      end,
    },
    {
      at = 7.5,
      name = 'select',
      run = function(c)
        L.select(c, 'ms_fargothring')
      end,
    },
    {
      at = 10,
      name = 'describe: spell not active -> no dots',
      run = function(c)
        status(c, 'idle')
        L.describe(c, 'idle')
      end,
    },
    {
      at = 16,
      name = 'cell transition: into the Census office',
      run = function(c)
        local key = 'seyda neen, census and excise office'
        local ns = c.world.space_nodes[key]
        if not ns then
          c.log('no space ' .. key)
          return
        end
        local n = ns[1]
        L.teleport(c, key, c.world.node_x[n], c.world.node_y[n], c.world.node_z[n])
      end,
    },
    {
      at = 20,
      name = 'describe inside',
      run = function(c)
        status(c, 'inside')
        L.describe(c, 'inside')
      end,
    },
    {
      at = 21,
      name = 'cell transition: back outside via door arrival',
      run = function(c)
        local s = L.firstStep(c, function(step)
          return step.kind == 'door'
        end)
        if not s then
          c.log('no door step')
          return
        end
        local a = L.arrival(c, s)
        L.teleport(c, a.space, a.x, a.y, a.z)
      end,
    },
    {
      at = 25,
      name = 'describe outside again',
      run = function(c)
        status(c, 'outside')
        L.describe(c, 'outside-again')
      end,
    },
  },
}
