-- TEST ONLY helpers shared by the scenario scripts.
local L = {}
function L.check(c, ok, label)
  c.log((ok and 'PASS: ' or 'FAIL: ') .. label)
end
function L.quests(c)
  return c.types.Player.quests(c.self)
end
function L.start(c, id, stage)
  L.quests(c)[id]:addJournalEntry(stage)
  c.log(string.format('started %s stage %d', id, stage))
end
function L.finish(c, qid)
  local q = c.state.data:quest(qid)
  for stage, st in pairs(q and q.stages or {}) do
    if st.finished then
      pcall(L.start, c, qid, stage)
      return
    end
  end
end
function L.select(c, gid)
  local ok = c.state:select(gid)
  c.log(string.format('select %s -> %s (selected=%s)', gid, tostring(ok), tostring(c.state.selected)))
end
function L.describe(c, tag)
  local p = c.nav.primary
  c.log(
    string.format('[%s] space=%s hudMode=%s', tag, tostring(c.currentSpace()), tostring(c.I.UI.getMode()))
  )
  if not p then
    c.log(string.format('[%s] no primary route (objectives=%d)', tag, #c.cur.objectives))
    return
  end
  local wp = p.wp
  c.log(
    string.format(
      '[%s] objective: %s (%s) targets=%d steps=%d wp=%s',
      tag,
      p.objective.hint,
      p.objective.action,
      #p.objective.targets,
      #p.route.steps,
      wp
          and string.format(
            '%s "%s" %.0f,%.0f,%.0f final=%s',
            tostring(wp.kind),
            tostring(wp.label),
            wp.x,
            wp.y,
            wp.z,
            tostring(wp.final)
          )
        or 'none (not in this space)'
    )
  )
  for i, l in ipairs(c.nav:describe()) do
    c.log(string.format('[%s]   route %d: %s', tag, i, l))
  end
  c.log(
    string.format(
      '[%s] dots=%d findPath=%s pathAlpha=%.2f want=%s spell=%s | hud: %s',
      tag,
      #c.dots.list,
      tostring(c.dots.status and c.statusName(c.dots.status)),
      c.pathState.alpha,
      tostring(c.pathState.want),
      tostring(c.pathState.spell),
      c.Hud.debugInfo()
    )
  )
  local n = 0
  for _ in pairs(c.live.index) do
    n = n + 1
  end
  c.log(string.format('[%s] live index ids=%d (space %s)', tag, n, tostring(c.live.space)))
end
--- Arrival position of a route step (door/travel) via the world graph.
function L.arrival(c, step)
  local w = c.world
  local to = step.to_node
  if not to then
    return nil
  end
  return { space = w.node_space[to], x = w.node_x[to], y = w.node_y[to], z = w.node_z[to] }
end
function L.teleport(c, space, x, y, z, yaw)
  local cell = (space == '@ext') and '' or space
  c.core.sendGlobalEvent('WfTeleport', { cell = cell, x = x, y = y, z = z + 40, yaw = yaw or 0 })
  local cam = require('openmw.camera')
  cam.setMode(cam.MODE.FirstPerson)
  cam.setPitch(0)
  cam.setRoll(0)
end
function L.firstStep(c, pred)
  local p = c.nav.primary
  if not p then
    return nil
  end
  for i, s in ipairs(p.route.steps) do
    if pred(s, i) then
      return s, i
    end
  end
end
return L
