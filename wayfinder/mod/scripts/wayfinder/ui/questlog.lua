-- Quest window: native-style frame, title bar (drag), corner grip (resize), toolbar (search + filters), a categorised
-- scrolling quest list and ONE scrolling document (objectives, route, journal), footer buttons.
-- It opens in the 'Interface' UI mode and lives in the 'Windows' layer. Nothing here rebuilds the whole window after
-- creation: interactions mutate the affected layout tables and update only that element or scroll view.
local ui = require('openmw.ui')
local util = require('openmw.util')
local async = require('openmw.async')
local core = require('openmw.core')
local input = require('openmw.input')
local I = require('openmw.interfaces')
local Text = require('scripts.wayfinder.logic.text')
local Measure = require('scripts.wayfinder.logic.measure')
local U = require('scripts.wayfinder.logic.utf8x')
local Cats = require('scripts.wayfinder.logic.categories')
local Places = require('scripts.wayfinder.logic.places')
local Declutter = require('scripts.wayfinder.logic.declutter')
local WL = require('scripts.wayfinder.logic.winlayout')
local SV = require('scripts.wayfinder.ui.scrollview')

local v2 = util.vector2
local TEX = 'textures/wayfinder/'

local QL = {}
--- Player callbacks installed by QL.init before the first window opens.
---@class WayfinderJournal
---@field state table
---@field discover table
---@field l10n fun(key: string, args?: table): string
---@field log fun(message: string)
---@field currentArea fun(): string?
---@field loadPrefs fun(): table?
---@field savePrefs fun(prefs: table)
---@field loadGeometry fun(): table?
---@field saveGeometry fun(geometry: table)
---@field objectivesFor fun(group: table): table[]
---@field routeRevision fun(): string
---@field routeFor fun(group: table, objectives: table[]): table
---@field toggleTracked fun(id: string)
---@field setHidden fun(id: string, hidden: boolean)
---@field markDone fun(key: string, done: boolean)
---@field isMarked fun(key: string): boolean
---@field debug fun(): boolean
---@field journalFor fun(group: table): table[]
---@field setActive fun(id: string)
---@field changed fun()

---@type WayfinderJournal
local D
local S = {
  ---@type WayfinderElement?
  el = nil,
  opening = false,
}
local updateTitle -- forward declaration (defined with the window lifecycle)

---@param deps WayfinderJournal
function QL.init(deps)
  D = deps
end

-- ------------------------------------------------------------------ helpers
local function cb(fn)
  return async:callback(function(...)
    local ok, err = pcall(fn, ...)
    if not ok and D then
      D.log('questlog callback error: ' .. tostring(err))
    end
  end)
end

local textures = {}
local function tex(path)
  local t = textures[path]
  if not t then
    t = ui.texture({ path = path })
    textures[path] = t
  end
  return t
end

local function gmst(name, fb)
  local ok, r = pcall(function()
    return util.color.commaString(core.getGMST(name))
  end)
  return ok and r or fb
end

local function rgb(r, g, b)
  return util.color.rgb(r / 255, g / 255, b / 255)
end

local C -- palette, built on open (GMST fallbacks of the vanilla UI)
local function palette()
  return {
    normal = gmst('FontColor_color_normal', rgb(202, 165, 96)),
    over = gmst('FontColor_color_normal_over', rgb(223, 201, 159)),
    pressed = gmst('FontColor_color_normal_pressed', rgb(243, 237, 221)),
    header = gmst('FontColor_color_header', rgb(223, 201, 159)),
    activeOver = gmst('FontColor_color_active_over', rgb(159, 169, 223)),
    disabled = gmst('FontColor_color_disabled', rgb(179, 168, 135)),
    black = util.color.rgb(0, 0, 0),
    gold = rgb(246, 205, 131),
    bronze = rgb(157, 103, 42),
    patina = rgb(148, 202, 184),
    warn = rgb(223, 130, 96),
  }
end

local TPL = I.MWUI.templates
local FS = (TPL.textNormal.props and TPL.textNormal.props.textSize) or 16
local LH = math.ceil(FS * Measure.LINE_H)
local ROW_H = LH + 8

local function now()
  return core.getRealTime() * 1000
end

-- timing statistics (debug)
local stats = {}
local function stat(label, ms)
  local s = stats[label]
  if not s then
    s = { n = 0, sum = 0, max = 0 }
    stats[label] = s
  end
  s.n = s.n + 1
  s.sum = s.sum + ms
  if ms > s.max then
    s.max = ms
  end
