-- LOAD-context script: creates Wayfinder's custom magic effect and spell when content is loaded.
-- Records created here are part of the content set, so ids are stable across saves.
local content = require('openmw.content')

-- LOAD has no player settings. Share the content detector with PLAYER
-- so spell records and automatic UI selection follow the same edition.
local ENGLISH = {
  spell_name = "Wayfinder's Sight",
  spell_desc = 'Reveals the way to your current quest destination as a trail in the world.',
  guide_spell_name = "Wayfinder's Guide",
  guide_spell_desc = 'Opens the Wayfinder quest window.',
}
local function chooseStrings()
  local okL, locales = pcall(require, 'scripts.wayfinder.data.locales')
  if not okL or type(locales) ~= 'table' then return ENGLISH, 'en', 'no locales' end
  local function readName(id)
    for _, list in ipairs({ content.potions, content.miscs, content.ingredients, content.lights }) do
      local ok, r = pcall(function() return list.records[id] end)
      if ok and r and type(r.name) == 'string' and r.name ~= '' then return r.name end
    end
  end
  local Locale = require('scripts.wayfinder.logic.locale')
  local choice = Locale.choose(locales, 'auto', function(key) return content.gameSettings.records[key] end, readName)
  local best = choice.locale
  local okS, strings = pcall(require, 'scripts.wayfinder.logic.strings_' .. best)
  if not okS then return ENGLISH, best, 'no strings ' .. best end
  return strings, best, choice.reason
end
local strings, strLocale, strInfo = chooseStrings()
print('[Wayfinder] load: spell language=' .. strLocale .. ' probe=' .. strInfo)

local EFFECT_ID = 'wayfinderssight'
local SPELL_ID = 'wayfinders_sight'
local GUIDE_EFFECT_ID = 'wayfindersguide'
local GUIDE_SPELL_ID = 'wayfinders_guide'

-- Template: detectkey. A custom id has no engine behaviour bound to it, so the effect does nothing on its own;
-- the player script only polls whether the spell is active.
local template = content.magicEffects.records['detectkey']
if template then
  content.magicEffects.records[EFFECT_ID] = {
    template = template,
    name = strings.spell_name or ENGLISH.spell_name,
    description = strings.spell_desc or ENGLISH.spell_desc,
    icon = 'icons\\s\\tx_s_mark.dds',
    school = 'mysticism',
    harmful = false,
    allowsSpellmaking = false,
    allowsEnchanting = false,
  }
  content.spells.records[SPELL_ID] = {
    name = strings.spell_name or ENGLISH.spell_name,
    type = content.spells.TYPE.Spell,
    cost = 5,
    isAutocalc = false,
    starterSpellFlag = false,
    alwaysSucceedFlag = true,
    effects = {
      { id = EFFECT_ID, range = content.RANGE.Self, area = 0, duration = 30, magnitudeMin = 1, magnitudeMax = 1 },
    },
  }
  content.magicEffects.records[GUIDE_EFFECT_ID] = {
    template = template,
    name = strings.guide_spell_name or ENGLISH.guide_spell_name,
    description = strings.guide_spell_desc or ENGLISH.guide_spell_desc,
    icon = 'icons\\s\\tx_s_detect_enchtmt.dds',
    school = 'mysticism',
    harmful = false,
    allowsSpellmaking = false,
    allowsEnchanting = false,
  }
  content.spells.records[GUIDE_SPELL_ID] = {
    name = strings.guide_spell_name or ENGLISH.guide_spell_name,
    type = content.spells.TYPE.Spell,
    cost = 0,
    isAutocalc = false,
    starterSpellFlag = false,
    alwaysSucceedFlag = true,
    effects = {
      { id = GUIDE_EFFECT_ID, range = content.RANGE.Self, area = 0, duration = 2, magnitudeMin = 1, magnitudeMax = 1 },
    },
  }
end
