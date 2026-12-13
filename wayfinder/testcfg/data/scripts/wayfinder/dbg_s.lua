-- Scenario S: non-keyboard triggers (Wayfinder's Guide spell, Journal bar / replacement, Settings quick actions).
local L = require('scripts.wayfinder.dbg_lib')
local beforeQuest
local check = L.check
return {
  steps = {
    {
      at = 1.5,
      name = 'check spells & start quests',
      run = function(c)
        local rec = c.core.magic.spells.records['wayfinders_guide']
        check(c, rec ~= nil, 'wayfinders_guide record exists')
        check(c, rec and rec.cost == 0, 'wayfinders_guide cost == 0')
        check(c, rec and rec.alwaysSucceedFlag == true, 'wayfinders_guide alwaysSucceedFlag')
        local i18n = require('scripts.wayfinder.logic.i18n')
        local settings = c.core.l10n('Wayfinder')
        for _, code in ipairs(require('scripts.wayfinder.data.locales').available) do
          assert(settings(code) == i18n.get(code), 'Missing language option ' .. code)
        end
        check(c, true, 'OpenMW resolves shared language labels')
        local sight = c.core.magic.spells.records['wayfinders_sight']
        check(c, rec and rec.name == i18n.get('guide_spell_name'), 'Guide name matches automatic UI language')
        check(c, sight and sight.name == i18n.get('spell_name'), 'Sight name matches automatic UI language')
        local spells = c.types.Actor.spells(c.self)
        check(c, spells['wayfinders_guide'] ~= nil, 'player received wayfinders_guide')
        L.start(c, 'a1_1_findspymaster', 1)
        L.start(c, 'ms_fargothring', 10)
      end,
    },
    {
      at = 2.5,
      name = 'disable guide spell -> removed',
      run = function(c)
        c.storage.playerSection('SettingsWayfinderBehavior'):set('giveGuideSpell', 'guide_off')
      end,
    },
    {
      at = 3.2,
      name = 'verify removed & re-enable',
      run = function(c)
        local spells = c.types.Actor.spells(c.self)
        check(c, spells['wayfinders_guide'] == nil, 'wayfinders_guide removed when guide_off')
        c.storage.playerSection('SettingsWayfinderBehavior'):set('giveGuideSpell', 'guide_quests')
      end,
    },
    {
      at = 4.0,
      name = 'verify re-added & cast guide spell',
      run = function(c)
        local spells = c.types.Actor.spells(c.self)
        check(c, spells['wayfinders_guide'] ~= nil, 'wayfinders_guide re-added when guide_quests')
        c.types.Actor.activeSpells(c.self):add({ id = 'wayfinders_guide', effects = { 0 } })
      end,
    },
    {
      at = 4.8,
      name = 'verify guide spell opened QuestLog & cleared effect',
      run = function(c)
        check(c, c.QuestLog.isOpen(), 'QuestLog opened by wayfinders_guide')
        check(
          c,
          not c.types.Actor.activeSpells(c.self):isSpellActive('wayfinders_guide'),
          'activeSpell cleared immediately'
        )
        c.QuestLog.close()
        check(c, not c.QuestLog.isOpen(), 'QuestLog closed')
      end,
    },
    {
      at = 5.4,
      name = 'open Journal in button mode',
      run = function(c)
        c.I.UI.addMode('Journal')
      end,
    },
    {
      at = 6.0,
      name = 'verify JournalBar shown above Journal',
      run = function(c)
        check(c, c.JournalBar.isOpen(), 'JournalBar visible in Journal mode')
        c.I.UI.removeMode('Journal')
      end,
    },
    {
      at = 6.6,
      name = 'verify JournalBar hidden & switch to journal_replace',
      run = function(c)
        check(c, not c.JournalBar.isOpen(), 'JournalBar hidden after Journal closed')
        c.storage.playerSection('SettingsWayfinderBehavior'):set('journalMode', 'journal_replace')
      end,
    },
    {
      at = 7.2,
      name = 'press Journal in replace mode -> opens Wayfinder',
      run = function(c)
        c.I.UI.addMode('Journal')
      end,
    },
    {
      at = 7.8,
      name = 'verify replace opened QuestLog, press Journal again to toggle close',
      run = function(c)
        check(c, c.QuestLog.isOpen(), 'journal_replace opened QuestLog')
        check(c, c.I.UI.getMode() == 'Interface', 'UI mode switched to Interface')
        c.I.UI.addMode('Journal') -- exact call omw/input/playercontrols.lua makes when Journal is pressed in Interface mode
      end,
    },
    {
      at = 8.4,
      name = 'verify replace toggled closed & test Settings quick actions',
      run = function(c)
        check(c, not c.QuestLog.isOpen(), 'pressing Journal again closed QuestLog')
        check(c, c.I.UI.getMode() == nil, 'UI mode returned to gameplay (nil)')
        beforeQuest = c.state.selected
        c.actionSection:set('actNextQuest', (tonumber(c.actionSection:get('actNextQuest')) or 0) + 1)
        c.actionSection:set('actOpenHere', (tonumber(c.actionSection:get('actOpenHere')) or 0) + 1)
      end,
    },
    {
      at = 9.2,
      name = 'verify Settings quick actions & Reset safety',
      run = function(c)
        check(
          c,
          beforeQuest and c.state.selected and c.state.selected ~= beforeQuest,
          'actNextQuest switched active quest'
        )
        check(c, c.QuestLog.isOpen(), 'actOpenHere opened QuestLog')
        local info = c.QuestLog.debugInfo()
        c.log('QuestLog info: ' .. info)
        check(
          c,
          info:find('group=place', 1, true) ~= nil and info:find('flt=A---NE', 1, true) ~= nil,
          'actOpenHere set place + Here filters'
        )
        c.QuestLog.close()
        -- simulate Settings group Reset -> 0: must NOT reopen QuestLog
        c.actionSection:set('actOpenLog', 0)
        c.actionSection:set('actOpenHere', 0)
        c.actionSection:set('actNextQuest', 0)
        c.actionSection:set('actPrevQuest', 0)
      end,
    },
    {
      at = 9.9,
      name = 'verify Reset did not trigger & restore defaults',
      run = function(c)
        check(c, not c.QuestLog.isOpen(), 'Settings Reset to 0 did not reopen QuestLog')
        c.storage.playerSection('SettingsWayfinderBehavior'):set('journalMode', 'journal_button')
        c.I.UI.addMode('MainMenu')
      end,
    },
    {
      at = 10.5,
      name = 'request quest window while paused',
      run = function(c)
        check(c, c.core.isWorldPaused(), 'menu paused the world')
        c.actionSection:set('actOpenLog', 1)
      end,
    },
    {
      at = 11.2,
      name = 'verify deferred open and reverse cycle',
      run = function(c)
        check(c, c.QuestLog.isOpen() and c.I.UI.getMode() == 'Interface', 'quest window replaced pause menu')
        check(c, not c.triggerState.pendingOpen, 'deferred request consumed')
        c.QuestLog.close()
        c.actionSection:set('actPrevQuest', 1)
      end,
    },
    {
      at = 11.9,
      name = 'verify previous quest and no reopen',
      run = function(c)
        check(c, beforeQuest and c.state.selected == beforeQuest, 'previous quest restored selection')
        check(c, not c.QuestLog.isOpen(), 'deferred request did not repeat')
        c.log('scenario S complete')
        c.core.quit()
      end,
    },
  },
}
