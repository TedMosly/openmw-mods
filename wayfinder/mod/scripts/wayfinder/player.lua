-- Wayfinder player script: engine glue only. Logic lives in scripts/wayfinder/logic, UI in scripts/wayfinder/ui.
local core = require('openmw.core')
local self = require('openmw.self')
local types = require('openmw.types')
local nearby = require('openmw.nearby')
local util = require('openmw.util')
local storage = require('openmw.storage')
local async = require('openmw.async')
local input = require('openmw.input')
local ui = require('openmw.ui')
local I = require('openmw.interfaces')

local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local Places = require('scripts.wayfinder.logic.places')
local Discover = require('scripts.wayfinder.logic.discover')
local Nav = require('scripts.wayfinder.logic.nav')
local Path = require('scripts.wayfinder.logic.path')
local PathMode = require('scripts.wayfinder.logic.pathmode')
local Compass = require('scripts.wayfinder.logic.compass')
local Triggers = require('scripts.wayfinder.logic.triggers')
local Hud = require('scripts.wayfinder.ui.hud')
local QuestLog = require('scripts.wayfinder.ui.questlog')
local JournalBar = require('scripts.wayfinder.ui.journalbar')

local L10N = 'Wayfinder'
local I18n = require('scripts.wayfinder.logic.i18n')
local U8 = require('scripts.wayfinder.logic.utf8x')
local JournalTitle = require('scripts.wayfinder.logic.journaltitle')
local Locale = require('scripts.wayfinder.logic.locale')
local Translation = require('scripts.wayfinder.logic.translation')
local okLoc, locales = pcall(require, 'scripts.wayfinder.data.locales')
if not okLoc or type(locales) ~= 'table' then
  locales = { default = 'en', available = { 'en' }, interface = { 'en' } }
end
local function l10n(key, args)
  return I18n.get(key, args)
end

--- Live engine name of a record id (any record type that carries a name), for probing and for the live-name fallback.
local RECORD_TYPES = {
  'NPC',
  'Creature',
  'Miscellaneous',
  'Potion',
  'Clothing',
  'Armor',
  'Weapon',
  'Book',
  'Ingredient',
  'Light',
  'Container',
  'Activator',
  'Door',
}
local function liveName(id)
  for _, tn in ipairs(RECORD_TYPES) do
    local T = types[tn]
    if T and T.record then
      local ok, r = pcall(T.record, id)
      if ok and r and type(r.name) == 'string' and r.name ~= '' then
        return r.name
      end
    end
  end
  return nil
end

--- Data locale: explicit setting, else probed from the game (see logic/locale.lua). Decided once per session.
local meta = {}
local dataPrefix = Locale.prefix(locales.default)

local v3 = util.vector3
local SPELL_ID = 'wayfinders_sight'
local GUIDE_SPELL_ID = 'wayfinders_guide'

-- ------------------------------------------------------------------ logging / guards
local debugFlag = false
local testHooks = nil -- optional test-only module (not shipped), see testcfg/
do
  local ok, mod = pcall(require, 'scripts.wayfinder.debug_on')
  if ok and type(mod) == 'table' then
    testHooks = mod
    debugFlag = true
  elseif
    not ok
    and not tostring(mod):find('not found', 1, true)
    and not tostring(mod):find('Module not found', 1, true)
  then
    print('[Wayfinder] test hook module error: ' .. tostring(mod))
  end
end

local function log(msg)
  print('[Wayfinder] ' .. tostring(msg))
end
local function dbg(msg)
  if debugFlag then
    print('[Wayfinder][debug] ' .. tostring(msg))
  end
end

