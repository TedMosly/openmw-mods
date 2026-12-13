-- Italian locale: the world/quest data is the English build (same records); text is translated at load time
-- by scripts/wayfinder/logic/translation.lua using data/it/tr.lua, and names/topics are read from the installed game.
return {
  locale = 'it',
  encoding = 'win1252',
  built_from = { 'Morrowind.esm', 'Tribunal.esm', 'Bloodmoon.esm' },
  fallback = 'en',
}
