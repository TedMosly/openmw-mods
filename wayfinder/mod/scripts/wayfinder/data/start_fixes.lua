-- Start-gate corrections applied at load time for every locale (merged into data/<locale>/starts.lua by Data:starts).
-- The generator keeps only journal conditions; these quests are gated on a global variable in their starting INFO.
--   gates      : added to the entry's gates (all must hold)
--   excludedBy : the quest can no longer be started once one holds ({id, op, value}, or a quest id = "started")
--   requireGlobals : mwscript globals the starting INFO requires ({global, op, value}); read in game through the
--                    GLOBAL script globals.lua. Not met -> the quest is not listed; value unknown -> no effect.
--
-- East Empire Company (Bloodmoon): the starting INFOs require the global ColonySide (1 = Falco Galenus, 2 = Carnius
-- Magius). "Making a Choice" sets it together with the journal: Journal CO_Choice 40 + ColonySide 1 (Falco),
-- Journal CO_Choice 50 + ColonySide 2 (Carnius). Read from the INFO conditions of Bloodmoon.esm.
local afterChoice = { { id = 'co_choice', op = '>=', value = 40 } }
local falco = { gates = afterChoice, excludedBy = { { id = 'co_choice', op = '==', value = 50 } } }
local carnius = {
  gates = { { id = 'co_choice', op = '>=', value = 50 } },
  excludedBy = { { id = 'co_choice', op = '==', value = 40 } },
}
local either = { gates = afterChoice }
local function g(name, op, value)
  return { requireGlobals = { { global = name, op = op, value = value } } }
end
local function with(t, name, op, value)
  local out = {}
  for k, v in pairs(t) do
    out[k] = v
  end
  out.requireGlobals = { { global = name, op = op, value = value } }
  return out
end
-- Globals read from the conditions shared by every INFO that starts the quest (Morrowind/Tribunal/Bloodmoon.esm).
return {
  -- The separate rescue start is unavailable once Thrud's quest has begun.
  ms_barbarianbook_b = { excludedBy = { 'ms_barbarianbook', 'ms_barbarianbookc' } },
  -- vampire clan quests: only for a vampire of that clan (VampClan 1 = Aundae, 2 = Berne)
  va_vamphunter = g('vampclan', '==', 1),
  va_vampcountess = g('vampclan', '==', 2),
  -- Jobasha offers it once more than 30 slaves were freed
  ms_jobashaabolitionist = g('freedslavescounter', '>', 30),
  -- Bloodmoon: the Skaal guard's greeting once the attack on the village is under way
  bm_skaalattack = g('skaalattack', '==', 1),
  -- Raven Rock colony stages
  co_2 = g('colonystate', '==', 2),
  -- either side, after the choice
  co_4 = either,
  co_5 = either,
  co_7 = either,
  co_10 = either,
  co_11 = either,
  -- Falco Galenus only (ColonySide == 1)
  co_6 = falco,
  co_9 = falco,
  co_12 = falco,
  co_13 = with(falco, 'colonystate', '==', 21),
  -- Carnius Magius only (ColonySide == 2)
  co_6a = carnius,
  co_12a = carnius,
  co_13a = carnius,
}
