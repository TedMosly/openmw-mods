-- Quests whose journal has a title entry without the "quest name" flag (QSTN): the generated index found no name and
-- hid them, so the guide never listed them although they have real steps. Keyed by group id; the English title is the
-- one other locales translate (data/it/extra.lua `quests`); native locales without their own entry show it as is.
--   co_estate    East Empire Company: The Factor's Estate (after Under Siege or Drastic Measures)
--   va_vampchild Blood Ties (Dhaunayne Aundae, clan Aundae)
return {
  co_estate = "East Empire Company: The Factor's Estate",
  va_vampchild = 'Blood Ties',
}
