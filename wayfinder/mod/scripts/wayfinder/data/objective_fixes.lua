-- Objective corrections applied when quest packs are decoded, for every locale (logic/questpack.lua).
-- Keyed by objective rule id (the hash shared by data/rules and data/<locale>/quests).
--   requires : added to the objective's requirements (all must hold)
--
-- The Skaal Test of Loyalty (bm_stones): each stage lists the stones still to visit, but the generic "Activate the
-- <X> Stone" rows carry no condition, so a stone whose ritual is done kept being offered (e.g. stage 66 after the
-- Ritual of Beasts). A stone counts as done once its ritual quest reaches 100 (bm_beasts also 105). The rows that
-- already require the ritual's last step (== 40/50) are left alone.
-- The Ritual of the Sun (bm_sun): icewallScript breaks the wall only at BM_Sun 30 and only while the player carries
-- ingred_eyeball_unique (the Flaming Eye, dropped by Grahl the Lightkeeper, BM_ice_troll_sun, in the Halls of
-- Penumbra); before that the wall just says it is impenetrable. The row was offered from stage 10 with no condition.
local iceWall = { requires = {
  { type = 'journal', id = 'bm_sun', op = '==', value = 30 },
  { type = 'item', id = 'ingred_eyeball_unique', count = 1 },
} }
local function ritualOpen(id) return { requires = { { type = 'journal', id = id, op = '<', value = 100 } } } end
return {
  ['aefc20458a37439e'] = ritualOpen('bm_beasts'), ['6fb366b2c6fd34d7'] = ritualOpen('bm_beasts'),
  ['265ef52066bfb10f'] = ritualOpen('bm_earth'), ['d0ede4d5d21ba7a8'] = ritualOpen('bm_earth'),
  ['bff01028cedc12fa'] = ritualOpen('bm_trees'),
  ['845133be77aa7b09'] = ritualOpen('bm_sun'), ['bec87a0533b8cb93'] = ritualOpen('bm_sun'),
  ['75dcf5bd3e3ca008'] = ritualOpen('bm_wind'), ['fd25031c54891542'] = ritualOpen('bm_wind'),
  ['23cd44e250370560'] = ritualOpen('bm_water'),
  ['dfa21b80d1e9d41d'] = iceWall,
}