local seenErrors = {}
local function guarded(name, fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then
    local key = name .. ':' .. tostring(err)
    if not seenErrors[key] then
      seenErrors[key] = true
      log('ERROR in ' .. name .. ' (logged once): ' .. tostring(err))
    end
  end
  return ok
end

-- ------------------------------------------------------------------ settings
local GROUP_ACTIONS = 'SettingsWayfinderActions'
local GROUP_DISPLAY, GROUP_BEHAVIOR, GROUP_CONTROLS =
  'SettingsWayfinderDisplay', 'SettingsWayfinderBehavior', 'SettingsWayfinderControls'

local function boolSetting(key, default)
  return {
    key = key,
    renderer = 'checkbox',
    name = key,
    description = key .. '_desc',
    default = default,
    argument = { l10n = 'Interface', trueLabel = 'Yes', falseLabel = 'No' },
  }
end

local TRIGGERS = {
  { key = 'WayfinderToggleLog', setting = 'bindToggleLog', button = input.KEY.K },
  { key = 'WayfinderNextQuest', setting = 'bindNextQuest', button = input.KEY.RightBracket },
  { key = 'WayfinderPrevQuest', setting = 'bindPrevQuest', button = input.KEY.LeftBracket },
  { key = 'WayfinderHere', setting = 'bindHere', button = input.KEY.N, since = 2 },
}

local Profiles = require('scripts.wayfinder.logic.profiles')
local DEFAULTS = {
  guidanceProfile = 'wf_custom',
  enableCompass = true,
  enableMarker = true,
  pathMode = 'spell',
  giveSpell = true,
  giveGuideSpell = 'guide_quests',
  journalMode = 'journal_button',
  showSecondary = true,
  compassWidth = 45,
  distanceUnits = 'meters',
  language = 'auto',
  dataLanguage = 'auto',
  autoSwitch = true,
  allowTravel = true,
  allowTeleport = true,
  debug = false,
  notifyHere = true,
  repairIsobel = false,
  showBlocked = true,
}

guarded('register settings', function()
  I.Settings.registerPage({ key = 'Wayfinder', l10n = L10N, name = 'page_name', description = 'page_desc' })
  local actionSettings = {}
  for _, a in ipairs(Triggers.ACTIONS) do
    actionSettings[#actionSettings + 1] = {
      key = a.key,
      renderer = 'wayfinderAction',
      name = a.key,
      description = a.key .. '_desc',
      default = 0,
      argument = { l10n = L10N, label = a.label },
    }
  end
  I.Settings.registerGroup({
    key = GROUP_ACTIONS,
    page = 'Wayfinder',
    l10n = L10N,
    name = 'group_actions',
    description = 'group_actions_desc',
    permanentStorage = true,
    order = 0,
    settings = actionSettings,
  })
  I.Settings.registerGroup({
    key = GROUP_DISPLAY,
    page = 'Wayfinder',
    l10n = L10N,
    name = 'group_display',
    permanentStorage = true,
    order = 1,
    settings = {
      {
        key = 'guidanceProfile',
        renderer = 'select',
        name = 'guidanceProfile',
        description = 'guidanceProfile_desc',
        default = DEFAULTS.guidanceProfile,
        argument = { l10n = L10N, items = Profiles.items },
      },
      {
        key = 'language',
        renderer = 'select',
        name = 'language',
        description = 'language_desc',
        default = DEFAULTS.language,
        argument = { l10n = L10N, items = Locale.items(locales.interface) },
      },
      {
        key = 'dataLanguage',
        renderer = 'select',
        name = 'dataLanguage',
        description = 'dataLanguage_desc',
        default = DEFAULTS.dataLanguage,
        argument = { l10n = L10N, items = Locale.items(locales.available) },
      },
      boolSetting('enableCompass', DEFAULTS.enableCompass),
      boolSetting('enableMarker', DEFAULTS.enableMarker),
      {
        key = 'pathMode',
        renderer = 'select',
        name = 'pathMode',
        description = 'pathMode_desc',
        default = DEFAULTS.pathMode,
        argument = { l10n = L10N, items = { 'spell', 'always', 'off' } },
      },
      boolSetting('showSecondary', DEFAULTS.showSecondary),
      {
        key = 'compassWidth',
        renderer = 'number',
        name = 'compassWidth',
        description = 'compassWidth_desc',
        default = DEFAULTS.compassWidth,
        argument = { integer = true, min = 20, max = 90 },
      },
      {
        key = 'distanceUnits',
        renderer = 'select',
        name = 'distanceUnits',
        description = 'distanceUnits_desc',
        default = DEFAULTS.distanceUnits,
        argument = { l10n = L10N, items = { 'meters', 'feet', 'units' } },
      },
    },
  })
  I.Settings.registerGroup({
    key = GROUP_BEHAVIOR,
    page = 'Wayfinder',
    l10n = L10N,
    name = 'group_behavior',
    permanentStorage = true,
    order = 2,
    settings = {
      boolSetting('autoSwitch', DEFAULTS.autoSwitch),
      boolSetting('giveSpell', DEFAULTS.giveSpell),
      {
        key = 'giveGuideSpell',
        renderer = 'select',
        name = 'giveGuideSpell',
        description = 'giveGuideSpell_desc',
        default = DEFAULTS.giveGuideSpell,
        argument = { l10n = L10N, items = { 'guide_quests', 'guide_here', 'guide_off' } },
      },
      {
        key = 'journalMode',
        renderer = 'select',
        name = 'journalMode',
        description = 'journalMode_desc',
        default = DEFAULTS.journalMode,
        argument = {
          l10n = L10N,
          items = { 'journal_button', 'journal_replace', 'journal_here', 'journal_off' },
        },
      },
      boolSetting('allowTravel', DEFAULTS.allowTravel),
      boolSetting('allowTeleport', DEFAULTS.allowTeleport),
      boolSetting('notifyHere', DEFAULTS.notifyHere),
      boolSetting('showBlocked', DEFAULTS.showBlocked),
      boolSetting('repairIsobel', DEFAULTS.repairIsobel),
      boolSetting('debug', DEFAULTS.debug),
    },
  })
  local controls = {}
  for _, t in ipairs(TRIGGERS) do
    controls[#controls + 1] = {
      key = t.setting,
      renderer = 'inputBinding',
      name = t.setting,
      description = t.setting .. '_desc',
      default = t.key,
      argument = { type = 'trigger', key = t.key },
    }
  end
  I.Settings.registerGroup({
    key = GROUP_CONTROLS,
    page = 'Wayfinder',
    l10n = L10N,
    name = 'group_controls',
    permanentStorage = true,
    order = 3,
    settings = controls,
  })
end)

local sections = {
  [GROUP_DISPLAY] = storage.playerSection(GROUP_DISPLAY),
  [GROUP_BEHAVIOR] = storage.playerSection(GROUP_BEHAVIOR),
}
local actionSection = storage.playerSection(GROUP_ACTIONS)
local triggerState = Triggers.new()
pcall(function()
  triggerState:seedActions(actionSection:asTable())
end)

local cfg = {}
local settingsRev = 0
local lastGive = -100
local syncJournalBar -- forward declaration
local function loadSettings(choice)
  for k, default in pairs(DEFAULTS) do
    local v
    for _, sec in pairs(sections) do
      local x = sec:get(k)
      if x ~= nil then
        v = x
      end
    end
    if v == nil then
      v = default
    end
    cfg[k] = v
  end
  Profiles.apply(cfg)
  if cfg.debug then
    debugFlag = true
  end
  if not choice then
    choice = Locale.choose(locales, cfg.dataLanguage, core.getGMST, liveName)
    dataPrefix = Locale.prefix(choice.locale)
    local ok, metadata = pcall(require, dataPrefix .. 'meta')
    meta = ok and type(metadata) == 'table' and metadata or {}
  end
  I18n.configure(cfg.language, choice.locale)
  lastGive = -100
  if syncJournalBar then
    syncJournalBar()
  end
  return choice
end
local dataChoice = loadSettings()
for _, sec in pairs(sections) do
  sec:subscribe(async:callback(function()
    loadSettings(dataChoice)
    settingsRev = settingsRev + 1
  end))
end

-- ------------------------------------------------------------------ input triggers + default bindings
guarded('register triggers', function()
  for _, t in ipairs(TRIGGERS) do
    input.registerTrigger({
      key = t.key,
      l10n = L10N,
      name = t.key .. '_name',
      description = t.key .. '_description',
    })
  end
  -- default keys are written once per generation; a later generation only adds its own new triggers
  local playerMeta = storage.playerSection('WayfinderMeta')
  local bindings = storage.playerSection('OMWInputBindings')
  for gen = 1, 2 do
    local flag = 'defaultBindingsV' .. gen
    if not playerMeta:get(flag) then
      for _, t in ipairs(TRIGGERS) do
        if (t.since or 1) == gen and bindings:get(t.key) == nil then
          bindings:set(t.key, { device = 'keyboard', button = t.button, type = 'trigger', key = t.key })
        end
      end
      playerMeta:set(flag, true)
    end
  end
end)

-- ------------------------------------------------------------------ core objects
local Topics = require('scripts.wayfinder.logic.topics')
local topics = Topics.new(function()
  return core.dialogue.topic.records
end, function()
  return types.Player.journal(self).topics
end)

-- Translation overlays reuse a native build; names and topics are read from the installed game.
local dataOpts = { prefix = dataPrefix, live = liveName, preferLive = dataChoice.liveFallback }
if meta.fallback then
  local okT, trTable = pcall(require, dataPrefix .. 'tr')
  local okN, enNames = pcall(require, Locale.prefix(meta.fallback) .. 'names')
  local function liveTopic(infoId, expected)
    local t = topics:lookup(infoId, expected)
    return t and t.name or nil
  end
  local function liveTitle(qid)
    local rec = core.dialogue.journal.records[qid]
    return rec and rec.questName or nil
  end
  local overlay = Translation.new({
    tr = okT and trTable or {},
    enNames = okN and enNames or {},
    liveName = liveName,
    liveTopic = liveTopic,
    liveTitle = liveTitle,
    extra = (function()
      local ok, x = pcall(require, dataPrefix .. 'extra')
      return ok and x or {}
    end)(),
  })
  dataOpts.fallbackPrefix = Locale.prefix(meta.fallback)
  dataOpts.translate = overlay.translate
  if not okT then
    log('translation table missing: ' .. tostring(trTable))
  end
end
local data = Data.new(dataOpts)
local resolver = Resolver.new(data)
resolver.altPlaces = require('scripts.wayfinder.logic.actorplaces').merge(
  data:load('actor_places'),
  require('scripts.wayfinder.data.actor_place_fixes')
)
-- Use installed titles for indexed mainland quests and started records outside the index.
local state = State.new({
  showBlocked = function()
    return cfg.showBlocked
  end,
  data = data,
  autoSwitch = function()
    return cfg.autoSwitch
  end,
  journalTitle = function(id)
    return JournalTitle.resolve(core.dialogue.journal.records, id, dataChoice.locale)
  end,
})
-- faction names for locked starts ("Fighters Guild" in the game's language)
state.factionName = function(id)
  local ok, n = pcall(function()
    local r = core.factions and core.factions.records and core.factions.records[id]
    return r and r.name
  end)
  return ok and type(n) == 'string' and n ~= '' and n or nil
end
-- "Faction: rank title" for a rank counted from 0 (the record's rank list starts at 1)
state.factionRankName = function(id, rank)
  local ok, n = pcall(function()
    local r = core.factions.records[id]
    local x = r and r.ranks and r.ranks[rank + 1]
    return x and x.name
  end)
  local f = state.factionName(id)
  if ok and type(n) == 'string' and n ~= '' and f then
    return f .. ': ' .. n
  end
  return nil
end
-- "Fighters Guild (expelled)" in the game's language, for a quest the player was thrown out of the faction for
state.expelledName = function(_, base)
  return l10n('log_locked_expelled', { faction = base })
end
---@type WayfinderNav?
local nav
local places = Places.new(data)
local discover = Discover.new({ data = data, state = state, places = places })

local function initNav()
  local world = data:world()
  nav = Nav.new({ world = world, log = log })
  -- names as the journal shows them: the game's own (translated) name where the data uses it, the installed game's
  -- name for records the generated names lack, nothing for unnamed markers (the step then says "go to the destination")
  nav.names = setmetatable({}, {
    __index = function(_, id)
      local ok, n = pcall(data.name, data, id)
      if ok and type(n) == 'string' and n ~= '' then
        return n
      end
      return nil
    end,
  })
  local RouteText = require('scripts.wayfinder.logic.routetext')
  nav.describeFn = function(route)
    return RouteText.describe(route, { world = world, names = nav.names, tr = l10n })
  end
  local nodes = world and world.node_x and #world.node_x or 0
  local sc = {}
  for l, n in pairs(dataChoice.scores) do
    sc[#sc + 1] = l .. '=' .. n
  end
  table.sort(sc)
  log(
    string.format(
      'data locale=%s reason=%s probe=%s/%s liveNames=%s ui=%s gmst=%s',
      dataChoice.locale,
      dataChoice.reason,
      table.concat(sc, ','),
      tostring(dataChoice.probed),
      tostring(dataChoice.liveFallback),
      I18n.lang,
      tostring(dataChoice.gmst)
    )
  )
  log(
    string.format(
      'discovery: %s',
      discover:enabled() and 'on (places + starts)' or 'off (no places/starts data)'
    )
  )
  log(
    string.format(
      'loaded: %d quest groups, world nodes %d, router=%s',
      data:groupCount(),
      nodes,
      nav.real and 'real' or 'fallback'
    )
  )
  for name, err in pairs(data.errors) do
    dbg('data module ' .. name .. ' unavailable: ' .. err)
  end
end
guarded('init nav', initNav)

-- ------------------------------------------------------------------ world queries
local Space = require('scripts.wayfinder.logic.space')
local function currentSpace()
  return Space.of(self.cell, data:world())
end

local function playerFrom()
  local p = self.position
  return { space = currentSpace(), x = p.x, y = p.y, z = p.z }
end

--- Area key of the player's current position (nil when unknown or the discovery data is missing).
local function currentAreaKey()
  if not discover:enabled() then
    return nil
  end
  local sp = currentSpace()
  if not sp then
    return nil
  end
  local p = self.position
  return places:areaOf(sp, p.x, p.y)
end

local function countItem(id)
  local ok, n = pcall(function()
    return types.Actor.inventory(self):countOf(id)
  end)
  return ok and n or 0
end

local live = { index = {}, at = -100, space = nil, sig = '' }
local liveTargetPos
-- Where moved quest actors are now, from the global search (actor_finder.lua): id -> { space, x, y, z, at, ... }
local foundActors, searchAsked, searchEpoch = {}, {}, 0
local ASK_EVERY = 60
local refreshFound = {} -- ids whose last answer is old enough to ask again
local RouteChecks = require('scripts.wayfinder.logic.routechecks')
local DOOR_MATCH, DOOR_MOVED = 250, 2000
-- where a door node leads, from the world graph
local function doorDest(node)
  local w = data:world()
  if not w then
    return nil
  end
  local e = w.edges and w.edges[node]
  local sp, xs, ys, zs = w.node_space, w.node_x, w.node_y, w.node_z
  if not (e and sp and xs and ys and zs) then
    return nil
  end
  for i = 1, #e, 3 do
    if e[i + 2] == 'door' then
      local to = e[i]
      return { node = to, kind = 'door', space = sp[to], x = xs[to], y = ys[to], z = zs[to] }
    end
  end
  return nil
end

-- Match a loaded teleport door by record, proximity and destination.
-- nil means that there was not enough evidence to blacklist the route.
local function doorPresent(wp)
  local w = data:world()
  local ref = w and w.node_ref and w.node_ref[wp.node]
  ref = type(ref) == 'string' and ref ~= '' and ref:lower() or nil
  local dest = doorDest(wp.node)
  local any, uncertain = false, false
  local function matches(d)
    if d.enabled == false then
      return false
    end
    local p = d.position
    local dx, dy, dz = p.x - wp.x, p.y - wp.y, p.z - (wp.z or p.z)
    local dist = dx * dx + dy * dy + dz * dz
    local limit = ref and DOOR_MOVED or DOOR_MATCH
    if dist >= limit * limit then
      return false
    end
    if ref and d.recordId:lower() ~= ref then
      return false
    end
    if not dest or not types.Door or not types.Door.destCell then
      return ref and dist < DOOR_MATCH * DOOR_MATCH or nil
    end
    if types.Door.isTeleport and not types.Door.isTeleport(d) then
      return false
    end
    local cell = types.Door.destCell(d)
    local space = cell and Space.of(cell, w)
    if not space or not Space.known(w, space) then
      return nil
    end
    if space ~= dest.space then
      return false
    end
    -- All exterior cells share '@ext'. Compare the exit point as well when
    -- several doors in this room could be copies of the same record.
    if space == '@ext' and types.Door.destPosition and dest.x and dest.y then
      local exit = types.Door.destPosition(d)
      if exit and Compass.dist2d(exit.x, exit.y, dest.x, dest.y) > DOOR_MOVED then
        return nil
      end
    end
    return true
  end
  for _, d in ipairs(nearby.doors) do
    any = true
    local ok, here = pcall(matches, d)
    if ok and here then
      return true
    elseif not ok or here == nil then
      uncertain = true
    end
  end
  if any and not uncertain then
    return false
  end
end

local function walkable(wp)
  local opts = nil
  local okb, bounds = pcall(function()
    return types.Actor.getPathfindingAgentBounds(self)
  end)
  if okb and bounds then
    opts = { agentBounds = bounds }
  end
  local ok, status, path = pcall(nearby.findPath, self.position, v3(wp.x, wp.y, wp.z), opts)
  if not ok then
    return nil
  end
  local FS = nearby.FIND_PATH_STATUS
  if status == FS.Success then
    return true
  end
  if status == FS.PartialPath then
    return RouteChecks.partialReachable(wp, path)
  end
end

-- the NPC of a travel service among the loaded actors, enabled and alive (nil when nothing is loaded)
local function providerPresent(wp)
  local any = false
  for _, a in ipairs(nearby.actors) do
    any = true
    local ok, here = pcall(function()
      return a.recordId == wp.ref and a.enabled ~= false and not types.Actor.isDead(a)
    end)
    if ok and here then
      return true
    end
  end
  if not any then
    return nil
  end
  return false
end

local checks = RouteChecks.new(doorPresent, walkable, providerPresent, doorDest)
local deadChanged = false
local relevantDead = {} -- recordIds required dead by the current objectives
local corpseOk = {} -- recordIds a "go to" step leads to: their body is the place to reach

-- Only remember NPCs with a single standalone placement in this edition.
-- A historical kill count alone is not evidence that a dialogue is impossible.
local function observeNPC(id, dead)
  if dead then
    if not types.NPC.records[id] then
      return
    end
    local locs = data:locations(id)
    if not locs or #locs ~= 1 or locs[1][5] then
      return
    end
    state.observedDead[id] = true
  else
    state.observedDead[id] = nil
    if foundActors[id] and (foundActors[id].dead or foundActors[id].disabled) then
      foundActors[id], searchAsked[id], refreshFound[id] = nil, nil, nil
    end
  end
end

local function scanLive(wanted, now, space)
  local idx, parts, alive = {}, {}, {}
  local lists = { nearby.actors, nearby.containers, nearby.items, nearby.activators, nearby.doors }
  local budget = 6000
  live.covered, live.corpses = nil, {}
  for i, lst in ipairs(lists) do
    for _, o in ipairs(lst) do
      budget = budget - 1
      if budget <= 0 then
        break
      end
      local rid = o.recordId
      local corpse = false
      if wanted[rid] and i == 1 and o.enabled ~= false then
        -- corpse sighting: counts as a kill even if the Died event was missed (killed before the mod was active)
        local okd, dead = pcall(types.Actor.isDead, o)
        if okd and not dead and o.enabled ~= false then
          alive[rid] = true
        end
        if okd and dead then
          corpse = true
          if o.enabled ~= false then
            live.corpses[rid] = true
          end
          if state:noteDeath(rid, o.id) then
            deadChanged = true
          end
        end
      end
      if wanted[rid] and (not corpse or corpseOk[rid]) and o.enabled ~= false then
        local p = o.position
        local a = idx[rid]
        if not a then
          a = {}
          idx[rid] = a
        end
        a[#a + 1] = {
          space = space,
          x = p.x,
          y = p.y,
          z = p.z,
          ref = o.id,
          actor = i == 1 and o or nil,
          corpse = corpse,
        }
        parts[#parts + 1] = string.format('%s@%d,%d', rid, math.floor(p.x / 100), math.floor(p.y / 100))
      end
    end
    -- Only the requested IDs were indexed. Never infer absence after a truncated scan.
    if i == 1 and budget > 0 then
      live.covered = wanted
    end
  end
  if live.covered then
    for rid in pairs(live.corpses) do
      if not alive[rid] then
        observeNPC(rid, true)
      end
    end
  end
  for rid in pairs(alive) do
    observeNPC(rid, false)
  end
  table.sort(parts)
  live.index, live.at, live.space = idx, now, space
  local sig = table.concat(parts, ';')
  local changed = sig ~= live.sig or deadChanged
  deadChanged = false
  live.sig = sig
  return changed
end

local function collectIds(w, list)
  Resolver.corpseTargets(list, corpseOk)
  for id in pairs(list.observe or {}) do
    w[id], relevantDead[id] = true, true
  end
  for _, o in ipairs(list) do
    if o.deadId then
      relevantDead[o.deadId] = true
    end
    for _, id in ipairs(o.scanIds or {}) do
      w[id] = true
    end
    for _, id in ipairs(o.liveIds or {}) do
      w[id] = true
    end
    for _, t in ipairs(o.targets or {}) do
      if t.id and not t.space_only then
        w[t.id] = true
      end
      if t.holder then
        w[t.holder] = true
      end
    end
  end
end

local factionStats = data:groupOf('tr_b7_mithrashort') and core.contentFiles.has('TR_Factions.esp') and {}
  or false
local beacon = data:groupOf('tr_m1_fw_outoforder') and core.contentFiles.has('TR_Mainland.esm') and {}
  or false
-- An INFO can append entry 5 without lowering the current index from 10.
-- Read by INFO id, independent of the language or the displayed text.
local absolonHostile = false
-- Refresh on entering/leaving the room and while the player can move items.
-- Keep this runtime-only. On reload the global script reads the chest again.
local salyn = { seq = 0, after = 0 }
local function enamorDeposit()
  local now = core.getRealTime()
  local q = data:quest('tg_ss_enamor')
  local stage = q and q.stages and q.stages[10]
  local dest = stage and stage.objectives and stage.objectives[1]
  local inside = dest and dest.space == currentSpace() or false
  if salyn.inside ~= inside or now >= salyn.after then
    salyn.inside, salyn.after = inside, now + (inside and 1 or 30)
    salyn.seq = salyn.seq + 1
    core.sendGlobalEvent('WayfinderReadSalyn', { player = self, locale = dataChoice.locale, seq = salyn.seq })
  end
  return salyn.contents
end
local berries = require('scripts.wayfinder.logic.belladonna').new()
local function makeCtx(space)
  return {
    space = space,
    from = playerFrom(),
    factions = factionStats,
    atBeacon = beacon and beacon.atBeacon,
    absolonHostile = absolonHostile,
    stageOf = function(id)
      return state:stageOf(id)
    end,
    topicDiscussed = function(id, expected)
      return topics:discussed(id, expected)
    end,
    count = countItem,
    enamorDeposit = enamorDeposit,
    berryTargets = function(from)
      return berries.targets(from, nearby, types, core.getRealTime(), function(site, seq)
        core.sendGlobalEvent('WayfinderFindBerries', { player = self, site = site, seq = seq })
      end)
    end,
    tr = l10n,
    dead = function(id)
      return state:killCount(id)
    end,
    gold = function()
      return countItem('gold_001')
    end,
    manual = function(key)
      return state:isManual(key)
    end,
    live = function(id)
      return live.index[id]
    end,
    liveSpace = live.space,
    observedDead = function(id)
      return state.observedDead[id]
    end,
    corpseSeen = function(id)
      return live.space == space and live.covered and live.covered[id] and live.corpses and live.corpses[id]
    end,
    scannedActor = function(id)
      if not live.covered or not live.covered[id] then
        return false
      end
      return types.NPC.records[id] ~= nil or types.Creature.records[id] ~= nil
    end,
    returned = function(id)
      foundActors[id], searchAsked[id], refreshFound[id] = nil, nil, nil
    end,
    found = function(id)
      -- the last answer stays in use until a newer one arrives (no gap where the old spot comes back);
      -- once it is older than ASK_EVERY a fresh search is requested
      local f = foundActors[id]
      if f and core.getRealTime() - f.at > ASK_EVERY then
        refreshFound[id] = true
      end
      return f
    end,
    isLocked = function(id)
      for _, door in ipairs(nearby.doors) do
        if door.recordId == id then
          return types.Lockable.isLocked(door)
        end
      end
    end,
    -- Some hand-ins transfer the item before the next journal update.
    delivered = function(id, item)
      if live.space ~= space then
        return false
      end
      for _, entry in ipairs(live.index[id] or {}) do
        if entry.actor then
          local ok, n = pcall(function()
            return types.Actor.inventory(entry.actor):countOf(item)
          end)
          if ok and n > 0 then
            return true
          end
        end
      end
      return false
    end,
  }
end

-- Collect the selected and tracked quests before scanning. A quest change can
-- introduce new targets even within the same cell and the same refresh interval.
local function scanGroups(group, tracked, now, space, force)
  local ctx, wanted = makeCtx(space), {}
  ctx.live = nil
  ctx.berryTargets = nil -- collection pass only, no duplicate spatial queries
  relevantDead = {}
  corpseOk = {}
  if group then
    collectIds(wanted, resolver:resolve(group, ctx))
  end
  for _, g in ipairs(tracked) do
    collectIds(wanted, resolver:resolve(g, ctx))
  end
  if not next(wanted) then
    return false
  end
  if not force and live.space == space and now - live.at <= 2 and live.covered then
    local covered = true
    for id in pairs(wanted) do
      if not live.covered[id] then
        covered = false
        break
      end
    end
    if covered then
      return false
    end
  end
  return scanLive(wanted, now, space)
end

-- Previews may use the current scan but must not replace it.
local function resolveGroup(group, space)
  local ctx = makeCtx(space)
  if ctx.liveSpace ~= space then
    ctx.live = nil
  end
  local list, items = resolver:resolve(group, ctx)
  -- actors missing from their spot: ask the global script where they are (at most once a minute per actor)
  for id in pairs(refreshFound) do
    resolver.wantSearch = resolver.wantSearch or {}
    resolver.wantSearch[id] = true
  end
  refreshFound = {}
  if resolver.wantSearch then
    local t = core.getRealTime()
    for id in pairs(resolver.wantSearch) do
      if t - (searchAsked[id] or -1e9) > ASK_EVERY then
        searchAsked[id] = t
        dbg('asking global search for ' .. tostring(id))
        core.sendGlobalEvent(
          'WayfinderFindActor',
          { player = self, id = id, locale = meta.fallback or dataChoice.locale, epoch = searchEpoch }
        )
      end
    end
    resolver.wantSearch = nil
  end
  return list, items
end

-- ------------------------------------------------------------------ navigation refresh
local cur = { group = nil, objectives = {}, items = {}, invSig = '', resolveAt = -100, liveSig = '' }
local dots = { list = {}, key = nil, from = nil, at = -100, status = nil, space = nil }
local pathMode = PathMode.new()
local pathState = { alpha = 0, want = false, spell = false }
local pendingForce = false

local function inventorySig(items)
  local parts = {}
  for _, id in ipairs(items) do
    parts[#parts + 1] = id .. '=' .. countItem(id)
  end
  return table.concat(parts, ',')
end

local lastResolve = { rev = -1, space = nil, inv = '', settings = -1, live = '' }

local function logNavigation(navigation, group, liveChanged)
  local p = navigation.primary
  dbg(
    string.format(
      'nav: group=%s objectives=%d primary=%s route=%s wp=%s',
      group and group.id or 'none',
      #cur.objectives,
      p and (p.objective.key .. ' [' .. (p.objective.hint or '') .. ']') or 'none',
      p and (navigation:describe(p.route)[1] or '?') or 'none',
      p
          and p.wp
          and string.format(
            '%s %.0f,%.0f,%.0f final=%s',
            p.wp.kind or '?',
            p.wp.x,
            p.wp.y,
            p.wp.z,
            tostring(p.wp.final)
          )
        or 'none'
    )
  )
  local nl = 0
  for _ in pairs(live.index) do
    nl = nl + 1
  end
  dbg(
    string.format(
      '  live index: %d ids found nearby (space %s), liveChanged=%s',
      nl,
      tostring(live.space),
      tostring(liveChanged)
    )
  )
  for i, o in ipairs(cur.objectives) do
    dbg(
      string.format(
        '  objective %d: %s/%s action=%s targets=%d hint=%s',
        i,
        o.quest,
        tostring(o.stage),
        o.action,
        #(o.targets or {}),
        o.hint or ''
      )
    )
  end
end

local function refreshNav(now, force)
  if not nav then
    return
  end
  local from = playerFrom()
  if not from.space then
    return
  end
  local group = state:selectedGroup()
  local inv = inventorySig(cur.items)
  local movedExt = false
  if lastResolve.from and from.space == '@ext' and lastResolve.from.space == '@ext' then
    movedExt = Compass.dist2d(from.x, from.y, lastResolve.from.x, lastResolve.from.y) > 300
  end
  local liveTick = (group or cur.hasTracked) and (now - cur.resolveAt > 2.0)
  local needs = force
    or lastResolve.rev ~= state.rev
    or lastResolve.space ~= from.space
    or lastResolve.inv ~= inv
    or lastResolve.settings ~= settingsRev
    or movedExt
    or liveTick
  if not needs then
    return
  end
  cur.resolveAt = now
  lastResolve = { rev = state.rev, space = from.space, inv = inv, settings = settingsRev, from = from }

  cur.group = group
  local tracked = cfg.showSecondary and state:trackedGroups() or {}
  cur.hasTracked = #tracked > 0
  local liveChanged = scanGroups(group, tracked, now, from.space, force)
  if group then
    cur.objectives, cur.items = resolveGroup(group, from.space)
  else
    cur.objectives, cur.items = {}, {}
  end
  local secondary, signatures, watching = {}, {}, {}
  for _, id in ipairs(cur.items) do
    watching[id] = true
  end
  for _, g in ipairs(tracked) do
    local list, watched = resolveGroup(g, from.space)
    for _, id in ipairs(watched or {}) do
      if not watching[id] then
        cur.items[#cur.items + 1] = id
        watching[id] = true
      end
    end
    if #list > 0 then
      secondary[#secondary + 1] = { group = g.id, objectives = list }
      signatures[#signatures + 1] = Resolver.signature(list)
    end
  end
  -- Store the signature for this set, not the previous selection's items.
  inv = inventorySig(cur.items)
  lastResolve.inv = inv
  local sig = table.concat({
    state.rev,
    Resolver.signature(cur.objectives),
    inv,
    settingsRev,
    tostring(cfg.allowTravel),
    tostring(cfg.allowTeleport),
    table.concat(signatures, '/'),
  }, '|')
  -- the routed actor walked away from where the route ends (more than ~4 m): build the route again
  local drift = false
  local pr = nav.primary
  if
    not force
    and pr
    and pr.route
    and pr.route.target
    and pr.route.target.x
    and live.space == from.space
    and pr.route.target.space == from.space
  then
    local lx, ly = liveTargetPos(pr, pr.route.target)
    if lx and Compass.dist2d(lx, ly, pr.route.target.x, pr.route.target.y) > 300 then
      drift = true
    end
  end
  local recomputed = nav:update(from, {
    sig = sig,
    objectives = cur.objectives,
    secondary = secondary,
    force = force or drift,
    settings = checks:settings(from.space, cfg),
    hasItem = function(id)
      return countItem(id) > 0
    end,
  })
  local reason = checks:observe(nav.primary, from, now)
  if reason then
    dbg(reason)
    settingsRev = settingsRev + 1
  end
  if recomputed then
    dots.key = nil
    if debugFlag then
      logNavigation(nav, group, liveChanged)
    end
  end
end

-- ------------------------------------------------------------------ path dots (nearby.findPath)
local statusNames = nil
local function statusName(s)
  if not statusNames then
    statusNames = {}
    for k, v in pairs(nearby.FIND_PATH_STATUS) do
      statusNames[v] = k
    end
  end
  return statusNames[s] or tostring(s)
end

local function updateDots(now)
  local p = nav and nav.primary
  local wp = p and p.wp
  local space = currentSpace()
  if dots.space ~= space then
    dots.list, dots.key, dots.space = {}, nil, space
  end
  if not (pathState.want and wp) then
    if not pathState.want and pathState.alpha <= 0 and #dots.list > 0 then
      dots.list = {}
      dots.key = nil
    end
    return
  end
  local pos = self.position
  local key = string.format('%s:%.0f:%.0f:%.0f', wp.space, wp.x, wp.y, wp.z or 0)
  local moved = dots.from and Compass.dist3d({ x = pos.x, y = pos.y, z = pos.z }, dots.from) or 1e9
  if key == dots.key and moved < 200 then
    return
  end
  if now - dots.at < 0.5 then
    return
  end
  dots.at = now
  dots.key = key
  dots.from = { x = pos.x, y = pos.y, z = pos.z }
  local opts = nil
  local okb, bounds = pcall(function()
    return types.Actor.getPathfindingAgentBounds(self)
  end)
  if okb and bounds then
    opts = { agentBounds = bounds }
  end
  local ok, status, path = pcall(nearby.findPath, pos, v3(wp.x, wp.y, wp.z), opts)
  if not ok then
    dbg('findPath error: ' .. tostring(status))
    dots.list = {}
    return
  end
  dots.status = status
  local FS = nearby.FIND_PATH_STATUS
  if (status == FS.Success or status == FS.PartialPath) and path and #path > 1 then
    local pts = { { x = pos.x, y = pos.y, z = pos.z } }
    for _, q in ipairs(path) do
      pts[#pts + 1] = { x = q.x, y = q.y, z = q.z + 15 }
    end
    dots.list = Path.resample(pts, 150, 30, 120)
  else
    dots.list = {}
  end
  dbg(
    string.format('findPath status=%s points=%d dots=%d', statusName(status), path and #path or 0, #dots.list)
  )
end

-- ------------------------------------------------------------------ quest sync
local function readQuests()
  local out = {}
  local qs = types.Player.quests(self)
  for id, q in pairs(qs) do
    if q.started then
      out[id:lower()] = { stage = q.stage, started = true, finished = q.finished and true or false }
    end
  end
  return out
end

local function seedFromJournal()
  local order = {}
  local ok = pcall(function()
    local entries = types.Player.journal(self).journalTextEntries
    for i = 1, #entries do
      local e = entries[i]
      if e.questId then
        order[#order + 1] = e.questId
      end
    end
  end)
  if ok then
    state:seed(order)
  end
end

local seeded = false
local lastSync = -100
local function hasAbsolonReply()
  local entries = types.Player.journal(self).journalTextEntries
  for i = #entries, 1, -1 do
    local entry = entries[i]
    if entry.questId and entry.questId:lower() == 'tr_m1_fw_mg07a' then
      return entry.id == '3013155761889512475'
    end
  end
  return false
end

local function resync(now, reason)
  if not seeded then
    seedFromJournal()
    seeded = true
  end
  lastSync = now
  local changed, ids = state:resync(readQuests())
  local hostile = false
  if state:stageOf('tr_m1_fw_mg07a') == 10 then
    local ok, found = pcall(hasAbsolonReply)
    hostile = ok and found or false
  end
  if hostile ~= absolonHostile then
    absolonHostile = hostile
    pendingForce = true
    settingsRev = settingsRev + 1
  end
  if changed then
    dbg(
      string.format(
        'resync (%s): changed %s; active groups=%d selected=%s',
        reason,
        table.concat(ids, ','),
        #state:activeGroups(),
        tostring(state.selected)
      )
    )
  end
end

local function setActive(gid)
  if state:select(gid) then
    local g = state:group(gid)
    ui.showMessage(l10n('notice_active', { name = g and g.name or gid }))
    pendingForce = true
  end
end

local function cycle(dir)
  local g = state:cycle(dir)
  if g then
    ui.showMessage(l10n('notice_active', { name = g.name }))
    pendingForce = true
  else
    ui.showMessage(l10n('notice_none'))
  end
end

-- ------------------------------------------------------------------ "quests here" announcement
local areaTrack = { current = nil, pending = nil, since = 0, ready = false, announced = {}, polled = -100 }

local CONTROLLER_NAMES = {
  [input.CONTROLLER_BUTTON.A] = 'A',
  [input.CONTROLLER_BUTTON.B] = 'B',
  [input.CONTROLLER_BUTTON.X] = 'X',
  [input.CONTROLLER_BUTTON.Y] = 'Y',
  [input.CONTROLLER_BUTTON.Back] = 'Back',
  [input.CONTROLLER_BUTTON.Guide] = 'Guide',
  [input.CONTROLLER_BUTTON.Start] = 'Start',
  [input.CONTROLLER_BUTTON.LeftStick] = 'L3',
  [input.CONTROLLER_BUTTON.RightStick] = 'R3',
  [input.CONTROLLER_BUTTON.LeftShoulder] = 'LB',
  [input.CONTROLLER_BUTTON.RightShoulder] = 'RB',
  [input.CONTROLLER_BUTTON.DPadUp] = 'D-Pad Up',
  [input.CONTROLLER_BUTTON.DPadDown] = 'D-Pad Down',
  [input.CONTROLLER_BUTTON.DPadLeft] = 'D-Pad Left',
  [input.CONTROLLER_BUTTON.DPadRight] = 'D-Pad Right',
}

local function hereKeyName()
  local name = nil
  pcall(function()
    local all = storage.playerSection('OMWInputBindings'):asTable()
    for _, b in pairs(all) do
      if type(b) == 'table' and b.key == 'WayfinderHere' and b.type == 'trigger' and b.button then
        if b.device == 'keyboard' and input.getKeyName then
          local n = input.getKeyName(b.button)
          if type(n) == 'string' and n ~= '' then
            name = n
          end
        elseif b.device == 'controller' then
          name = CONTROLLER_NAMES[b.button]
        elseif b.device == 'mouse' then
          name = 'Mouse ' .. tostring(b.button)
        end
      end
    end
  end)
  return name
end

local function announceArea(area)
  if not cfg.notifyHere or areaTrack.announced[area] then
    return
  end
  local a = places:area(area)
  if not a or a.wild then
    return
  end -- wilderness: only the key lists it, no message while walking around
  local n = #discover:hereUnstarted(area, true)
  if n == 0 then
    return
  end
  areaTrack.announced[area] = true
  dbg(string.format('announce area %s: %d available unstarted', area, n))
  local key = hereKeyName()
  if key then
    ui.showMessage(l10n('notice_here_' .. I18n.plural(n), { area = a.name or '?', count = n, key = key }))
  else
    ui.showMessage(l10n('notice_here_nokey_' .. I18n.plural(n), { area = a.name or '?', count = n }))
  end
end

--- Debounced area change detection: a new area must hold for 2 s; the first area after (re)load is silent.
local function trackArea(now)
  if now - areaTrack.polled < 0.5 then
    return
  end
  areaTrack.polled = now
  local a = currentAreaKey()
  if not a then
    return
  end
  if not areaTrack.ready then
    areaTrack.ready, areaTrack.current, areaTrack.pending = true, a, nil
    return
  end
  if a == areaTrack.current then
    areaTrack.pending = nil
    return
  end
  if areaTrack.pending ~= a then
    areaTrack.pending, areaTrack.since = a, now
    return
  end
  if now - areaTrack.since >= 2 then
    areaTrack.current, areaTrack.pending = a, nil
    announceArea(a)
  end
end

-- ------------------------------------------------------------------ quest log wiring
QuestLog.init({
  state = state,
  l10n = l10n,
  log = log,
  discover = discover,
  currentArea = currentAreaKey,
  loadPrefs = function()
    local ok, v = pcall(function()
      return storage.playerSection('WayfinderMeta'):get('questPrefs')
    end)
    if not ok or v == nil then
      return nil
    end
    local t = {}
    pcall(function()
      t = { unstarted = v.unstarted and true or false, group = v.group }
    end)
    return t
  end,
  savePrefs = function(t)
    local ok, err = pcall(function()
      storage.playerSection('WayfinderMeta'):set('questPrefs', t)
    end)
    if not ok then
      log('savePrefs failed: ' .. tostring(err))
    end
  end,
  objectivesFor = function(group)
    if
      cur.group
      and cur.group.id == group.id
      and lastResolve.rev == state.rev
      and lastResolve.space == currentSpace()
      and lastResolve.inv == inventorySig(cur.items)
      and lastResolve.settings == settingsRev
    then
      return cur.objectives
    end
    local space = currentSpace()
    local list = resolveGroup(group, space or '@ext')
    return list
  end,
  routeRevision = function()
    return settingsRev .. '/' .. (nav and nav.rev or 0)
  end,
  --- Side query: route for any quest, without touching the active navigation state.
  routeFor = function(group, objectives)
    if not nav then
      return { lines = {}, none = true }
    end
    if
      cur.group
      and cur.group.id == group.id
      and nav.primary
      and lastResolve.rev == state.rev
      and lastResolve.space == currentSpace()
      and lastResolve.inv == inventorySig(cur.items)
      and lastResolve.settings == settingsRev
    then
      local r = nav.primary.route
      return { lines = nav:describe(r), relaxed = r.relaxed and true or false }
    end
    local list = objectives or {}
    local has = false
    for _, o in ipairs(list) do
      if not o.waiting and not o.alternativeOnly and o.targets and #o.targets > 0 then
        has = true
        break
      end
    end
    if not has then
      return { lines = {}, none = false }
    end
    local from = playerFrom()
    local _obj, route = nav:routeFor(from, list, checks:settings(from.space, cfg), function(id)
      return countItem(id) > 0
    end)
    if not route then
      return { lines = {}, none = true }
    end
    return { lines = nav:describe(route), relaxed = route.relaxed and true or false }
  end,
  toggleTracked = function(gid)
    state:toggleTracked(gid)
    pendingForce = true
    settingsRev = settingsRev + 1
  end,
  setHidden = function(gid, v)
    state:setHidden(gid, v)
    pendingForce = true
    settingsRev = settingsRev + 1
  end,
  loadGeometry = function()
    local ok, v = pcall(function()
      return storage.playerSection('WayfinderMeta'):get('questWindow')
    end)
    if not ok or v == nil then
      return nil
    end
    local g = {}
    local okc = pcall(function()
      g = { x = v.x, y = v.y, w = v.w, h = v.h }
    end) -- storage returns a read-only view
    if not okc or not (g.w and g.h) then
      return nil
    end
    return g
  end,
  saveGeometry = function(g)
    local ok, err = pcall(function()
      storage.playerSection('WayfinderMeta'):set('questWindow', g)
    end)
    if not ok then
      log('saveGeometry failed: ' .. tostring(err))
    end
  end,
  markDone = function(key, v)
    state:setManual(key, v)
    pendingForce = true
    settingsRev = settingsRev + 1
  end,
  isMarked = function(key)
    return state:isManual(key)
  end,
  debug = function()
    return debugFlag
  end,
  journalFor = function(group)
    local ids = {}
    for _, id in ipairs(group.started) do
      ids[id] = true
    end
    local out = {}
    pcall(function()
      for _, e in ipairs(types.Player.journal(self).journalTextEntries) do
        if e.questId and ids[e.questId:lower()] then
          out[#out + 1] = e
        end
      end
    end)
    local rev = {}
    for i = #out, 1, -1 do
      rev[#rev + 1] = out[i]
    end
    return rev
  end,
  setActive = setActive,
  changed = function()
    pendingForce = true
    settingsRev = settingsRev + 1
  end,
})

-- Only the explicit full journal shows names in Explorer. All local shortcuts share this handler.
local function showLocalQuests(toggle)
  if cfg.guidanceProfile ~= 'wf_explorer' or not discover:enabled() then
    if toggle then
      QuestLog.toggleHere()
    else
      QuestLog.openHere()
    end
    return
  end
  if QuestLog.isOpen() then
    QuestLog.close()
  end
  if I.UI.getMode() == 'Journal' then
    I.UI.removeMode('Journal')
  end
  local area = currentAreaKey()
  local a = places:area(area)
  if not a then
    ui.showMessage(l10n('wf_no_area'))
    return
  end
  local region = places:regionOf(area)
  local n = #discover:hereUnstarted(area, true)
  local msg = l10n('notice_here_nokey_' .. I18n.plural(n), { area = a.name, count = n })
  if region then
    local done, total = discover:regionProgress(region)
    msg = msg
      .. '\n'
      .. l10n('wf_region', { region = places:regionName(region) or a.name, done = done, total = total })
  end
  ui.showMessage(msg)
end

JournalBar.init({
  l10n = l10n,
  log = log,
  openLog = function()
    QuestLog.open()
  end,
  openHere = function()
    showLocalQuests(false)
  end,
})

local function runTriggerAction(act)
  if act == 'openLog' then
    JournalBar.hide()
    QuestLog.open()
  elseif act == 'openHere' then
    JournalBar.hide()
    showLocalQuests(false)
  elseif act == 'nextQuest' then
    cycle(1)
  elseif act == 'prevQuest' then
    cycle(-1)
  elseif act == 'closeAll' then
    JournalBar.hide()
    QuestLog.close()
    if I.UI.getMode() ~= nil then
      I.UI.setMode()
    end
  elseif act == 'showBar' then
    JournalBar.show({ showHere = discover:enabled() })
  elseif act == 'hideBar' then
    JournalBar.hide()
  end
end

function syncJournalBar()
  if I.UI.getMode() == 'Journal' and cfg.journalMode == 'journal_button' and not QuestLog.isOpen() then
    JournalBar.show({ showHere = discover:enabled() })
  else
    JournalBar.hide()
  end
end

actionSection:subscribe(async:callback(function()
  guarded('settings actions', function()
    local paused = core.isWorldPaused()
    for _, act in ipairs(triggerState:pollActions(actionSection:asTable())) do
      dbg('settings action: ' .. tostring(act) .. ' (paused=' .. tostring(paused) .. ')')
      runTriggerAction(triggerState:onMenuAction(act, paused))
    end
  end)
end))

guarded('trigger handlers', function()
  input.registerTriggerHandler(
    'WayfinderToggleLog',
    async:callback(function()
      guarded('toggle log', QuestLog.toggle)
    end)
  )
  input.registerTriggerHandler(
    'WayfinderHere',
    async:callback(function()
      guarded('quests here', showLocalQuests, true)
    end)
  )
  input.registerTriggerHandler(
    'WayfinderNextQuest',
    async:callback(function()
      guarded('next quest', cycle, 1)
    end)
  )
  input.registerTriggerHandler(
    'WayfinderPrevQuest',
    async:callback(function()
      guarded('prev quest', cycle, -1)
    end)
  )
end)

-- ------------------------------------------------------------------ frame loops
local startReal = nil
local hudAccum = 0
local hudBuilt = false

-- Current position of the routed actor/object, read every frame from the engine object (the scan is a 2 s snapshot).
-- Among several copies of the same record, the one nearest to the routed point is used.
local function livePosOf(entry)
  local o = entry.actor
  if o then
    local ok, pos = pcall(function()
      if o.isValid and not o:isValid() then
        return nil
      end
      if o.enabled == false then
        return nil
      end
      return o.position
    end)
    if ok and pos then
      return pos.x, pos.y, pos.z
    end
    return nil
  end
  return entry.x, entry.y, entry.z
end

liveTargetPos = function(p, wp)
  local ids = {}
  local tgt = p.route and p.route.target
  if tgt and tgt.holder then
    -- an item carried by an actor or kept in a container: follow the holder, never another loose copy of the item
    ids[1] = tgt.holder
  else
    if tgt and tgt.id then
      ids[#ids + 1] = tgt.id
    end
    for _, id in ipairs(p.objective and p.objective.liveIds or {}) do
      ids[#ids + 1] = id
    end
  end
  local bx, by, bz, bd
  for _, id in ipairs(ids) do
    for _, e in ipairs(live.index[id] or {}) do
      local x, y, z = livePosOf(e)
      if
        x
        and (
          not e.corpse
          or (tgt and tgt.holder)
          or (p.objective and (p.objective.action == 'goto' or p.objective.corpseTarget))
        )
      then
        -- distance from the snapshot point the route was built on: picks the copy the route meant
        if tgt and tgt.ref and e.ref == tgt.ref then
          return x, y, z
        end
        local dx, dy = (e.x or x) - wp.x, (e.y or y) - wp.y
        local dz = (e.z or z or 0) - (wp.z or 0)
        local d = dx * dx + dy * dy + dz * dz
        if not bd or d < bd then
          bx, by, bz, bd = x, y, z, d
        end
      end
    end
    if bx then
      break
    end
  end
  return bx, by, bz
end

local globalsRead = { next = 0, names = nil, seq = 0 }
local stepText = { route = nil, lines = {} }
local function missingWaypointHint(view, p)
  local anyTargets = false
  for _, o in ipairs(cur.objectives) do
    if not o.waiting and not o.alternativeOnly and o.targets and #o.targets > 0 then
      anyTargets = true
      view.noRoute = not p
      view.hint = (o.hint ~= '' and o.hint) or o.targetName or ''
      break
    end
  end
  if not anyTargets then
    -- nothing to walk to (wait / note objectives): show the hint, not "No route found"
    for _, o in ipairs(cur.objectives) do
      if not o.waiting and not o.alternativeOnly and not o.gold and o.hint and o.hint ~= '' then
        view.hint = o.hint
        break
      end
    end
  end
  view.noRouteText = l10n('hud_no_route')
end

local function secondaryWaypoints()
  local sec = {}
  local space = currentSpace()
  for _, s in ipairs(nav and nav.secondary or {}) do
    if s.wp and s.wp.space == space then
      local w = { x = s.wp.x, y = s.wp.y, z = s.wp.z }
      -- Follow a moving final target, never replace a door or travel waypoint.
      if s.wp.final and live.space == space then
        local x, y, z = liveTargetPos(s, s.wp)
        if x then
          w.x, w.y, w.z = x, y, z
        end
      end
      sec[#sec + 1] = w
    end
  end
  return sec
end

local function hudView()
  local p = nav and nav.primary
  local wp = p and p.wp
  local pos = self.position
  local view = {
    hudVisible = I.UI.isHudVisible() and I.UI.getMode() == nil,
    showCompass = cfg.enableCompass,
    showMarker = cfg.enableMarker,
    showDots = pathState.alpha > 0,
    dotsAlpha = pathState.alpha,
    time = core.getRealTime(),
    showSecondary = cfg.showSecondary,
    widthPct = cfg.compassWidth,
    units = cfg.distanceUnits,
    player = { x = pos.x, y = pos.y, z = pos.z },
  }
  if nav and p and wp then
    local w = { x = wp.x, y = wp.y, z = wp.z, kind = wp.kind, label = wp.label, final = wp.final }
    -- the HUD line names the step ("Enter X", "Leave towards X", "Boat to X"), not just X: a bare name read as
    -- "you are here" or "the objective is there". Described once per route, not per frame.
    if not wp.final and wp.index then
      if stepText.route ~= p.route then
        stepText.route = p.route
        stepText.lines = nav:describe(p.route) or {}
      end
      w.place = stepText.lines[wp.index]
    end
    if wp.final and live.space == wp.space then
      local lx, ly, lz = liveTargetPos(p, wp)
      if lx then
        w.x, w.y, w.z = lx, ly, lz
      end
    end
    view.wp = w
    -- the nav keeps the objective it routed for; progress text (n/N) changes without a new route, so read the fresh entry
    local fresh = p.objective
    for _, o in ipairs(cur.objectives or {}) do
      if o.key == fresh.key then
        fresh = o
        break
      end
    end
    view.hint = fresh.hint
    if fresh.hint == '' or not fresh.hint then
      view.hint = fresh.targetName or ''
    end
  end
  if not wp and cur.group then
    missingWaypointHint(view, p)
  end
  if cur.group then
    -- rank-1 wait/note text comes first even when the marker follows a later objective
    for _, o in ipairs(cur.objectives) do
      if not o.derived then
        if
          (o.action == 'wait' or o.action == 'note')
          and (not o.targets or #o.targets == 0)
          and o.hint
          and o.hint ~= ''
        then
          view.hint = o.hint
          view.hintIcon = o.action
        end
        break
      end
    end
  end
  local g = cur.group
  view.title = g and g.name or nil
  view.secondary = secondaryWaypoints()
  view.dots = dots.list
  return view
end

local lastSpellPoll, lastTick = -100, nil

local function spellRecordExists(id)
  local ok, rec = pcall(function()
    return core.magic.spells.records[id]
  end)
  return ok and rec ~= nil
end

local function syncSpell(spells, id, want)
  if not spellRecordExists(id) then
    return
  end
  local has = spells[id] ~= nil
  if want and not has then
    spells:add(id)
    dbg('added spell ' .. id)
  elseif not want and has then
    pcall(function()
      spells:remove(id)
    end)
    dbg('removed spell ' .. id)
  end
end

--- Keep Wayfinder's spells in sync with settings (added when enabled, removed when disabled).
local function ensureSpell(now)
  if now - lastGive < 2 then
    return
  end
  lastGive = now
  local spells = types.Actor.spells(self)
  syncSpell(spells, SPELL_ID, cfg.giveSpell and true or false)
  syncSpell(spells, GUIDE_SPELL_ID, Triggers.wantGuideSpell(cfg.giveGuideSpell))
end

local function clearActiveSpell(id)
  local removed = false
  pcall(function()
    local as = types.Actor.activeSpells(self)
    for _, sp in pairs(as) do
      if sp and sp.id == id and sp.activeSpellId then
        as:remove(sp.activeSpellId)
        removed = true
      end
    end
  end)
  return removed
end

local function pollSpell(now)
  if now - lastSpellPoll < 0.25 then
    return
  end
  lastSpellPoll = now
  local ok, active = pcall(function()
    return types.Actor.activeSpells(self):isSpellActive(SPELL_ID)
  end)
  pathState.spell = ok and active or false
  local okG, guideActive = pcall(function()
    return types.Actor.activeSpells(self):isSpellActive(GUIDE_SPELL_ID)
  end)
  guideActive = okG and guideActive or false
  local removed = guideActive and clearActiveSpell(GUIDE_SPELL_ID) or false
  local act = triggerState:onGuideSpell(cfg.giveGuideSpell, guideActive, removed)
  if act then
    dbg('guide spell triggered: ' .. act .. ' (removed=' .. tostring(removed) .. ')')
    runTriggerAction(act)
  end
end

local encWarnedAt, encChecked, encKind, encCell = nil, false, nil, nil
--- Wrong `encoding=` shows up in the game's own strings: Russian month names decoded as Western text become runs of
-- UTF-8 "A-ÿ" characters. Also flags Russian data built for a game that runs English text.
local function checkEncoding(now)
  if encWarnedAt and now - encWarnedAt < 45 then
    return
  end
  if not encChecked then
    encChecked = true
    local ok, m = pcall(core.getGMST, 'sMonthMorningstar')
    m = ok and type(m) == 'string' and m or ''
    local kind
    if dataChoice and dataChoice.reason == 'mojibake' or Space.looksLikeMojibake(m) then
      kind = 'mojibake'
    elseif meta.encoding == 'win1251' and m ~= '' and not U8.hasCyrillic(m) then
      kind = 'locale'
    end
    if kind then
      encKind = kind
      log(
        'ENCODING-MISMATCH ('
          .. kind
          .. ') gmst='
          .. m
          .. ' meta.locale='
          .. tostring(meta.locale)
          .. ' meta.encoding='
          .. tostring(meta.encoding)
      )
    end
  end
  local kind = encKind
  if not kind then
    -- interiors: a cell that is not a known space while the data carries aliases (cp1251 names read as cp1252)
    local c = self.cell
    if c and c.name ~= encCell then
      encCell = c.name
      kind = Space.mismatch(c, data:world(), meta)
      if kind then
        encKind = kind
        log('ENCODING-MISMATCH (' .. kind .. ') cell=' .. tostring(c.name))
      end
    end
  end
  if kind then
    encWarnedAt = now
    ui.showMessage(
      l10n('enc_warning', { locale = meta.locale or 'ru', encoding = meta.encoding or 'win1251' })
    )
  end
end

--- Read the player's factions, ranks and expulsions into the state (every few seconds).
local function readFactions()
  -- the player's factions: rival Great Houses close each other's quests
  -- (the engine may hand back a userdata list: copy it by index, ipairs does not walk those in LuaJIT)
  local okF, facs = pcall(function()
    local raw, out = types.NPC.getFactions(self), {}
    for i = 1, #raw do
      -- only faction ids count: anything else means this API differs, and factions stay unknown (no effect)
      assert(type(raw[i]) == 'string', 'faction id expected')
      out[i] = raw[i]
    end
    return out
  end)
  -- ranks: getFactionRank counts from 1 (checked in game: GetPCRank 5 = Lua 6); stored from 0 like the dialogue
  -- filter. Anything unexpected leaves that rank unknown, which never locks a quest.
  local ranks = {}
  if okF then
    for _, f in ipairs(facs) do
      local okR, r = pcall(types.NPC.getFactionRank, self, f)
      if okR and type(r) == 'number' and r >= 1 then
        ranks[f:lower()] = r - 1
      end
    end
  end
  -- expulsions: getFactions still lists a faction the player was expelled from. Unknown -> not expelled.
  local expelled = {}
  if okF then
    for _, f in ipairs(facs) do
      local okE, e = pcall(types.NPC.isExpelled, self, f)
      if okE and e == true then
        expelled[#expelled + 1] = f
      end
    end
  end
  if okF and state:setFactions(facs, ranks, expelled) then
    dbg('factions changed: quest offers updated')
    pendingForce = true
    settingsRev = settingsRev + 1
  end
end

local ritual = { logic = require('scripts.wayfinder.logic.isobel') }
local function tick()
  local now = core.getRealTime()
  if ritual.actor and not core.isWorldPaused() and not I.UI.getMode() then
    local actor = ritual.actor
    ritual.actor = nil
    guarded('Isobel hand-in', function()
      if cfg.repairIsobel and actor:isValid() then
        core.sendGlobalEvent('WayfinderIsobel', { player = self, actor = actor })
      end
    end)
  end
  if not startReal then
    dbg('first tick; testHooks=' .. tostring(testHooks ~= nil))
  end
  startReal = startReal or now
  if not hudBuilt then
    hudBuilt = true
    guarded('hud create', Hud.create)
  end
  local deferred = triggerState.pendingOpen and triggerState:flushPendingOpen(core.isWorldPaused())
  if deferred then
    dbg('flushing deferred settings open: ' .. deferred)
    runTriggerAction(deferred)
  end
  if now - lastSync > 3 then
    resync(now, 'periodic')
  end
  if beacon and now >= (beacon.nextRead or 0) then
    beacon.nextRead = now + 1
    local n = state:stageOf('tr_m1_fw_outoforder')
    if n == 15 or n == 20 or n == 40 or n == 75 then
      core.sendGlobalEvent('WayfinderReadBeacon', self)
    end
  end
  if factionStats and now >= (factionStats.nextRead or 0) then
    factionStats.nextRead = now + 2
    local council = state.groups.telvanni_hortator
    if (council and not council.finished) or state:stageOf('b8_meetvivec') == 1 then
      core.sendGlobalEvent('WayfinderReadFactions', self)
    end
  end
  -- mwscript globals that gate some quest starts (data/start_fixes.lua): read every 5 s through globals.lua
  if now >= globalsRead.next then
    globalsRead.next = now + 5
    if globalsRead.names == nil then
      local ok, names = pcall(function()
        return state:globalNames()
      end)
      globalsRead.names = ok and names or {}
    end
    if #globalsRead.names > 0 then
      globalsRead.seq = globalsRead.seq + 1
      core.sendGlobalEvent(
        'WayfinderGetGlobals',
        { player = self, names = globalsRead.names, seq = globalsRead.seq }
      )
    end
    readFactions()
  end
  checkEncoding(now)
  ensureSpell(now)
  pollSpell(now)
  local dt = lastTick and math.min(now - lastTick, 0.25) or 0
  lastTick = now
  local alpha, want, edge = pathMode:update(dt, cfg.pathMode, pathState.spell)
  pathState.alpha, pathState.want = alpha, want
  if edge == 'cast' then
    dbg('path on (spell active)')
    if not (nav and nav.primary and nav.primary.wp) then
      ui.showMessage(l10n('notice_no_target'))
      dbg('cast with no quest target: message shown')
    end
  elseif edge == 'expired' then
    dbg('path fading out (spell ended)')
  end
  trackArea(now)
  refreshNav(now, pendingForce)
  pendingForce = false
  if nav then
    nav:step()
    updateDots(now)
  end
end

local debugStep = 0
local function debugDriver(now)
  if not testHooks then
    return
  end
  local t = now - (startReal or now)
  local steps = testHooks.steps or {}
  while steps[debugStep + 1] and t >= steps[debugStep + 1].at do
    debugStep = debugStep + 1
    local s = steps[debugStep]
    log('debug step ' .. debugStep .. ': ' .. s.name)
    guarded('debug step ' .. s.name, s.run, {
      log = log,
      state = state,
      nav = nav,
      QuestLog = QuestLog,
      JournalBar = JournalBar,
      Hud = Hud,
      cfg = cfg,
      cur = cur,
      dots = dots,
      self = self,
      types = types,
      input = input,
      ui = ui,
      I = I,
      cycle = cycle,
      currentSpace = currentSpace,
      live = live,
      statusName = statusName,
      hudView = hudView,
      discover = discover,
      trackState = areaTrack,
      currentAreaKey = currentAreaKey,
      storage = storage,
      pathState = pathState,
      world = data:world(),
      core = core,
      nearby = nearby,
      actionSection = actionSection,
      triggerState = triggerState,
    })
  end
end

return {
  engineHandlers = {
    onInit = function()
      guarded('onInit', function()
        areaTrack.ready = false
        resync(core.getRealTime(), 'init')
      end)
    end,
    onLoad = function(saved)
      guarded('onLoad', function()
        ritual.actor = nil
        berries.reset()
        areaTrack.ready = false
        if factionStats then
          factionStats = {}
        end
        if beacon then
          beacon = {}
        end
        -- These observations belong to one world snapshot only.
        salyn = { seq = salyn.seq + 1, after = 0 }
        foundActors, searchAsked, refreshFound = {}, {}, {}
        searchEpoch = searchEpoch + 1
        live = { index = {}, at = -100, space = nil, sig = '' }
        resolver.goneFrom, resolver.wantSearch = {}, nil
        checks = RouteChecks.new(doorPresent, walkable, providerPresent, doorDest)
        pendingForce = true
        globalsRead.next, globalsRead.seq = 0, globalsRead.seq + 1
        seeded, deadChanged = false, false
        relevantDead, corpseOk = {}, {}
        cur = { objectives = {}, items = {}, resolveAt = -100 }
        lastResolve = { rev = -1 }
        dots = { list = {}, at = -100 }
        if nav then
          nav.primary, nav.secondary, nav.pending, nav.sig, nav.lastFrom = nil, {}, {}, nil, nil
          nav.rev = nav.rev + 1
        end
        state:load(saved and saved.state)
        local selection = state.selected
        local offer = selection and (state:startsMap() or {})[selection]
        resync(core.getRealTime(), 'load')
        -- Restore a previously selected offer only after checking this save.
        globalsRead.restoreOffer = offer
            and offer.requireGlobals
            and not state.groups[selection]
            and { id = selection, fallback = state.selected }
          or nil
      end)
    end,
    onSave = function()
      return { version = 1, state = state:save() }
    end,
    onQuestUpdate = function(questId, stage)
      guarded('onQuestUpdate', function()
        dbg(string.format('onQuestUpdate %s -> %s', tostring(questId), tostring(stage)))
        resync(core.getRealTime(), 'questUpdate')
        -- SetJournalIndex can notify before OpenMW exposes the new stage.
        -- Re-read on the next update instead of showing old directions for 3s.
        if state:stageOf(questId:lower()) ~= stage then
          lastSync = -100
        end
      end)
    end,
    onUpdate = function(_dt)
      guarded('onUpdate', tick)
    end,
    onFrame = function(dt)
      local now = core.getRealTime()
      hudAccum = hudAccum + (core.getRealFrameDuration and core.getRealFrameDuration() or dt or 0)
      if hudAccum >= 1 / 30 and Hud.exists() then
        hudAccum = 0
        guarded('hud update', function()
          Hud.update(hudView())
        end)
      end
      guarded(
        'questlog frame',
        QuestLog.onFrame,
        core.getRealFrameDuration and core.getRealFrameDuration() or dt or 0
      )
      guarded('debug driver', debugDriver, now)
    end,
    onKeyPress = function(key)
      guarded('onKeyPress', QuestLog.onKey, key)
    end,
    onControllerButtonPress = function(id)
      guarded('onControllerButtonPress', QuestLog.onPad, id)
    end,
    onMouseWheel = function(vertical)
      guarded('onMouseWheel', QuestLog.onWheel, vertical)
    end,
  },
  eventHandlers = {
    DialogueResponse = function(e)
      if not cfg.repairIsobel or not e or e.type ~= 'greeting' then
        return
      end
      guarded('Isobel greeting', function()
        local actor = ritual.logic.greeting(e)
        if actor then
          ritual.actor = actor
        end
      end)
    end,
    WayfinderBerries = function(d)
      guarded('Mature belladonna', function()
        if berries.accept(d, core.getRealTime()) then
          pendingForce, settingsRev = true, settingsRev + 1
        end
      end)
    end,
    WayfinderIsobelResult = function(status)
      guarded('Isobel result', function()
        if status == 'restored' or status == 'given' then
          lastSync, pendingForce = -100, true
          log('BM_WolfGiver_a 10 (' .. status .. ')')
        elseif status ~= 'missing' and status ~= 'failed' then
          return
        end
        ui.showMessage(l10n('wf_isobel_' .. status))
      end)
    end,
    WayfinderBeacon = function(d)
      if beacon and beacon.atBeacon ~= d.atBeacon then
        beacon.atBeacon = d.atBeacon
        pendingForce = true
        settingsRev = settingsRev + 1
      end
    end,
    WayfinderGlobals = function(d)
      guarded('WayfinderGlobals', function()
        if type(d) ~= 'table' or d.seq ~= globalsRead.seq or type(d.values) ~= 'table' then
          return
        end
        local restore = globalsRead.restoreOffer
        globalsRead.restoreOffer = nil
        local changed = state:setGlobals(d.values, true)
        if restore and state.selected == restore.fallback and not state.groups[restore.id] then
          changed = state:select(restore.id) or changed
        end
        if changed then
          dbg('globals changed: quest offers updated')
          pendingForce = true
          settingsRev = settingsRev + 1
        end
      end)
    end,
    WayfinderFactions = function(d)
      if factionStats and (factionStats.tribes ~= d.tribes or factionStats.votes ~= d.votes) then
        factionStats.tribes, factionStats.votes = d.tribes, d.votes
        pendingForce = true
        settingsRev = settingsRev + 1
      end
    end,
    WayfinderSalyn = function(d)
      if type(d) ~= 'table' or d.seq ~= salyn.seq or state:stageOf('tg_ss_enamor') ~= 10 then
        return
      end
      local old = salyn.contents or {}
      local new = type(d.contents) == 'table' and d.contents or {}
      salyn.contents = new
      if old.glass_dagger_enamor ~= new.glass_dagger_enamor or old.bk_enamor ~= new.bk_enamor then
        pendingForce = true
        settingsRev = settingsRev + 1
      end
    end,
    WayfinderActorFound = function(d)
      guarded('WayfinderActorFound', function()
        if type(d) ~= 'table' or type(d.id) ~= 'string' or (d.epoch or 0) ~= searchEpoch then
          return
        end
        local id = d.id:lower()
        if d.found then
          if d.dead or (d.dead == false and not d.disabled) then
            observeNPC(id, d.dead)
          end
          foundActors[id] = {
            space = Space.of({ isExterior = d.isExterior, name = d.name }, data:world()),
            x = d.x,
            y = d.y,
            z = d.z,
            disabled = d.disabled,
            dead = d.dead,
            at = core.getRealTime(),
          }
        else
          foundActors[id] = { none = true, at = core.getRealTime() }
        end
        dbg(
          string.format(
            'global search: %s -> %s',
            id,
            d.found and tostring(foundActors[id].space) or 'not found'
          )
        )
        pendingForce = true
        settingsRev = settingsRev + 1
      end)
    end,
    WayfinderDied = function(d)
      guarded('WayfinderDied', function()
        if d and d.id and state:noteDeath(d.id, d.ref) then
          if live.covered and live.covered[d.id:lower()] then
            observeNPC(d.id:lower(), true)
            pendingForce = true
          end
          dbg('death: ' .. tostring(d.id) .. ' kills=' .. state:killCount(d.id))
          if relevantDead[d.id:lower()] then
            pendingForce = true
            settingsRev = settingsRev + 1
          end
        end
      end)
    end,
    UiModeChanged = function(d)
      guarded('UiModeChanged', function()
        local wasOpen = QuestLog.isOpen()
        QuestLog.onUiModeChanged(d)
        local jact = Triggers.onJournalUiMode(cfg.journalMode, d and d.newMode, wasOpen)
        runTriggerAction(jact)
      end)
    end,
  },
}
