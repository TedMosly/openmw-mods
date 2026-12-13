-- Start-gate corrections applied at load time for every locale (merged into data/<locale>/starts.lua by Data:starts).
-- The generator keeps only journal conditions; these quests are gated on a global variable in their starting INFO.
--   gates      : added to the entry's gates (all must hold)
--   excludedBy : the quest can no longer be started once one holds ({id, op, value}, or a quest id = "started")
--
-- East Empire Company (Bloodmoon): the starting INFOs require the global ColonySide (1 = Falco Galenus, 2 = Carnius
-- Magius). "Making a Choice" sets it together with the journal: Journal CO_Choice 40 + ColonySide 1 (Falco),
-- Journal CO_Choice 50 + ColonySide 2 (Carnius). Read from the INFO conditions of Bloodmoon.esm.
local afterChoice = { { id = 'co_choice', op = '>=', value = 40 } }
local falco = { gates = afterChoice, excludedBy = { { id = 'co_choice', op = '==', value = 50 } } }
local carnius = { gates = { { id = 'co_choice', op = '>=', value = 50 } },
                  excludedBy = { { id = 'co_choice', op = '==', value = 40 } } }
local either = { gates = afterChoice }
return {
  -- either side, after the choice
  co_4 = either, co_5 = either, co_7 = either, co_10 = either, co_11 = either,
  -- Falco Galenus only (ColonySide == 1)
  co_6 = falco, co_9 = falco, co_12 = falco, co_13 = falco,
  -- Carnius Magius only (ColonySide == 2)
  co_6a = carnius, co_12a = carnius, co_13a = carnius,
}
