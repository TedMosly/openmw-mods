-- Italian locale support.
-- The Italian game uses the same records as the English one, so Wayfinder's English data build is reused and its
-- text is translated while each module loads (see Data.translate in logic/data.lua):
--   * quest titles, objective hints, requirement notes and region names come from data/it/tr.lua;
--   * names of people, creatures, items and dialogue topics that appear in a hint are replaced with the names
--     read from the installed game, so they match what the player sees in dialogue (e.g. "Trueflame" -> the
--     topic name of the Italian translation), via the opts.liveName / opts.liveTopic callbacks.
-- Pure Lua 5.1; every engine access is done by the callbacks the player script passes in.
local M = {}

local function plainReplace(s, from, to)
  if not s or not from or from == '' or not to or to == '' or from == to then return s end
  local out, pos = {}, 1
  while true do
    local i, j = s:find(from, pos, true)
    if not i then break end
    out[#out + 1] = s:sub(pos, i - 1)
    out[#out + 1] = to
    pos = j + 1
  end
  if pos == 1 then return s end
  out[#out + 1] = s:sub(pos)
  return table.concat(out)
end
M.plainReplace = plainReplace

--- opts = { tr = data/it/tr.lua table, enNames = english names table, liveName = function(id) -> string|nil,
---          liveTopic = function(infoId) -> string|nil }
function M.new(opts)
  local self = { tr = opts.tr or {}, enNames = opts.enNames or {}, liveName = opts.liveName, liveTopic = opts.liveTopic,
    liveTitle = opts.liveTitle, extra = opts.extra or {} }
  local T = self.tr
  local hints, quests, reqs, regions, topicInfo =
    T.hints or {}, T.quests or {}, T.requires or {}, T.regions or {}, T.topicInfo or {}

  local X = self.extra or {}
  local extraHints = X.hints or {}
  local extraSteps = X.steps or X
  local drops = X.drop or {}
  local startNotes = X.startNotes or {}
  local startHints = X.startHints or {}
  local startExcludes = X.startExcludes or {}
  local nameMemo = {}
  local function live(id)
    if type(id) ~= 'string' then return nil end
    local v = nameMemo[id]
    if v == nil then
      v = false
      if self.liveName then
        local ok, n = pcall(self.liveName, id)
        if ok and type(n) == 'string' and n ~= '' then v = n end
      end
      nameMemo[id] = v
    end
    return v or nil
  end

  local topicMemo = {}
  local function topicFromInfo(infoId)
    if not infoId or not self.liveTopic then return nil end
    local v = topicMemo[infoId]
    if v == nil then
      local ok, n = pcall(self.liveTopic, infoId)
      v = (ok and type(n) == 'string' and n ~= '') and n or false
      topicMemo[infoId] = v
    end
    return v or nil
  end

  --- Replace an English record name in text with the installed game's name for that record.
  local function swapName(text, id)
    local en = self.enNames[id]
    if type(en) ~= 'string' or en == '' then return text end
    local lv = live(id)
    if lv and lv ~= en then return plainReplace(text, en, lv) end
    return text
  end

  --- Replace every quoted English topic ("...") with the game's topic name, when the topic is known.
  local function swapQuotedTopics(text, primaryTopic, primaryInfo)
    if primaryTopic and primaryInfo then
      local lv = topicFromInfo(primaryInfo)
      if lv and lv ~= primaryTopic then
        text = plainReplace(text, '"' .. primaryTopic .. '"', '"' .. lv .. '"')
        text = plainReplace(text, "'" .. primaryTopic .. "'", "'" .. lv .. "'")
        if #primaryTopic > 3 then text = plainReplace(text, primaryTopic, lv) end
      end
    end
    return (text:gsub('"([^"]+)"', function(q)
      local info = topicInfo[q:lower()]
      local lv = info and topicFromInfo(info)
      if lv and lv ~= q then return '"' .. lv .. '"' end
      return nil
    end))
  end

  local function ids(list)
    if type(list) ~= 'table' then return {} end
    return list
  end

  --- Translate one objective (or starts.lua entry) in place.
  local function objective(o)
    if type(o) ~= 'table' or o.__it then return end
    o.__it = true
    if type(o.hint) == 'string' and o.hint ~= '' then
      local h = extraHints[o.hint] or hints[o.hint] or o.hint
      -- topics first (exact names from the game's dialogue), then record names
      local info = type(o.src) == 'string' and o.src:match('^info:(.+)$') or nil
      h = swapQuotedTopics(h, type(o.topic) == 'string' and o.topic or nil, info)
      for _, id in ipairs(ids(o.targets)) do h = swapName(h, id) end
      if type(o.giver) == 'string' then h = swapName(h, o.giver) end
      for _, r in ipairs(ids(o.requires)) do
        if type(r) == 'table' then
          if type(r.id) == 'string' then h = swapName(h, r.id) end
          for _, iid in ipairs(ids(r.ids)) do h = swapName(h, iid) end
        end
      end
      o.hint = h
    end
    for _, r in ipairs(ids(o.requires)) do
      if type(r) == 'table' and type(r.text) == 'string' then r.text = reqs[r.text] or r.text end
    end
    if type(o.notes) == 'table' then
      for i, n in ipairs(o.notes) do if type(n) == 'string' then o.notes[i] = reqs[n] or n end end
    end
  end

  local function stageTable(st)
    if type(st) ~= 'table' then return end
    for _, o in ipairs(ids(st.objectives)) do objective(o) end
  end

  --- Data.translate hook: (moduleName, module table) -> nil, translates in place.
  function self.translate(name, mod)
    if name == 'quests_index' then
      for _, g in pairs(mod.groups or {}) do
        if type(g) == 'table' and type(g.name) == 'string' and not g.name_en then
          g.name_en = g.name
          g.name = quests[g.name] or g.name
          -- the installed game's own (translated) journal title wins, so every place shows the same name
          if self.liveTitle and not g.hidden and type(g.ids) == 'table' and g.ids[1] then
            local ok, t = pcall(self.liveTitle, g.ids[1])
            if ok and type(t) == 'string' and t:find('%S') and t ~= g.name_en then g.name = t end
          end
        end
      end
    elseif name:match('^quests%.') then
      for qid, Q in pairs(mod) do
        if type(Q) == 'table' then
          -- extra steps (data/it/extra.lua) go first, translated already
          local dr = drops[qid]
          if type(dr) == 'table' and not Q.__itDrop then
            Q.__itDrop = true
            for _, stage in ipairs(dr.stages or {}) do
              local st = Q.stages and Q.stages[stage]
              if st and type(st.objectives) == 'table' then
                for k = #st.objectives, 1, -1 do
                  if st.objectives[k].next == dr.next then table.remove(st.objectives, k) end
                end
              end
            end
          end
          local ex = extraSteps[qid]
          if type(ex) == 'table' and not Q.__itExtra then
            Q.__itExtra = true
            for stage, list in pairs(ex) do
              local st = (stage == 'start') and Q.start or (Q.stages and Q.stages[stage])
              if st and type(st.objectives) == 'table' then
                for k = #list, 1, -1 do
                  local o = {}
                  for kk, vv in pairs(list[k]) do o[kk] = vv end
                  o.__it = true
                  table.insert(st.objectives, 1, o)
                end
              end
            end
          end
          for _, st in pairs(Q.stages or {}) do stageTable(st) end
          stageTable(Q.start)
        end
      end
    elseif name == 'starts' then
      for qid, s in pairs(mod) do
        objective(s)
        if startHints[qid] and type(s) == 'table' then s.hint = startHints[qid] end
        if startExcludes[qid] and type(s) == 'table' then s.excludedBy = startExcludes[qid] end
        if X.startGivers and X.startGivers[qid] and type(s) == 'table' then s.giver = X.startGivers[qid] end
        local note = startNotes[qid]
        if note and type(s) == 'table' and not s.__itNote then
          s.__itNote = true
          s.hint = ((s.hint or ''):gsub('%s*$', '')) .. ' ' .. note
        end
      end
    elseif name == 'places' then
      for _, r in pairs(mod.regions or {}) do
        if type(r) == 'table' and type(r.name) == 'string' then r.name = regions[r.name] or r.name end
      end
    end
  end

  return self
end

--- Italian game detection from a few game settings of the installed game (month names and common buttons).
--- getGMST = function(name) -> value. Returns true when at least one matches the Italian text.
M.MARKERS = {
  { 'sMonthFrostfall', { 'Gelata' } },
  { 'sCancel', { 'Annulla' } },
  { 'sClose', { 'Chiudi' } },
  { 'sYes', { 'Sì', 'Si' } },
}
function M.isItalian(getGMST)
  for _, m in ipairs(M.MARKERS) do
    local ok, v = pcall(getGMST, m[1])
    if ok and type(v) == 'string' then
      for _, want in ipairs(m[2]) do if v == want then return true end end
    end
  end
  return false
end

return M