end
local function flushStats()
  if not (D and D.debug and D.debug()) then
    stats = {}
    return
  end
  local keys = {}
  for k in pairs(stats) do
    keys[#keys + 1] = k
  end
  table.sort(keys)
  for _, k in ipairs(keys) do
    local s = stats[k]
    D.log(string.format('questlog timing %-18s n=%d avg=%.2f ms max=%.2f ms', k, s.n, s.sum / s.n, s.max))
  end
  stats = {}
end

-- ------------------------------------------------------------------ small widgets
local function label(text, o)
  o = o or {}
  return {
    type = ui.TYPE.Text,
    template = o.header and TPL.textHeader or TPL.textNormal,
    props = {
      text = text,
      textColor = o.color or C.normal,
      autoSize = false,
      position = o.pos or v2(0, 0),
      size = o.size or v2(200, LH),
      textSize = o.textSize,
      textAlignH = o.alignH,
      textAlignV = o.alignV,
      wordWrap = o.wrap,
      multiline = o.wrap,
    },
  }
end

local function solid(color, alpha, pos, size)
  return {
    type = ui.TYPE.Image,
    props = {
      resource = tex('white'),
      color = color,
      alpha = alpha,
      position = pos or v2(0, 0),
      size = size,
      relativeSize = (not size) and v2(1, 1) or nil,
    },
  }
end

local function ornament(name, color, alpha, pos, size)
  local item = solid(color, alpha, pos, size)
  item.props.resource = tex(TEX .. name .. '.tga')
  return item
end

local function leather(alpha)
  return ornament('hide', rgb(255, 255, 255), alpha)
end

local BORDER = 2 -- native thin border width
--- Native bordered box (Container sized by an explicit inner widget). Returns { layout=, inner=, set=function(x,y,w,h) }.
local function mkFrame(solid_, children)
  local inner = { props = { size = v2(10, 10) }, content = ui.content(children or {}) }
  local f = {
    template = solid_ and TPL.boxSolid or TPL.box,
    props = { position = v2(0, 0) },
    content = ui.content({ inner }),
  }
  local o = { layout = f, inner = inner }
  function o.set(x, y, w, h)
    f.props.position = v2(x, y)
    inner.props.size = v2(math.max(0, w - 2 * BORDER), math.max(0, h - 2 * BORDER))
  end
  return o
end

--- Native-looking push button. Returns a table with .layout and setters.
local function button(text, w, onClick, height)
  local b = { enabled = true, over = false, down = false, text = text }
  local bh = height or (LH + 10)
  b.bg = solid(C.black, 0, v2(0, 0), v2(w - 2 * BORDER, bh - 2 * BORDER))
  b.lbl = label(text, {
    size = v2(w - 2 * BORDER, bh - 2 * BORDER),
    pos = v2(0, 0),
    alignH = ui.ALIGNMENT.Center,
    alignV = ui.ALIGNMENT.Center,
  })
  b.frame = mkFrame(true, { b.bg, b.lbl })
  b.frame.set(0, 0, w, bh)
  b.layout = {
    props = { size = v2(w, bh) },
    content = ui.content({ b.frame.layout }),
    events = {
      focusGain = cb(function()
        b.over = true
        b:style()
        b:redraw()
      end),
      focusLoss = cb(function()
        b.over = false
        b.down = false
        b:style()
        b:redraw()
      end),
      mousePress = cb(function(e)
        if e.button == 1 then
          b.down = true
          b:style()
          b:redraw()
        end
      end),
      mouseRelease = cb(function(e)
        local was = b.down
        b.down = false
        b:style()
        b:redraw()
        if was and e.button == 1 and b.enabled then
          onClick()
        end
      end),
    },
  }
  function b:style()
    local col = C.normal
    if not self.enabled then
      col = C.disabled
    elseif self.down then
      col = C.pressed
    elseif self.over then
      col = C.over
    end
    self.lbl.props.textColor = col
    self.lbl.props.text = self.text
    self.bg.props.color = C.bronze
    self.bg.props.alpha = (self.down and self.enabled) and 0.75
      or ((self.over and self.enabled) and 0.45 or (self.enabled and (self.primary and 0.48 or 0.16) or 0))
  end
  function b:set(text2, enabled)
    self.text, self.enabled = text2, enabled
    self:style()
  end
  function b:redraw()
    if S.el then
      S.el:update()
    end
  end
  b:style()
  return b
end

-- ------------------------------------------------------------------ model
local function discoverOn()
  return D.discover and D.discover:enabled()
end

local function groupState(g)
  if g.unstarted then
    if D.state.selected == g.id then
      return 'active'
    end
    return g.status == 'locked' and 'locked' or 'unstarted'
  end
  if D.state.hiddenByUser and D.state.hiddenByUser[g.id] then
    return 'hidden'
  end
  if g.finished then
    return 'finished'
  end
  if D.state.selected == g.id then
    return 'active'
  end
  if D.state:isTracked(g.id) then
    return 'tracked'
  end
  return 'started'
end

local function hereArea()
  if S.flt.here and discoverOn() and D.currentArea then
    return D.currentArea()
  end
  return nil
end

--- Bucket key (region) and area key a group is listed under in the place view.
local function placeKeys(g)
  local disc = D.discover
  local ak = disc:placeOf(g, hereArea())
  if ak and not disc.places:area(ak) then
    ak = nil
  end
  return disc.places:bucketOf(ak), ak
end

--- Include the locked count even if the group is folded.
local function headerText(name, c)
  local parts = {}
  if c.active > 0 then
    parts[#parts + 1] = D.l10n('hdr_active', { n = c.active })
  end
  if c.avail > 0 then
    parts[#parts + 1] = D.l10n('hdr_available', { n = c.avail })
  end
  if (c.locked or 0) > 0 then
    parts[#parts + 1] = D.l10n('hdr_locked_count', { n = c.locked })
  end
  if #parts == 0 and c.done > 0 then
    parts[1] = D.l10n('hdr_done', { n = c.done })
  end
  if #parts == 0 then
    return name
  end
  return name .. ' (' .. table.concat(parts, ', ') .. ')'
end

local function buildEntries()
  local st = D.state
  local on = discoverOn()
  local pool, seen = {}, {}
  local function add(list)
    for _, g in ipairs(list) do
      if not seen[g.id] then
        seen[g.id] = true
        pool[#pool + 1] = g
      end
    end
  end
  if S.flt.active then
    add(st:activeGroups())
  end
  if S.flt.finished then
    add(st:finishedGroups())
  end
  if S.flt.hidden then
    add(st:hiddenGroups())
  end
  if on and S.flt.unstarted then
    add(st:unstartedGroups())
  end
  local q = U.lower(S.search)
  local here = hereArea()
  local list = {}
  for _, g in ipairs(pool) do
    if
      (q == '' or U.contains(g.name or '', q))
      and (not S.flt.tracked or st:isTracked(g.id) or st.selected == g.id)
      and (not (on and S.flt.here) or (here and D.discover:isHere(g, here)))
    then
      list[#list + 1] = g
    end
  end
  local out, order = {}, {}
  --- quests of one bucket: the others first, then locked unstarted ones under an expandable "Locked (N)" sub-header
  local quest
  local function emit(items, lockKey, lvl, extra)
    local normal, locked = {}, {}
    for _, g in ipairs(items) do
      if g.unstarted and g.status == 'locked' then
        locked[#locked + 1] = g
      else
        normal[#normal + 1] = g
      end
    end
    for _, g in ipairs(normal) do
      quest(g, extra)
    end
    if #locked > 0 then
      local open = not S.lockedClosed[lockKey] or q ~= ''
      out[#out + 1] = {
        kind = 'cat',
        hk = 'locked',
        key = lockKey,
        lvl = lvl,
        collapsed = not open,
        text = D.l10n('hdr_locked', { n = #locked }),
      }
      if open then
        for _, g in ipairs(locked) do
          quest(g, { catKey = extra.catKey, hdr = { 'locked', lockKey }, indent = extra.indent + 16 })
        end
      end
    end
  end
  function quest(g, extra)
    local e = {
      kind = 'quest',
      gid = g.id,
      g = g,
      catKey = extra.catKey,
      hdr = extra.hdr,
      indent = extra.indent or 0,
    }
    out[#out + 1] = e
    order[#order + 1] = #out
  end
  if on and S.group == 'place' then
    local P = D.discover.places
    for _, r in ipairs(D.discover:byPlace(list, here)) do
      local rname = r.name
      if r.key == Places.OTHER then
        rname = D.l10n('region_other')
      elseif r.key == Places.UNKNOWN then
        rname = D.l10n('region_unknown')
      end
      rname = rname or r.key
      local open = S.regOpen[r.key] or q ~= '' or S.flt.here
      out[#out + 1] = {
        kind = 'cat',
        hk = 'region',
        key = r.key,
        lvl = 0,
        collapsed = not open,
        text = headerText(rname, r.counts),
      }
      if open then
        for _, a in ipairs(r.areas) do
          local aname = a.name or D.l10n('region_unknown')
          local ar = P:area(a.key)
          if ar and ar.wild then
            aname = D.l10n('place_wild', { name = aname })
          end
          local closed = S.areaClosed[a.key] and q == ''
          out[#out + 1] = {
            kind = 'cat',
            hk = 'area',
            key = a.key,
            lvl = 1,
            collapsed = closed and true or false,
            text = headerText(aname, a.counts),
          }
          if not closed then
            emit(a.items, 'p:' .. a.key, 2, { hdr = { 'area', a.key }, indent = 32 })
          end
        end
      end
    end
  else
    local buckets = {}
    for _, g in ipairs(list) do
      local k = Cats.forGroup(g)
      buckets[k] = buckets[k] or {}
      table.insert(buckets[k], g)
    end
    for _, k in ipairs(Cats.ORDER) do
      local l = buckets[k]
      if l then
        local collapsed = S.collapsed[k] and q == ''
        out[#out + 1] = {
          kind = 'cat',
          hk = 'cat',
          key = k,
          lvl = 0,
          collapsed = collapsed,
          text = headerText(
            D.l10n('cat_' .. k),
            D.discover and D.discover.counts(l) or { active = #l, avail = 0, locked = 0, done = 0 }
          ),
        }
        if not collapsed then
          emit(l, 'c:' .. k, 1, { catKey = k, hdr = { 'cat', k }, indent = 0 })
        end
      end
    end
  end
  S.entries, S.questIdx = out, order
  S.listRev = st.rev
  S.entryOf = {}
  for i, e in ipairs(out) do
    if e.gid then
      S.entryOf[e.gid] = i
    end
  end
end

-- ------------------------------------------------------------------ list pane
local function rowStyle(i)
  local r = S.refs and S.refs[i]
  local e = S.entries[i]
  if not (r and e) then
    return
  end
  local selected = e.gid and e.gid == S.sel
  local hover = S.hover == i
  local col = C.normal
  local bgCol, alpha = C.bronze, 0
  if e.kind == 'cat' then
    col = hover and C.pressed or C.gold
    alpha = hover and 0.54 or 0.26
  else
    local fin = e.g.finished
      or e.g.unobtainable
      or e.g.status == 'locked'
      or (D.state.hiddenByUser and D.state.hiddenByUser[e.gid])
    if fin then
      col = C.disabled
    end
    if hover then
      col = C.over
      alpha = 0.18
    end
    if selected then
      col = C.pressed
      bgCol = C.bronze
      alpha = (S.focus == 'list') and 0.75 or 0.42
      if hover then
        alpha = 0.9
      end
    end
  end
  r.accent.props.visible = selected and true or false
  r.bg.props.color, r.bg.props.alpha = bgCol, alpha
  r.label.props.textColor = col
end

local function glyphFor(e)
  local gs = groupState(e.g)
  if gs == 'active' then
    return TEX .. 'marker.tga', C.gold
  end
  if gs == 'unstarted' then
    return TEX .. 'act_talk.tga', C.patina
  end
  if gs == 'locked' then
    return TEX .. 'act_talk.tga', C.disabled
  end
  if gs == 'tracked' then
    return TEX .. 'dot.tga', C.activeOver
  end
  if gs == 'finished' or gs == 'hidden' then
    return TEX .. 'tick.tga', C.disabled
  end
  return nil
end

local function focusPane(pane)
  S.focus = pane
  S.list.focused, S.doc.focused = pane == 'list', pane == 'doc'
  S.docFocus.props.visible = S.doc.focused
  if S.entryOf[S.sel] then
    rowStyle(S.entryOf[S.sel])
  end
  S.el:update()
end

local function buildRow(i, width)
  local e = S.entries[i]
  local ref = {}
  S.refs = S.refs or {}
  S.refs[i] = ref
  ref.bg = ornament('wash', C.bronze, 0, v2(0, 0), v2(width, ROW_H))
  ref.accent = solid(C.gold, 1, v2(0, 1), v2(3, ROW_H - 2))
  local content = { ref.bg, ref.accent }
  local text
  if e.kind == 'cat' then
    local ind = (e.lvl or 0) * 16
    content[#content + 1] = {
      type = ui.TYPE.Image,
      props = {
        resource = tex(
          e.collapsed and 'textures/omw_menu_scroll_right.dds' or 'textures/omw_menu_scroll_down.dds'
        ),
        size = v2(14, 14),
        position = v2(2 + ind, math.floor((ROW_H - 14) / 2)),
        color = C.header,
      },
    }
    text = e.text
    local cutH
    text, cutH = Measure.truncate(text, width - 26 - ind, FS)
    ref.full, ref.cut = e.text, cutH and true or false
    ref.label = label(text, { pos = v2(20 + ind, 4), size = v2(width - 22 - ind, LH), color = C.header })
  else
    local path, col = glyphFor(e)
    local ind = (e.indent or 0) + 4
    if path then
      content[#content + 1] = {
        type = ui.TYPE.Image,
        props = {
          resource = tex(path),
          size = v2(14, 14),
          position = v2(6 + ind, math.floor((ROW_H - 14) / 2)),
          color = col,
        },
      }
    end
    local name = Text.safe(e.g.name or e.gid)
    name = Cats.stripPrefix(name, e.catKey, D.l10n('cat_' .. tostring(e.catKey)))
    local tag = e.g.unobtainable and (' ' .. D.l10n('log_unobtainable')) or ''
    if e.g.status == 'locked' then
      tag = ' ' .. D.l10n('log_tag_locked')
    end
    local full = name .. tag
    local t, cut
    if tag ~= '' then
      -- keep the tag readable: truncate the name part only
      local tagW = Measure.width(tag, FS)
      local nt, ncut = Measure.truncate(name, width - 30 - ind - tagW, FS)
      t, cut = nt .. tag, ncut
    else
      t, cut = Measure.truncate(name, width - 30 - ind, FS)
    end
    name = full
    ref.full, ref.cut = name, cut
    ref.label = label(t, { pos = v2(24 + ind, 4), size = v2(width - 26 - ind, LH) })
  end
  content[#content + 1] = ref.label
  local layout = {
    content = ui.content(content),
    events = {
      focusGain = cb(function()
        S.hover = i
        rowStyle(i)
        S.list:update()
        S.tipRow, S.tipAt = (ref.cut and i) or nil, core.getRealTime()
      end),
      focusLoss = cb(function()
        if S.hover == i then
          S.hover = nil
        end
        rowStyle(i)
        S.list:update()
        if S.tipRow == i then
          S.tipRow = nil
        end
        QL._hideTip()
      end),
      mouseMove = cb(function(ev)
        S.mouse = ev.position
      end),
      mousePress = cb(function(ev)
        if ev.button ~= 1 then
          return
        end
        if S.focus ~= 'list' then
          focusPane('list')
        end
        if e.kind == 'cat' then
          QL.toggleHeader(e.hk, e.key)
        else
          QL.select(e.gid)
        end
      end),
      mouseDoubleClick = cb(function(ev)
        if ev.button == 1 and e.kind == 'quest' then
          QL.select(e.gid)
          QL.actSetActive()
        end
      end),
    },
  }
  rowStyle(i)
  return layout
end

local function setListItems(keepOffset)
  local t0 = now()
  buildEntries()
  S.refs = {}
  local heights = {}
  for i = 1, #S.entries do
    heights[i] = ROW_H
  end
  S.hover = nil
  S.list:setItems(heights, buildRow, keepOffset)
  stat('list.setItems', now() - t0)
  -- empty state
  S.empty.props.visible = #S.entries == 0
  S.el:update()
end

-- ------------------------------------------------------------------ document pane
local function monthName(m)
  local keys = {
    'sMonthMorningstar',
    'sMonthSunsdawn',
    'sMonthFirstseed',
    'sMonthRainshand',
    'sMonthSecondseed',
    'sMonthMidyear',
    'sMonthSunsheight',
    'sMonthLastseed',
    'sMonthHeartfire',
    'sMonthFrostfall',
    'sMonthSunsdusk',
    'sMonthEveningstar',
  }
  local k = keys[(m or 0) + 1]
  if not k then
    return nil
  end
  local ok, n = pcall(core.getGMST, k)
  return ok and n or nil
end

local function dateLine(e)
  if not e.dayOfMonth then
    return ''
  end
  local mn = monthName(e.month)
  return tostring(e.dayOfMonth)
    .. (mn and (' ' .. mn) or '')
    .. (e.day and ('  (' .. D.l10n('log_day', { day = e.day }) .. ')') or '')
end

local setDocument
local DOC_M = 16
local function textWidthOf(t)
  return Measure.width(t, FS)
end
local ACTION_GLYPH = {
  ['goto'] = 'act_goto',
  escort = 'act_goto',
  talk = 'act_talk',
  kill = 'act_kill',
  get = 'act_get',
  bring = 'act_get',
  equip = 'act_get',
  activate = 'act_activate',
  wait = 'act_wait',
  note = 'act_note',
}
local function docWidth()
  return S.doc.w - SV.BAR_W - 2 * DOC_M
end

local function para(text, w, color, extra)
  return label(text, { wrap = true, size = v2(w, Measure.height(text, w, FS)), color = color, pos = extra })
end

local function requirementText(l)
  local tr = D.l10n
  if l.kind == 'report' then
    return tr('wf_lock_report', { name = l.name })
  elseif l.kind == 'journal' and l.op == '==' then
    return tr('wf_lock_exact', { name = l.name, have = l.current, need = l.need })
  elseif l.kind == 'global' then
    if l.name == 'pcwerewolf' then
      return tr(l.current == nil and 'wf_lock_wolf_pending' or 'wf_lock_wolf')
    elseif l.current == nil then
      return tr('wf_lock_pending', { name = l.name })
    elseif l.name == 'vampclan' then
      return tr('wf_lock_clan', { clan = l.need == 1 and 'Aundae' or 'Berne' })
    elseif l.name == 'freedslavescounter' then
      return tr('wf_lock_freed', { have = l.current, need = l.need + 1 })
    elseif l.name == 'skaalattack' then
      return tr('wf_lock_skaal')
    elseif l.name == 'colonystate' then
      return tr('wf_lock_colony', { have = l.current, need = l.need })
    end
  elseif l.kind == 'choice' and l.source == 'co_choice' then
    return tr('wf_lock_side', { name = l.current == 40 and 'Falco Galenus' or 'Carnius Magius' })
  elseif l.kind == 'choice' or l.kind == 'rival' or l.kind == 'faction' or l.kind == 'rank' then
    return tr('wf_lock_' .. l.kind, { name = l.name, have = l.current, need = l.need })
  elseif l.kind == 'journal' and l.op == '>=' then
    return tr('wf_lock_stage', { name = l.name, have = l.current, need = l.need })
  end
  return tr('log_locked_after', { list = l.name })
end

local function startDetails(g, info, disc, section, textBlock)
  -- status, then where the quest starts
  if g.status == 'locked' then
    section(D.l10n('wf_lock_title'))
    for _, l in ipairs(g.locked or {}) do
      textBlock(requirementText(l), C.warn)
    end
  else
    local hasNotes = info and info.notes and #info.notes > 0
    textBlock(
      D.l10n(hasNotes and 'log_available_if' or (g.mainland and 'log_mainland_start' or 'log_available_now')),
      C.header
    )
  end
  section(D.l10n('log_sec_where'))
  local P = disc and disc.places
  local any = false
  if info and P then
    local an = P:areaName(info.area)
    if an then
      local rn = P:regionName(P:regionOf(info.area))
      local line = rn and rn ~= an and (an .. ' - ' .. rn) or an
      textBlock(D.l10n('log_where_area', { area = line }))
      any = true
    end
    local W = disc.data:world()
    local sp = info.space
    if sp and sp ~= '@ext' then
      local sn = W and W.spaces and W.spaces[sp] and W.spaces[sp].name
      textBlock(D.l10n('log_where_cell', { cell = sn or sp }))
      any = true
    end
    if info.giver then
      local gname = disc.data:name(info.giver) or Text.humanize(info.giver)
      textBlock(D.l10n('log_where_giver', { name = gname }))
      any = true
    end
  end
  if not any then
    textBlock(D.l10n('log_where_unknown'), C.disabled)
  end
end

local function startNotes(g, info, section, textBlock)
  local notes = {}
  for _, n in ipairs(info and info.notes or {}) do
    notes[#notes + 1] = D.l10n('log_note_stats', { text = Text.stripMarkup(n) })
  end
  local cat = Cats.forGroup(g)
  if cat == 'houses' then
    notes[#notes + 1] = D.l10n('log_note_houses')
  elseif cat == 'vampire' then
    notes[#notes + 1] = D.l10n('log_note_vampire')
  end
  if #notes > 0 then
    section(D.l10n('log_sec_notes'))
    for _, n in ipairs(notes) do
      textBlock(n, C.normal)
    end
  end
end

local function routeBlocks(g, objectives, section, add, w)
  -- route
  local hasTargets = false
  for _, o in ipairs(objectives) do
    if not o.waiting and not o.alternativeOnly and o.targets and #o.targets > 0 then
      hasTargets = true
      break
    end
  end
  if hasTargets then
    local r = S.docRoute or { lines = {} }
    local count = #r.lines
    local closed = count > 1 and S.routeClosed[g.id]
    local function toggleRoute()
      S.routeClosed[g.id] = not closed or nil
      setDocument(true)
    end
    section(
      D.l10n('log_route') .. (count > 1 and (' (' .. count .. ')') or ''),
      count > 1 and toggleRoute or nil,
      closed
    )
    if r.none then
      add(LH + 6, function()
        return {
          content = ui.content({
            label(D.l10n('log_route_none'), { pos = v2(DOC_M, 2), size = v2(w, LH), color = C.warn }),
          }),
        }
      end)
    else
      if r.relaxed then
        local t = D.l10n('log_route_relaxed')
        local h = Measure.height(t, w, FS) + 4
        add(h, function()
          return { content = ui.content({ para(t, w, C.warn, v2(DOC_M, 2)) }) }
        end)
      end
      for n, line in ipairs(r.lines) do
        if closed and n > 1 then
          break
        end
        local t = Text.safe(line)
        local h = Measure.height(t, w - 42, FS) + 6
        add(h, function()
          local y = math.floor(LH / 2) + 2
          local x = DOC_M + 6
          local items = {}
          if n > 1 then
            items[#items + 1] = solid(C.normal, 0.55, v2(x, 0), v2(1, y))
          end
          if n < count and not closed then
            items[#items + 1] = solid(C.normal, 0.55, v2(x, y), v2(1, h - y))
          end
          local size = n == 1 and 16 or 10
          items[#items + 1] = ornament(
            'marker',
            n == 1 and C.gold or C.normal,
            1,
            v2(x - size / 2, y - size / 2),
            v2(size, size)
          )
          items[#items + 1] = label(
            tostring(n),
            { pos = v2(DOC_M + 14, 3), size = v2(24, LH), alignH = ui.ALIGNMENT.Center, color = C.disabled }
          )
          items[#items + 1] = para(t, w - 42, n == 1 and C.pressed or C.header, v2(DOC_M + 42, 3))
          return { content = ui.content(items) }
        end)
      end
    end
  end
end

--- Document blocks for a group: array of { h=, build=function(width)->layout }.
local function docBlocks(g)
  local blocks = {}
  local function add(h, fn)
    blocks[#blocks + 1] = { h = h, build = fn }
  end
  local w = docWidth()
  local TS = math.floor(FS * 1.35)
  local titleH = Measure.height(g.name or g.id, w, TS)
  add(titleH + 10, function(_W)
    return {
      content = ui.content({
        {
          type = ui.TYPE.Text,
          template = TPL.textHeader,
          props = {
            text = Text.safe(g.name or g.id),
            textColor = C.gold,
            textSize = TS,
            autoSize = false,
            multiline = true,
            wordWrap = true,
            position = v2(DOC_M, 9),
            size = v2(w, titleH),
          },
        },
      }),
    }
  end)
  local gs = groupState(g)
  local disc = discoverOn() and D.discover or nil
  local info = g.unstarted and disc and (D.state:startsMap() or {})[g.id] or nil
  local stateText =
    D.l10n('log_state_line', { state = D.l10n('log_state_' .. gs), cat = D.l10n('cat_' .. Cats.forGroup(g)) })
  local stateH = Measure.height(stateText, w, FS)
  add(stateH + 4, function()
    return {
      content = ui.content({ para(stateText, w, gs == 'active' and C.patina or C.disabled, v2(DOC_M, 0)) }),
    }
  end)

  local function section(text, toggle, closed)
    add(LH + 14, function()
      local x, y = DOC_M, math.floor(LH / 2) + 6
      local lead = toggle and 20 or 0
      local start = math.min(w, lead + textWidthOf(text) + 8)
      local items = {
        label(text, { header = true, pos = v2(x + lead, 6), size = v2(w - lead, LH), color = C.gold }),
        solid(C.normal, 0.48, v2(x + start, y), v2(w - start, 1)),
        ornament('marker', C.gold, 1, v2(x + w - 5, y - 5), v2(10, 10)),
      }
      if toggle then
        items[#items + 1] = {
          type = ui.TYPE.Image,
          props = {
            resource = tex(
              closed and 'textures/omw_menu_scroll_right.dds' or 'textures/omw_menu_scroll_down.dds'
            ),
            position = v2(x, y - 7),
            size = v2(14, 14),
            color = C.gold,
          },
        }
      end
      return {
        content = ui.content(items),
        events = toggle and {
          mousePress = cb(function(e)
            if e.button == 1 then
              toggle()
            end
          end),
          focusGain = cb(function()
            items[1].props.textColor = C.pressed
            S.el:update()
          end),
          focusLoss = cb(function()
            items[1].props.textColor = C.gold
            S.el:update()
          end),
        } or nil,
      }
    end)
  end

  local function textBlock(t, color, x)
    t = Text.safe(t)
    local h = Measure.height(t, w - (x or 0), FS) + 6
    add(h, function()
      return { content = ui.content({ para(t, w - (x or 0), color or C.normal, v2(DOC_M + (x or 0), 2)) }) }
    end)
  end
  if g.unstarted then
    startDetails(g, info, disc, section, textBlock)
    if g.status == 'locked' then
      startNotes(g, info, section, textBlock)
      return blocks
    end
  end

  -- objectives: "Current objective" (rank 1 + its prerequisites as sub-lines), then collapsed alternatives
  if not g.journalOnly then
    section(D.l10n(g.unstarted and 'log_sec_how' or 'log_current'))
  end
  ---@type { [integer]: table, manualUndos?: table[] }
  local objectives = S.docObjectives or {}
  local function clickable(text, x, y, wd, onClick, color)
    local l = label(text, { pos = v2(x, y), size = v2(wd, LH), color = color or C.patina })
    l.events = {
      mousePress = cb(function(e)
        if e.button == 1 then
          onClick()
        end
      end),
      focusGain = cb(function()
        l.props.textColor = C.over
        S.el:update()
      end),
      focusLoss = cb(function()
        l.props.textColor = color or C.patina
        S.el:update()
      end),
    }
    return l
  end
  local function objRow(o, role)
    -- role: 'primary' | 'sub' | 'alt'
    local sub = role == 'sub'
    local indent = sub and 22 or 0
    local aw = sub and 0 or 24
    local mk = (o.derived or o.prereqOf) and o.markKey or nil
    local markKey = o.markedDone and o.key or mk
    local markLabel = D.l10n(o.markedDone and 'btn_mark_undo' or 'btn_mark_done')
    local markW = markKey and (textWidthOf(markLabel) + 10) or 0
    local textW = w - indent - aw - 8 - markW
    local txt = Text.safe(Text.stripMarkup(o.hint ~= '' and o.hint or (o.targetName or '')))
    if o.markedDone then
      txt = txt .. ' ' .. D.l10n('log_marked_done')
    end
    local th = Measure.height(txt, textW, FS)
    local bh = math.max(th, LH) + 12
    local primary = role == 'primary'
    local col = C.normal
    if o.waiting and not primary then
      col = C.disabled
    elseif primary then
      col = C.pressed
    end
    local glyph = ACTION_GLYPH[o.action or 'note'] or 'act_get'
    add(bh, function(_W)
      local c = {}
      if primary then
        c[#c + 1] = ornament('wash', C.bronze, 0.47, v2(DOC_M - 6, 1), v2(w + 12, bh - 2))
        c[#c + 1] = solid(C.gold, 0.9, v2(DOC_M - 7, 1), v2(2, bh - 2))
      end
      if sub then
        c[#c + 1] = ornament('dot', C.warn, 1, v2(DOC_M + 8, 10), v2(10, 10))
      else
        c[#c + 1] = ornament(
          glyph,
          primary and C.gold or (o.waiting and C.disabled or C.patina),
          1,
          v2(DOC_M + 2, 7),
          v2(16, 16)
        )
      end
      c[#c + 1] = para(txt, textW, col, v2(DOC_M + indent + aw + 4, 6))
      if markKey then
        c[#c + 1] = clickable(markLabel, DOC_M + w - markW, 6, markW, function()
          D.markDone(markKey, not o.markedDone)
          QL.refreshAfterChange()
        end)
      end
      return { content = ui.content(c) }
    end)
  end
  local grp = Declutter.group(objectives)
  if g.journalOnly then
    textBlock(D.l10n('log_journal_only'), C.normal)
  elseif grp.primary then
    for _, r in ipairs(grp.rows) do
      objRow(r.o, r.role)
    end
  elseif g.unstarted and info and info.hint and info.hint ~= '' then
    textBlock(Text.stripMarkup(info.hint))
  else
    add(LH + 6, function()
      return {
        content = ui.content({
          label(D.l10n('log_no_objectives'), { pos = v2(DOC_M, 2), size = v2(w, LH), color = C.disabled }),
        }),
      }
    end)
  end
  for _, undo in ipairs(objectives.manualUndos or {}) do
    objRow(undo, 'sub')
  end
  local alts = grp.alts
  if #alts > 0 then
    local open = S.altOpen[g.id]
    add(LH + 12, function()
      local t = D.l10n('log_alternatives', { count = #alts })
      local arrow = {
        type = ui.TYPE.Image,
        props = {
          resource = tex(
            open and 'textures/omw_menu_scroll_down.dds' or 'textures/omw_menu_scroll_right.dds'
          ),
          size = v2(14, 14),
          position = v2(DOC_M, 6),
          color = C.header,
        },
      }
      return {
        content = ui.content({
          arrow,
          clickable(t, DOC_M + 20, 4, w - 20, function()
            S.altOpen[g.id] = not S.altOpen[g.id] or nil
            setDocument(true)
          end, C.header),
        }),
      }
    end)
    if open then
      local vis, _hiddenN = Declutter.visibleAlts(alts, S.altAll[g.id], 3)
      local shown = #vis
      for _, o in ipairs(vis) do
        objRow(o, 'alt')
      end
      if #alts > shown then
        add(LH + 8, function()
          return {
            content = ui.content({
              clickable(D.l10n('log_show_all', { count = #alts }), DOC_M + 24, 2, w - 24, function()
                S.altAll[g.id] = true
                setDocument(true)
              end),
            }),
          }
        end)
      end
    end
  end

  if g.unstarted then
    startNotes(g, info, section, textBlock)
  end
  routeBlocks(g, objectives, section, add, w)
  if g.unstarted then
    return blocks
  end
  -- journal (newest first)
  section(D.l10n('log_journal'))
  local entries = S.docJournal or {}
  if #entries == 0 then
    add(LH + 6, function()
      return {
        content = ui.content({
          label(D.l10n('log_journal_empty'), { pos = v2(DOC_M, 2), size = v2(w, LH), color = C.disabled }),
        }),
      }
    end)
  end
  for _, e in ipairs(entries) do
    local body = Text.safe(Text.stripMarkup(e.text))
    local dl = dateLine(e)
    local th = Measure.height(body, w, FS)
    local h = (dl ~= '' and LH or 0) + th + 16
    add(h, function()
      local c = {}
      local y = 4
      if dl ~= '' then
        c[#c + 1] = label(dl, { pos = v2(DOC_M, y), size = v2(w, LH), color = C.patina })
        y = y + LH
      end
      c[#c + 1] = para(body, w, C.over, v2(DOC_M, y))
      c[#c + 1] = solid(C.normal, 0.25, v2(DOC_M, h - 5), v2(w, 1))
      return { content = ui.content(c) }
    end)
  end
  return blocks
end

function setDocument(keepOffset)
  local t0 = now()
  local g = S.sel and D.state:group(S.sel)
  S.docBlocks = nil
  if not g then
    S.docFor = nil
    S.docObjectives, S.docRoute, S.docJournal = {}, nil, {}
    S.doc:setItems({}, function()
      return {}
    end)
    S.noSel.props.visible = true
    S.noSel.props.text = D.l10n(#S.entries == 0 and 'log_filter_hint' or 'log_select_hint')
    S.el:update()
    return
  end
  S.noSel.props.visible = false
  local routeRev = D.routeRevision and D.routeRevision()
  if S.docFor ~= g.id or S.docRev ~= D.state.rev or S.docRouteRev ~= routeRev then
    S.docRouteRev = routeRev
    local locked = g.unstarted and g.status == 'locked'
    S.docObjectives = not locked and not g.journalOnly and D.objectivesFor(g) or {}
    local t1 = now()
    S.docRoute = not locked and D.routeFor(g, S.docObjectives) or nil
    stat('route.sidequery', now() - t1)
    S.docJournal = D.journalFor(g) or {}
    S.docFor, S.docRev = g.id, D.state.rev
  end
  local blocks = docBlocks(g)
  local heights = {}
  for i, b in ipairs(blocks) do
    heights[i] = b.h
  end
  S.docBlocks = blocks
  S.doc:setItems(heights, function(i, W)
    return blocks[i].build(W)
  end, keepOffset)
  stat('doc.setItems', now() - t0)
  S.el:update()
end

-- ------------------------------------------------------------------ footer state
local function updateKeyHint()
  if not S.hint then
    return
  end
  local g = S.sel and D.state:group(S.sel)
  local key = g and g.journalOnly and 'log_keys_journal' or 'log_keys_short'
  local width = S.hint.props.size.x
  if key == 'log_keys_short' and Measure.width(D.l10n(key), FS) > width then
    key = 'compact_keys'
  end
  S.hint.props.text = Measure.truncate(D.l10n(key), width, FS)
end

local function updateButtons()
  updateKeyHint()
  local g = S.sel and D.state:group(S.sel)
  local activeOk = g and D.state:canSelect(g) and D.state.selected ~= g.id
  S.btnActive:set(D.l10n('btn_set_active'), activeOk and true or false)
  local tracked = g and D.state:isTracked(g.id)
  S.btnTrack:set(
    D.l10n(tracked and 'btn_untrack_short' or 'btn_track_short'),
    D.state:canTrack(g) and true or false
  )
  local hid = g and D.state.hiddenByUser and D.state.hiddenByUser[g.id]
  S.btnHide:set(
    D.l10n(hid and 'btn_unhide_short' or 'btn_hide_short'),
    (g and not g.unstarted) and true or false
  )
end

-- ------------------------------------------------------------------ actions (same code paths the widgets call)
function QL.select(gid, noScroll)
  if not gid or gid == S.sel then
    return
  end
  local old = S.sel
  S.sel = gid
  S.docFor = nil
  local t0 = now()
  if old and S.entryOf[old] then
    rowStyle(S.entryOf[old])
  end
  local i = S.entryOf[gid]
  if i then
    rowStyle(i)
    if not noScroll then
      S.list:ensureVisible(i, 2, true)
    end
  end
  S.list:update()
  setDocument(false)
  updateButtons()
  S.el:update()
  stat('select', now() - t0)
end

local function headerCollapsed(hk, key)
  if hk == 'region' then
    return not S.regOpen[key]
  end
  if hk == 'area' then
    return S.areaClosed[key] and true or false
  end
  if hk == 'locked' then
    return S.lockedClosed[key] and true or false
  end
  return S.collapsed[key] and true or false
end

function QL.setHeaderCollapsed(hk, key, v)
  if headerCollapsed(hk, key) == v then
    return
  end
  if hk == 'region' then
    S.regOpen[key] = (not v) or nil
  elseif hk == 'area' then
    S.areaClosed[key] = v or nil
  elseif hk == 'locked' then
    S.lockedClosed[key] = v or nil
  else
    S.collapsed[key] = v or nil
  end
  setListItems(true)
end

function QL.toggleHeader(hk, key)
  QL.setHeaderCollapsed(hk, key, not headerCollapsed(hk, key))
end

function QL.refreshAfterChange()
  setListItems(true)
  setDocument(true)
  updateButtons()
  updateTitle()
end

function QL.actSetActive()
  local g = S.sel and D.state:group(S.sel)
  if not g or not D.state:canSelect(g) or D.state.selected == g.id then
    return
  end
  D.setActive(S.sel)
  QL.refreshAfterChange()
end

function QL.actTrack()
  local g = S.sel and D.state:group(S.sel)
  if not D.state:canTrack(g) then
    return
  end
  D.toggleTracked(S.sel)
  QL.refreshAfterChange()
end

function QL.actHide()
  local g = S.sel and D.state:group(S.sel)
  if not g or g.unstarted then
    return
  end
  local hid = D.state.hiddenByUser and D.state.hiddenByUser[g.id]
  D.setHidden(g.id, not hid)
  QL.refreshAfterChange()
  if not S.entryOf[S.sel] then
    -- selected quest left the filtered list: select a neighbour
    local first = S.questIdx[1]
    S.sel = nil
    if first then
      QL.select(S.entries[first].gid)
    else
      setDocument(false)
      updateButtons()
    end
  end
end

-- A filtered-out selection must not keep its details or actions.
local function selectVisible()
  if S.sel and S.entryOf[S.sel] then
    return
  end
  local first = S.questIdx[1]
  if first then
    QL.select(S.entries[first].gid, true)
  else
    S.sel, S.docFor = nil, nil
    setDocument(false)
    updateButtons()
    S.el:update()
  end
end

function QL.setSearch(text)
  S.search = text or ''
  S.searchEdit.props.text = S.search
  S.searchHint.props.visible = S.search == ''
  S.clearSearch.layout.props.visible = S.search ~= ''
  setListItems(false)
  selectVisible()
end

local function savePrefs()
  if D.savePrefs then
    D.savePrefs({ unstarted = S.flt.unstarted and true or false, group = S.group })
  end
end

function QL.setFilter(name, v)
  S.flt[name] = v
  if S.toggles[name] then
    S.toggles[name]:style()
  end
  if name == 'unstarted' then
    savePrefs()
  end
  setListItems(false)
  selectVisible()
  updateTitle()
end

function QL.setGroup(mode)
  S.group = (mode == 'place') and 'place' or 'cat'
  if S.btnGroup then
    S.btnGroup:set(D.l10n(S.group == 'place' and 'grp_place' or 'grp_category'), true)
  end
  savePrefs()
  setListItems(false)
  selectVisible()
  if S.sel and S.entryOf[S.sel] then
    S.list:ensureVisible(S.entryOf[S.sel], 2, true)
  end
end

local function moveSelection(dir)
  local idx = S.questIdx
  if #idx == 0 then
    return
  end
  local cur = S.entryOf[S.sel]
  local pos = 0
  for n, i in ipairs(idx) do
    if i == cur then
      pos = n
    end
  end
  local n = math.max(1, math.min(#idx, pos + dir))
  if pos == 0 then
    n = 1
  end
  QL.select(S.entries[idx[n]].gid)
end

--- Header (kind, key) the selected quest is listed under.
local function selectedHeader()
  local i = S.sel and S.entryOf[S.sel]
  local e = i and S.entries[i]
  if e and e.hdr then
    return e.hdr[1], e.hdr[2]
  end
  return nil
end

local function collapseSelected(v)
  local hk, k = selectedHeader()
  if hk then
    QL.setHeaderCollapsed(hk, k, v)
  end
end

-- ------------------------------------------------------------------ window layout
local function layerSize()
  local w, h = 1920, 1080
  pcall(function()
    local idx = ui.layers.indexOf('Windows')
    local sz = ui.layers[idx].size
    w, h = sz.x, sz.y
  end)
  return w, h
end

local function pxScale()
  local s = 1
  pcall(function()
    local lw = layerSize()
    s = ui.screenSize().x / lw
  end)
  return s
end

local function place(layout, rect)
  layout.props.position = v2(rect.x, rect.y)
  layout.props.size = v2(rect.w, rect.h)
end

local function applyLayout()
  local g = S.geom
  S.root.props.position = v2(g.x, g.y)
  S.root.props.size = v2(g.w, g.h)
  S.bgFrame.set(0, 0, g.w, g.h)
  local r = WL.compute(g.w, g.h, S.twoRows and 2 or 1)
  S.rects = r
  place(S.titleBar, r.title)
  S.titleFrame.set(0, 0, r.title.w, r.title.h)
  S.titleLabel.props.position = v2(36, 0)
  S.titleLabel.props.size = v2(210, r.title.h)
  S.progress.props.position = v2(246, 0)
  S.progress.props.size = v2(math.max(0, r.title.w - 286), r.title.h)
  S.closeBtn.layout.props.position = v2(r.title.w - 25, 3)
  place(S.toolbar, r.tool)
  local rowH = WL.TOOL_H
  local x = r.tool.w
  if S.twoRows then
    -- row 1: search + grouping switch; row 2: the toggles, labels shrunk to fit the width
    local bw = S.btnGroup.layout.props.size.x
    S.btnGroup.layout.props.position =
      v2(r.tool.w - bw, math.floor((rowH - S.btnGroup.layout.props.size.y) / 2))
    x = r.tool.w - bw - 8
    local n, total = #S.toggleOrder, 0
    for _, t in ipairs(S.toggleOrder) do
      total = total + t.want
    end
    local avail = r.tool.w - 4 * (n - 1)
    local compact = total > avail
    if compact then
      total = 0
      for _, t in ipairs(S.toggleOrder) do
        total = total + Measure.width(t.compact, FS) + 28
      end
    end
    local tx, ty = 0, rowH + 2 + math.floor((rowH - (LH + 12)) / 2)
    for i, t in ipairs(S.toggleOrder) do
      local text = compact and t.compact or t.text
      local want = compact and (Measure.width(text, FS) + 28) or t.want
      t.w = math.floor(want + (avail - total) / n)
      if i == n then
        t.w = r.tool.w - tx
      end
      t.layout.props.size = v2(t.w, LH + 12)
      t.lbl.props.size = v2(math.max(10, t.w - 24), LH)
      t.lbl.props.text = (Measure.truncate(text, t.w - 24, FS))
      t.layout.props.position = v2(tx, ty)
      tx = tx + t.w + 4
    end
  else
    for i = #S.toggleOrder, 1, -1 do
      local t = S.toggleOrder[i]
      x = x - t.w
      t.layout.props.position = v2(x, math.floor((rowH - (LH + 12)) / 2))
    end
  end
  local sw = math.max(80, x - (S.twoRows and 0 or 10))
  S.searchFrame.set(0, 0, sw, rowH)
  S.clearSearch.layout.props.position = v2(sw - 27, math.floor((rowH - 22) / 2))
  S.searchEdit.props.size = v2(sw - 38, FS + 4)
  S.searchEdit.props.position = v2(8, math.floor((rowH - (FS + 4)) / 2))
  S.searchHint.props.position = v2(10, math.floor((rowH - LH) / 2))
  S.searchHint.props.size = v2(sw - 20, LH)
  S.listFrame.set(r.list.x, r.list.y, r.list.w, r.list.h)
  S.docFrame.set(r.doc.x, r.doc.y, r.doc.w, r.doc.h)
  S.list:setPosition(r.list.x + BORDER, r.list.y + BORDER)
  S.doc:setPosition(r.doc.x + BORDER, r.doc.y + BORDER)
  S.empty.props.position = v2(r.list.x + 12, r.list.y + 12)
  S.empty.props.size = v2(math.max(40, r.list.w - 24), LH * 2)
  S.noSel.props.position = v2(r.doc.x + 12, r.doc.y + math.max(4, r.doc.h / 2 - LH))
  S.noSel.props.size = v2(math.max(40, r.doc.w - 24), LH * 2)
  place(S.footer, r.foot)
  local bx = 0
  for _, b in ipairs({ S.btnActive, S.btnTrack, S.btnHide }) do
    b.layout.props.position = v2(bx, 0)
    bx = bx + b.layout.props.size.x + 8
  end
  local cw = S.btnClose.layout.props.size.x
  S.btnClose.layout.props.position = v2(math.max(bx, r.foot.w - cw), 0)
  local hintW = r.foot.w - 24
  S.hint.props.position = v2(12, LH + 14)
  S.hint.props.size = v2(math.max(0, hintW), LH)
  updateKeyHint()
  S.grip.props.position = v2(r.grip.x, r.grip.y)
end

local function resizePanes()
  local r = S.rects
  S.list:setSize(r.list.w - 2 * BORDER, r.list.h - 2 * BORDER)
  S.doc:setSize(r.doc.w - 2 * BORDER, r.doc.h - 2 * BORDER)
  setListItems(true)
  setDocument(true)
  updateTitle()
end

local function saveGeometry()
  if D.saveGeometry and S.geom then
    D.saveGeometry({ x = S.geom.x, y = S.geom.y, w = S.geom.w, h = S.geom.h })
  end
end

--- Programmatic resize/move (used by the title/grip drags and by the test scenarios).
function QL.setGeometry(g, panes)
  local lw, lh = layerSize()
  S.geom = WL.clampGeometry(g, lw, lh)
  applyLayout()
  if panes ~= false then
    resizePanes()
  end
  S.el:update()
end

-- ------------------------------------------------------------------ tooltip (Notification layer)
function QL._hideTip()
  if S.tip then
    S.tip:destroy()
    S.tip = nil
  end
end

local function showTip(text)
  QL._hideTip()
  local lw, lh = layerSize()
  local w = math.min(lw - 20, Measure.width(text, FS) + 16)
  local m = S.mouse or v2(100, 100)
  local x = math.max(2, math.min(lw - w - 2, m.x + 14))
  local y = math.max(2, math.min(lh - LH - 10, m.y + 20))
  local fr = mkFrame(true)
  fr.set(0, 0, w, LH + 8)
  S.tip = ui.create({
    layer = 'Notification',
    type = ui.TYPE.Widget,
    props = { position = v2(x, y), size = v2(w, LH + 8) },
    content = ui.content({
      fr.layout,
      label(text, { pos = v2(8, 4), size = v2(w - 12, LH), color = C.normal }),
    }),
  })
end

-- ------------------------------------------------------------------ build / open / close
local function toggleLayout(name, text, w)
  local t = { w = w, want = w, text = text, compact = D.l10n('compact_' .. name) }
  t.dot = {
    type = ui.TYPE.Image,
    props = {
      resource = tex('textures/menu_on_dot.dds'),
      size = v2(14, 14),
      position = v2(4, math.floor((LH - 14) / 2) + 6),
      color = C.normal,
    },
  }
  t.fill = solid(C.bronze, 0)
  t.line = solid(C.gold, 0, v2(0, LH + 10), v2(0, 1))
  t.line.props.relativeSize = v2(1, 0)
  t.lbl = label(text, { pos = v2(22, 6), size = v2(w - 24, LH), color = C.normal })
  function t:style()
    local on = S.flt[name]
    self.fill.props.alpha = self.over and 0.37 or (on and 0.22 or 0)
    self.line.props.alpha = on and 0.8 or 0
    self.dot.props.resource = tex(on and 'textures/menu_on_dot.dds' or 'textures/menu_off_dot.dds')
    self.dot.props.color = self.over and C.over or C.normal
    self.lbl.props.textColor = self.over and C.over or (on and C.gold or C.disabled)
  end
  t.layout = {
    props = { size = v2(w, LH + 12) },
    content = ui.content({ t.fill, t.line, t.dot, t.lbl }),
    events = {
      focusGain = cb(function()
        t.over = true
        t:style()
        S.el:update()
      end),
      focusLoss = cb(function()
        t.over = false
        t:style()
        S.el:update()
      end),
      mousePress = cb(function(e)
        if e.button == 1 then
          QL.setFilter(name, not S.flt[name])
        end
      end),
    },
  }
  t:style()
  return t
end

local function textWidth(s)
  return Measure.width(s, FS)
end

local function buildWindow()
  C = palette()
  QL.ensurePrefs()
  S.routeClosed = {}
  S.search = ''
  S.altOpen, S.altAll = S.altOpen or {}, S.altAll or {}
  S.focus = 'list'
  S.sel = D.state.selected
  S.docFor = nil
  S.hover, S.refs = nil, {}
  local lw, lh = layerSize()
  S.geom = WL.clampGeometry(D.loadGeometry and D.loadGeometry() or nil, lw, lh)

  local scale = pxScale()
  local colors = { normal = C.normal, over = C.over, groove = C.black }
  local function timing(label2, ms)
    if label2 == 'scroll' then
      stat('scroll.step', ms)
    end
  end
  S.list = SV.new({
    width = 300,
    height = 300,
    step = ROW_H * 3,
    buffer = ROW_H * 6,
    colors = colors,
    log = D.log,
    timing = timing,
    pxScale = scale,
    onHover = function(_, v)
      if v then
        S.hoverPane = 'list'
      end
    end,
  })
  S.doc = SV.new({
    width = 300,
    height = 300,
    step = LH * 3,
    buffer = 240,
    slack = LH,
    colors = colors,
    log = D.log,
    timing = timing,
    pxScale = scale,
    onHover = function(_, v)
      if v then
        S.hoverPane = 'doc'
      end
    end,
  })

  -- title bar
  S.titleLabel = label(
    'Wayfinder  /  ' .. D.l10n('log_window_title'),
    { header = true, color = C.gold, alignV = ui.ALIGNMENT.Center }
  )
  S.progress = label('', { color = C.header, alignH = ui.ALIGNMENT.End, alignV = ui.ALIGNMENT.Center })
  S.titleFrame = mkFrame(true, { leather(1), ornament('wash', C.bronze, 0.32) })
  S.seal = ornament('rose', C.gold, 1, v2(6, 2), v2(24, 24))
  S.titleBar = {
    props = { position = v2(0, 0), size = v2(100, 26) },
    content = ui.content({ S.titleFrame.layout, S.seal, S.titleLabel, S.progress }),
    events = {
      mousePress = cb(function(e)
        if e.button == 1 then
          S.winDrag = 'move'
          input.getMouseMoveX()
          input.getMouseMoveY()
        end
      end),
      mouseRelease = cb(function()
        if S.winDrag then
          S.winDrag = nil
          saveGeometry()
        end
      end),
    },
  }
  S.closeBtn = button('x', 22, function()
    QL.close()
  end, 22)
  S.titleBar.content:add(S.closeBtn.layout)

  -- toolbar
  S.searchHint = label(D.l10n('log_search_hint'), { pos = v2(8, 6), size = v2(100, LH), color = C.disabled })
  S.searchEdit = {
    type = ui.TYPE.TextEdit,
    template = TPL.textEditLine,
    props = {
      text = '',
      position = v2(6, 6),
      size = v2(100, FS + 4),
      autoSize = false,
      textColor = C.pressed,
    },
    events = {
      textChanged = cb(function(s)
        if s ~= S.search then
          QL.setSearch(s)
        end
      end),
      focusGain = cb(function()
        S.searchFocus = true
      end),
      focusLoss = cb(function()
        S.searchFocus = false
      end),
    },
  }
  S.searchFrame = mkFrame(true)
  S.clearSearch = button('x', 22, function()
    QL.setSearch('')
  end, 22)
  S.clearSearch.layout.props.visible = false
  S.toggleOrder, S.toggles = {}, {}
  S.twoRows = discoverOn() and true or false
  local filters = {
    { 'active', 'flt_active' },
    { 'finished', 'flt_finished' },
    { 'hidden', 'flt_hidden' },
    { 'tracked', 'flt_tracked' },
  }
  if S.twoRows then
    filters[#filters + 1] = { 'unstarted', 'flt_unstarted' }
    filters[#filters + 1] = { 'here', 'flt_here' }
  end
  for _, f in ipairs(filters) do
    local txt = D.l10n(f[2])
    local t = toggleLayout(f[1], txt, textWidth(txt) + 40)
    S.toggles[f[1]] = t
    S.toggleOrder[#S.toggleOrder + 1] = t
  end
  local toolContent = { S.searchFrame.layout, S.searchHint, S.searchEdit, S.clearSearch.layout }
  S.btnGroup = nil
  if S.twoRows then
    local a, b = D.l10n('grp_category'), D.l10n('grp_place')
    S.btnGroup = button(
      D.l10n(S.group == 'place' and 'grp_place' or 'grp_category'),
      math.max(textWidth(a), textWidth(b)) + 28,
      function()
        QL.setGroup(S.group == 'place' and 'cat' or 'place')
      end
    )
    toolContent[#toolContent + 1] = S.btnGroup.layout
  end
  for _, t in ipairs(S.toggleOrder) do
    toolContent[#toolContent + 1] = t.layout
  end
  S.toolbar = { props = { position = v2(0, 0), size = v2(100, 30) }, content = ui.content(toolContent) }

  S.listFrame = mkFrame(true, { leather(0.64) })
  S.watermark = ornament('rose', C.normal, 0.06, v2(0, 0), v2(200, 200))
  S.watermark.props.relativePosition = v2(1, 1)
  S.watermark.props.anchor = v2(0.74, 0.74)
  S.docFocus = solid(C.gold, 0.95, v2(0, 0), v2(0, 2))
  S.docFocus.props.relativeSize = v2(1, 0)
  S.docFocus.props.visible = false
  S.docFrame = mkFrame(true, { leather(1), S.watermark, S.docFocus })
  S.bgFrame = mkFrame(true, { leather(0.48) })
  S.empty = label(D.l10n('log_no_results'), { color = C.disabled, wrap = true })
  S.noSel = label(
    D.l10n('log_select_hint'),
    { color = C.header, wrap = true, alignH = ui.ALIGNMENT.Center, alignV = ui.ALIGNMENT.Center }
  )

  -- footer
  S.btnActive = button(D.l10n('btn_set_active'), textWidth(D.l10n('btn_set_active')) + 28, function()
    QL.actSetActive()
  end)
  S.btnActive.primary = true
  local trackW = math.max(textWidth(D.l10n('btn_track_short')), textWidth(D.l10n('btn_untrack_short'))) + 28
  S.btnTrack = button(D.l10n('btn_track_short'), trackW, function()
    QL.actTrack()
  end)
  local hideW = math.max(textWidth(D.l10n('btn_hide_short')), textWidth(D.l10n('btn_unhide_short'))) + 28
  S.btnHide = button(D.l10n('btn_hide_short'), hideW, function()
    QL.actHide()
  end)
  S.btnClose = button(D.l10n('btn_close'), textWidth(D.l10n('btn_close')) + 28, function()
    QL.close()
  end)
  S.hint = label(D.l10n('log_keys_short'), { color = C.disabled, alignH = ui.ALIGNMENT.Center })
  S.footer = {
    props = { position = v2(0, 0), size = v2(100, 32) },
    content = ui.content({
      S.btnActive.layout,
      S.btnTrack.layout,
      S.btnHide.layout,
      S.btnClose.layout,
      S.hint,
    }),
  }

  S.grip = {
    type = ui.TYPE.Image,
    props = { resource = tex('textures/menu_size_button.dds'), size = v2(16, 16), position = v2(0, 0) },
    events = {
      mousePress = cb(function(e)
        if e.button == 1 then
          S.winDrag = 'resize'
          input.getMouseMoveX()
          input.getMouseMoveY()
        end
      end),
      mouseRelease = cb(function()
        if S.winDrag then
          S.winDrag = nil
          saveGeometry()
        end
      end),
    },
  }

  S.root = {
    layer = 'Windows',
    type = ui.TYPE.Widget,
    props = { position = v2(0, 0), size = v2(100, 100) },
    content = ui.content({
      S.bgFrame.layout,
      S.titleBar,
      S.toolbar,
      S.listFrame.layout,
      S.docFrame.layout,
    }),
  }
end

function QL.isOpen()
  return S.el ~= nil or S.opening
end

--- Title bar: window title plus the overall progress ("Done 120 / 487 - not started 12").
function updateTitle()
  if not (S.el and S.titleLabel) then
    return
  end
  local text = ''
  if discoverOn() then
    local sm = D.discover:summary()
    local counts = { done = sm.done, total = sm.total, n = sm.notStarted }
    text = D.l10n('log_progress', counts)
    if Measure.width(text, FS) > S.progress.props.size.x then
      text = D.l10n('compact_progress', counts)
    end
  end
  S.progress.props.text = text
  S.el:update()
end

--- Window prefs: remembered for the session; "Not started" and the grouping also persist in storage.
function QL.ensurePrefs()
  if S.flt then
    return
  end
  S.flt = { active = true, finished = true, hidden = false, tracked = false, unstarted = false, here = false }
  S.group = 'cat'
  S.collapsed, S.regOpen, S.areaClosed, S.lockedClosed = {}, {}, {}, {}
  local p = D.loadPrefs and D.loadPrefs() or nil
  if p then
    S.flt.unstarted = p.unstarted and true or false
    if p.group == 'place' then
      S.group = 'place'
    end
  end
end

--- Make the area (and its region) of the selected quest visible in the place view.
local function revealSelected()
  if not (discoverOn() and S.sel) then
    return
  end
  local g = D.state:group(S.sel)
  if not g then
    return
  end
  local rk, ak = placeKeys(g)
  S.regOpen[rk] = true
  S.areaClosed[ak or Places.UNKNOWN] = nil
end

--- Open the window on Not started + Active, Here, by place (switches filters in place if already open).
function QL.openHere()
  if not D then
    return
  end
  if not discoverOn() then
    QL.open()
    return
  end
  QL.ensurePrefs()
  if not S.hereSaved then
    S.hereSaved = {
      flt = {
        active = S.flt.active,
        finished = S.flt.finished,
        hidden = S.flt.hidden,
        tracked = S.flt.tracked,
        unstarted = S.flt.unstarted,
        here = S.flt.here,
      },
      group = S.group,
    }
  end
  S.flt.active, S.flt.unstarted, S.flt.here = true, true, true
  S.flt.finished, S.flt.hidden, S.flt.tracked = false, false, false
  if S.el then
    for _, t in pairs(S.toggles or {}) do
      t:style()
    end
    S.group = 'place'
    if S.btnGroup then
      S.btnGroup:set(D.l10n('grp_place'), true)
    end
    revealSelected()
    setListItems(false)
    selectVisible()
    updateTitle()
    return
  end
  S.group = 'place'
  QL.open()
end

--- The "quests here" key: open the window on Not started + Active, Here, by place; again: close.
function QL.toggleHere()
  if not D then
    return
  end
  if S.el then
    if S.searchFocus then
      return
    end
    QL.close()
    return
  end
  QL.openHere()
end

function QL.open()
  if S.el or not D then
    return
  end
  S.opening = true
  local t0 = now()
  local ok, err = pcall(buildWindow)
  if not ok then
    S.opening = false
    D.log('questlog build error: ' .. tostring(err))
    return
  end
  -- The scroll views are separate elements parented through the root content: embed their roots.
  S.root.content:add(S.list.root)
  S.root.content:add(S.doc.root)
  S.root.content:add(S.empty)
  S.root.content:add(S.noSel)
  S.root.content:add(S.footer)
  S.root.content:add(S.grip)
  S.el = ui.create(S.root)
  S.list.host, S.doc.host = S.el, S.el
  QL.setGeometry(S.geom, false)
  S.list:setSize(S.rects.list.w - 2 * BORDER, S.rects.list.h - 2 * BORDER)
  S.doc:setSize(S.rects.doc.w - 2 * BORDER, S.rects.doc.h - 2 * BORDER)
  if S.group == 'place' then
    revealSelected()
  end
  buildEntries()
  if not S.sel or not S.entryOf[S.sel] then
    local first = S.questIdx[1]
    S.sel = first and S.entries[first].gid or nil
  end
  setListItems(false)
  if S.sel and S.entryOf[S.sel] then
    S.list:scrollTo(math.max(0, (S.entryOf[S.sel] - 3) * ROW_H), false)
  end
  setDocument(false)
  updateButtons()
  updateTitle()
  S.el:update()
  I.UI.setMode('Interface', { windows = {} })
  S.opening = false
  stat('open', now() - t0)
end

local function destroyWindow()
  QL._hideTip()
  local el = S.el
  if not el then
    return
  end
  saveGeometry()
  S.winDrag = nil
  S.searchFocus = false
  S.el = nil
  el:destroy()
  if S.hereSaved then
    for k, v in pairs(S.hereSaved.flt) do
      S.flt[k] = v
    end
    S.group = S.hereSaved.group
    S.hereSaved = nil
  end
  S.list.host, S.doc.host = nil, nil
  flushStats()
end

function QL.close()
  destroyWindow()
  if I.UI.getMode() == 'Interface' then
    I.UI.removeMode('Interface')
  end
end

function QL.toggle()
  if S.el then
    if S.searchFocus then
      return
    end -- the toggle key was typed into the search box
    QL.close()
  else
    QL.open()
  end
end

function QL.onUiModeChanged(data)
  if S.el and not S.opening and data.newMode ~= 'Interface' then
    destroyWindow()
  end
end

-- ------------------------------------------------------------------ input
local function focused()
  return S.focus == 'doc' and S.doc or S.list
end

function QL.onKey(key)
  if not S.el then
    return false
  end
  local K = input.KEY
  local c = key.code
  if c == K.Escape then
    QL.close()
    return true
  end
  if c == K.UpArrow then
    if S.focus == 'doc' then
      S.doc:scrollBy(-S.doc.step, true)
    else
      moveSelection(-1)
    end
  elseif c == K.DownArrow then
    if S.focus == 'doc' then
      S.doc:scrollBy(S.doc.step, true)
    else
      moveSelection(1)
    end
  elseif c == K.PageUp then
    focused():page(-1)
  elseif c == K.PageDown then
    focused():page(1)
  elseif c == K.Home then
    focused():home()
  elseif c == K.End then
    focused():finish()
  elseif c == K.Tab then
    focusPane(S.focus == 'list' and 'doc' or 'list')
  elseif S.searchFocus then
    return false
  elseif c == K.LeftArrow then
    collapseSelected(true)
  elseif c == K.RightArrow then
    collapseSelected(false)
  elseif c == K.Enter then
    QL.actSetActive()
  elseif c == K.T then
    QL.actTrack()
  elseif c == K.H then
    QL.actHide()
  else
    return false
  end
  return true
end

function QL.onPad(id)
  if not S.el then
    return
  end
  local B = input.CONTROLLER_BUTTON
  if id == B.B then
    QL.close()
  elseif id == B.DPadUp then
    moveSelection(-1)
  elseif id == B.DPadDown then
    moveSelection(1)
  elseif id == B.DPadLeft then
    collapseSelected(true)
  elseif id == B.DPadRight then
    collapseSelected(false)
  elseif id == B.A then
    QL.actSetActive()
  elseif id == B.X then
    QL.actTrack()
  elseif id == B.Y then
    QL.actHide()
  elseif id == B.LeftShoulder or id == B.RightShoulder then
    focusPane(S.focus == 'list' and 'doc' or 'list')
  end
end

function QL.onWheel(vertical)
  if not S.el or not vertical or vertical == 0 then
    return
  end
  local pane = S.hoverPane
  local sv = (pane == 'doc') and S.doc or ((pane == 'list') and S.list or focused())
  if not sv.hovered then
    sv = focused()
  end
  sv:wheel(vertical > 0 and 1 or -1)
end

function QL.onFrame(dt)
  if not S.el then
    return
  end
  if S.listRev ~= D.state.rev and not S.winDrag then
    QL.refreshAfterChange()
  end
  if S.winDrag then
    if input.isMouseButtonPressed(1) then
      local dx, dy = input.getMouseMoveX() / pxScale(), input.getMouseMoveY() / pxScale()
      if dx ~= 0 or dy ~= 0 then
        local g = S.geom
        local ng = { x = g.x, y = g.y, w = g.w, h = g.h }
        if S.winDrag == 'move' then
          ng.x, ng.y = g.x + dx, g.y + dy
        else
          ng.w, ng.h = g.w + dx, g.h + dy
        end
        QL.setGeometry(ng, S.winDrag == 'resize')
      end
    else
      S.winDrag = nil
      saveGeometry()
    end
  end
  S.list.focused = S.focus == 'list'
  S.doc.focused = S.focus == 'doc'
  S.list.padEnabled, S.doc.padEnabled = true, true
  S.list:onFrame(dt)
  S.doc:onFrame(dt)
  if S.tipRow and not S.tip and S.tipAt and core.getRealTime() - S.tipAt > 0.6 then
    local r = S.refs[S.tipRow]
    if r and r.cut then
      showTip(r.full)
    end
  end
end

-- ------------------------------------------------------------------ debug / test hooks (call the same paths as the widgets)
QL.test = {
  snapshot = function()
    local g, list = S.geom, S.list
    return {
      selected = S.sel,
      entries = #S.entries,
      stacked = S.rects.stacked,
      geometry = string.format('%d,%d %dx%d', g.x, g.y, g.w, g.h),
      offset = list.off,
      maxOffset = math.max(0, list.total - list.h),
      scrollbar = list:needsBar(),
    }
  end,
  alts = function(gid, all)
    S.altOpen[gid] = true
    S.altAll[gid] = all and true or nil
    setDocument(true)
  end,
  tooltip = function(i)
    S.tipRow, S.tipAt = i, core.getRealTime() - 1
  end,
  firstCut = function()
    for i, r in pairs(S.refs or {}) do
      if r.cut then
        return i
      end
    end
  end,
  wheel = function(pane, ticks)
    (pane == 'doc' and S.doc or S.list):wheel(ticks)
  end,
  key = function(code)
    return QL.onKey({ code = code })
  end,
  settle = function()
    for _ = 1, 40 do
      S.list:onFrame(0.016)
      S.doc:onFrame(0.016)
    end
  end,
  step = function(pane, dir)
    local sv = pane == 'doc' and S.doc or S.list
    sv:scrollBy(dir * sv.step, true)
  end,
  jump = function(pane, off)
    local sv = pane == 'doc' and S.doc or S.list
    sv:scrollTo(off, false)
  end,
  thumbDrag = function(pane, frac)
    local sv = pane == 'doc' and S.doc or S.list
    sv.drag = { off = sv.off, accum = 0 }
    sv:_dragBy(frac * (sv.h - 2 * SV.BAR_W) * 2) -- more than the travel, so it must clamp
    sv.drag = nil
  end,
  tip = function(gid)
    local i = S.entryOf[gid]
    local r = i and S.refs[i]
    S.mouse = v2(300, 300)
    if r then
      showTip(r.full .. ' (tooltip)')
    end
  end,
  hideTip = function()
    QL._hideTip()
  end,
  press = function(name)
    if name == 'active' then
      QL.actSetActive()
    elseif name == 'track' then
      QL.actTrack()
    else
      QL.actHide()
    end
  end,
  pageTrack = function(pane, dir)
    (pane == 'doc' and S.doc or S.list):page(dir)
  end,
}

function QL.debugInfo()
  if not S.el then
    return 'closed'
  end
  local g = S.geom
  local function sv(x)
    return string.format(
      'off=%.0f/%.0f total=%d rows=%d..%d bar=%s',
      x.off,
      x.target,
      x.total,
      x.first,
      x.last,
      tostring(x:needsBar())
    )
  end
  return string.format(
    'geom=%d,%d %dx%d stacked=%s entries=%d sel=%s list{%s} doc{%s} search="%s" group=%s flt=%s%s%s%s%s%s',
    g.x,
    g.y,
    g.w,
    g.h,
    tostring(S.rects.stacked),
    #S.entries,
    tostring(S.sel),
    sv(S.list),
    sv(S.doc),
    S.search,
    S.group,
    S.flt.active and 'A' or '-',
    S.flt.finished and 'F' or '-',
    S.flt.hidden and 'H' or '-',
    S.flt.tracked and 'T' or '-',
    S.flt.unstarted and 'N' or '-',
    S.flt.here and 'E' or '-'
  )
end

function QL.refresh()
  if S.el then
    QL.refreshAfterChange()
  end
end
function QL.setActive(gid)
  D.setActive(gid)
  QL.refresh()
end
function QL.stats()
  return stats
end
function QL.flushStats()
  flushStats()
end

return QL
