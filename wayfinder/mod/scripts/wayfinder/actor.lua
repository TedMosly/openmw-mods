-- NPC / CREATURE local script: reports its own death once. No per-frame work.
-- 0.51 has no GetDeadCount equivalent; the engine sends a `Died` event to the dying actor's local script.
local self = require('openmw.self')
local nearby = require('openmw.nearby')

local reported = false

return {
  eventHandlers = {
    Died = function()
      if reported then
        return
      end
      reported = true
      local p = nearby.players and nearby.players[1]
      if p then
        p:sendEvent('WayfinderDied', { id = self.recordId, ref = self.id })
      end
    end,
  },
}
