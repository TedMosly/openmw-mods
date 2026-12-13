-- non-keyboard triggers: settings quick actions, Wayfinder's Guide spell, built-in journal integration
local H = dofile('tests/helper.lua')
local Triggers = require('scripts.wayfinder.logic.triggers')
local I18n = require('scripts.wayfinder.logic.i18n')

-- 1. settings quick-action counters ----------------------------------------------------------------------------
local tr = Triggers.new()
-- persisted counters from a previous session must not fire on startup seed
tr:seedActions({ actOpenLog = 4, actOpenHere = 2, actNextQuest = 7, actPrevQuest = 1 })
H.eq(
  #tr:pollActions({ actOpenLog = 4, actOpenHere = 2, actNextQuest = 7, actPrevQuest = 1 }),
  0,
  'seeded values do not fire'
)

-- clicking individual buttons increments their counter and fires once
local acts = tr:pollActions({ actOpenLog = 5, actOpenHere = 2, actNextQuest = 7, actPrevQuest = 1 })
H.eq(#acts, 1, 'one action fired')
H.eq(acts[1], 'openLog', 'openLog fired')
H.eq(
  #tr:pollActions({ actOpenLog = 5, actOpenHere = 2, actNextQuest = 7, actPrevQuest = 1 }),
  0,
  'unchanged poll is silent'
)

acts = tr:pollActions({ actOpenLog = 5, actOpenHere = 3, actNextQuest = 8, actPrevQuest = 2 })
H.eq(#acts, 3, 'three actions in order')
H.eq(acts[1], 'openHere', 'first is openHere')
H.eq(acts[2], 'nextQuest', 'second is nextQuest')
H.eq(acts[3], 'prevQuest', 'third is prevQuest')

-- clicking OpenMW's group "Reset" button resets all settings to default 0 -> must NOT fire any action
acts = tr:pollActions({ actOpenLog = 0, actOpenHere = 0, actNextQuest = 0, actPrevQuest = 0 })
H.eq(#acts, 0, 'group Reset to 0 fires nothing')

-- clicking a button again after Reset (0 -> 1) fires normally
acts = tr:pollActions({ actOpenLog = 1, actOpenHere = 0, actNextQuest = 0, actPrevQuest = 0 })
H.eq(#acts, 1, 'click after Reset fires')
H.eq(acts[1], 'openLog', 'openLog after Reset')

-- nil / malformed storage tables are tolerated
local trEmpty = Triggers.new()
trEmpty:seedActions(nil)
H.eq(#trEmpty:pollActions(nil), 0, 'nil poll tolerated')
H.eq(#trEmpty:pollActions({ actOpenLog = 'garbage' }), 0, 'non-numeric value ignored')

-- deferred Settings-menu window open while MainMenu/Options has the world paused
local trDef = Triggers.new()
H.eq(trDef:onMenuAction('openLog', true), 'closeAll', 'dismiss Options before opening')
H.eq(trDef:onMenuAction('openHere', true), 'closeAll', 'replace pending request')
H.eq(trDef:onMenuAction('nextQuest', true), 'nextQuest', 'cycle without closing Options')
H.eq(trDef:flushPendingOpen(true), nil, 'still paused')
H.eq(trDef:flushPendingOpen(false), 'openHere', 'last request wins')
H.eq(trDef:flushPendingOpen(false), nil, 'only opens once')
trDef:onMenuAction('openHere', true)
H.eq(trDef:onMenuAction('openLog', false), 'openLog', 'immediate when unpaused')
H.eq(trDef:flushPendingOpen(false), nil, 'immediate dispatch clears older requests')

-- 2. Wayfinder's Guide zero-cost spell -------------------------------------------------------------------------
H.eq(Triggers.wantGuideSpell('guide_quests'), true, 'want spell in quests mode')
H.eq(Triggers.wantGuideSpell('guide_here'), true, 'want spell in here mode')
H.eq(Triggers.wantGuideSpell('guide_off'), false, 'do not want spell when off')
H.eq(Triggers.wantGuideSpell(nil), false, 'nil mode -> off')

-- immediate activeSpell removal path: consecutive casts trigger on back-to-back polls
local ts = Triggers.new()
H.eq(ts:onGuideSpell('guide_quests', false, false), nil, 'inactive -> nil')
H.eq(ts:onGuideSpell('guide_quests', true, true), 'openLog', 'cast + removed -> openLog')
H.eq(
  ts:onGuideSpell('guide_quests', true, true),
  'openLog',
  'immediate recast after removal -> openLog again'
)
H.eq(ts:onGuideSpell('guide_here', true, true), 'openHere', 'guide_here -> openHere')

-- fallback rising-edge path (if activeSpells:remove could not remove the effect)
H.eq(ts:onGuideSpell('guide_quests', true, false), 'openLog', 'first active frame without removal -> openLog')
H.eq(ts:onGuideSpell('guide_quests', true, false), nil, 'still active -> does not re-trigger in a loop')
H.eq(ts:onGuideSpell('guide_quests', false, false), nil, 'effect expired -> reset')
H.eq(ts:onGuideSpell('guide_quests', true, false), 'openLog', 'recast after expiry -> triggers again')

-- disabled spell mode never fires
H.eq(ts:onGuideSpell('guide_off', true, true), nil, 'guide_off ignores active spell')

-- 3. built-in Journal UI mode integration ----------------------------------------------------------------------
-- button mode: overlay buttons while Journal is open, hide otherwise
H.eq(
  Triggers.onJournalUiMode('journal_button', 'Journal', false),
  'showBar',
  'button mode shows bar on Journal'
)
H.eq(
  Triggers.onJournalUiMode('journal_button', 'Journal', true),
  'showBar',
  'switching from Wayfinder to Journal shows bar'
)
H.eq(Triggers.onJournalUiMode('journal_button', 'Interface', false), 'hideBar', 'Interface hides bar')
H.eq(Triggers.onJournalUiMode('journal_button', nil, false), 'hideBar', 'closing UI hides bar')

-- replace mode: 1-tap open from gameplay, 1-tap toggle-close when Wayfinder was already open
H.eq(Triggers.onJournalUiMode('journal_replace', 'Journal', false), 'openLog', 'replace opens Wayfinder')
H.eq(
  Triggers.onJournalUiMode('journal_replace', 'Journal', true),
  'closeAll',
  'replace toggles closed when already open'
)
H.eq(Triggers.onJournalUiMode('journal_replace', nil, false), 'hideBar', 'replace on nil mode hides bar')

-- here mode: 1-tap open "Quests here", 1-tap toggle-close when already open
H.eq(Triggers.onJournalUiMode('journal_here', 'Journal', false), 'openHere', 'journal_here opens Here view')
H.eq(
  Triggers.onJournalUiMode('journal_here', 'Journal', true),
  'closeAll',
  'journal_here toggles closed when already open'
)

-- off mode: never interferes
H.eq(Triggers.onJournalUiMode('journal_off', 'Journal', false), 'hideBar', 'off leaves Journal untouched')
H.eq(Triggers.onJournalUiMode('journal_off', 'Journal', true), 'hideBar', 'off does not intercept')

-- 4. l10n keys exist in both locales for all actions & options -------------------------------------------------
for _, lang in ipairs({ 'en', 'ru' }) do
  I18n.configure(lang, lang)
  for _, a in ipairs(Triggers.ACTIONS) do
    H.ok(I18n.get(a.key) ~= a.key, lang .. ' has ' .. a.key)
    H.ok(I18n.get(a.key .. '_desc') ~= a.key .. '_desc', lang .. ' has ' .. a.key .. '_desc')
    H.ok(I18n.get(a.label) ~= a.label, lang .. ' has ' .. a.label)
  end
  for _, k in ipairs({
    'guide_spell_name',
    'guide_spell_desc',
    'group_actions',
    'group_actions_desc',
    'giveGuideSpell',
    'giveGuideSpell_desc',
    'guide_quests',
    'guide_here',
    'guide_off',
    'journalMode',
    'journalMode_desc',
    'journal_button',
    'journal_replace',
    'journal_here',
    'journal_off',
    'journal_btn_quests',
    'journal_btn_here',
    'notice_here_nokey_1',
    'notice_here_nokey_2',
    'notice_here_nokey_5',
  }) do
    H.ok(I18n.get(k) ~= k, lang .. ' has ' .. k)
  end
end

H.done('test_triggers')
