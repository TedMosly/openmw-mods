-- TR_Factions.esp extends two existing journal groups. Replace their overlapping
-- vanilla steps as a unit, preserving the regular resolver and route planner.
local F = {}

local council = {
  { 'b7_aryonhort', 'aryon' },
  { 'b7_drathahort', 'dratha' },
  { 'b7_nelothhort', 'neloth' },
  { 'b7_theranahort', 'therana' },
  { 'b7_baladashort', 'baladas demnevanni' },
  { 'tr_b7_eldalehort', 'tr_m1_t_eldale' },
  { 'tr_b7_farunahort', 'tr_m1_t_faruna' },
  { 'tr_b7_mithrashort', 'tr_m1_t_mithras' },
  { 'tr_b7_rathrahort', 'tr_m1_t_rathra' },
  { 'tr_b7_vaerinhort', 'tr_m2_master_vaerin' },
  { 'tr_b7_dralhort', 'tr_m1_t_malvas_relvani' },
  { 'b7_gothrenhort', 'gothren' },
}

local tribes = {
  { 'b1_unifyurshilaku', 'sul-matuul', 50 },
  { 'b2_ahemmusasafe', 'sinnammu mirpal', 50 },
  { 'b3_zainabbride', 'kaushad', 50 },
  { 'b4_killwarlovers', 'manirai', 50 },
  { 'tr_m4_ish_nerevarine', 'tr_m4_mibdinahaz', 100 },
  { 'tr_m4_ob_ancestral_guidance', 'tr_m4_musa ashadallit', 100 },
}

-- CountTelvanniHortator runs on demand. Its global can lag the journal.
local function telvanni(stage, dead, stats, add)
  local pending, refused = {}, {}
  for _, pair in ipairs(council) do
    local id, npc = pair[1], pair[2]
    local n = stage(id)
    local counted = dead(npc)
      or (npc ~= 'gothren' and n >= 50)
      or (id == 'b7_baladashort' and stage('ht_baladasally') < 100)
      or (id == 'tr_b7_dralhort' and dead('tr_m1_t_rilvin_dral'))
    if not counted then
      if n == 31 or (npc == 'gothren' and n >= 50) then
        refused[#refused + 1] = npc
      else
        pending[#pending + 1] = npc
      end
    end
  end
  if (stats.votes or 0) >= 12 or #pending + #refused == 0 then
    for _, npc in ipairs({
      'aryon',
      'tr_m1_t_mithras',
      'tr_m1_t_faruna',
      'dratha',
      'neloth',
      'therana',
      'tr_m1_t_eldale',
      'tr_m1_t_rathra',
      'tr_m2_master_vaerin',
      'tr_m1_t_malvas_relvani',
    }) do
      if not dead(npc) then
        add('tr_council_return', npc)
        return
      end
    end
    if stage('ht_baladasally') >= 100 and not dead('baladas demnevanni') then
      add('tr_council_return', 'baladas demnevanni')
    else
      add('tr_council_check')
    end
    return
  end
  for _, npc in ipairs(pending) do
    add(npc == 'gothren' and 'tr_gothren' or 'tr_vote', npc)
  end
  for _, npc in ipairs(refused) do
    add('tr_refusal', nil, npc)
  end
end

-- All_Nerevarine and Danso Indules use the global, not four specific tribes.
local function trials(stage, dead, stats, add)
  local houses = stage('b8_all_hortator') >= 50
  if not houses then
    houses = true
    for _, pair in ipairs({
      { 'b5_redoranhort', 'athyn sarethi' },
      { 'b6_hlaaluhort', 'crassius curio' },
      { 'b7_telvannihort', 'aryon' },
    }) do
      if stage(pair[1]) < 50 then
        houses = false
        local npc = pair[2]
        if npc == 'aryon' and dead(npc) then
          npc = 'tr_m1_t_mithras'
        end
        if not dead(npc) then
          add('tr_house', npc)
        else
          add('tr_council_check')
        end
      end
    end
  end
  local missing, count = {}, 0
  for _, t in ipairs(tribes) do
    local n = stage(t[1])
    if n == t[3] or (t[3] == 50 and n > 50) then
      count = count + 1
    elseif n < t[3] then
      local npc = t[1] == 'b4_killwarlovers' and n >= 35 and 'han-ammu' or t[2]
      if not dead(npc) then
        missing[#missing + 1] = npc
      end
    end
  end
  count = stats.tribes or count
  if stage('b8_all_nerevarine') < 50 and count < 4 then
    for _, npc in ipairs(missing) do
      add('tr_tribe', npc, nil, count)
    end
    if count + #missing < 4 then
      add('tr_tribe_check')
    end
  elseif houses then
    add('tr_danso', 'danso indules')
  end
end

function F.resolve(data, group, ctx, tr)
  if group.unstarted or group.finished or not ctx.stageOf then
    return
  end
  local gid = group.id
  local function stage(id)
    return ctx.stageOf(id) or 0
  end
  if gid == 'tr_m3_oe_wherehorsegone' and group.unobtainable then
    return group.started[1], { { action = 'note', hint = tr('tr_horse_removed') } }
  end
  if gid ~= 'telvanni_hortator' and gid ~= 'hortator_and_nerevarine' then
    return
  end
  if ctx.factions == false or not (data and data.groupOf and data:groupOf('tr_b7_mithrashort')) then
    return
  end
  local out = {}
  local function dead(id)
    return ctx.dead and (ctx.dead(id) or 0) > 0
  end
  local function add(key, target, name, count)
    local actor = name or target
    out[#out + 1] = {
      action = target and 'talk' or 'note',
      targets = target and { target } or {},
      hint = tr(key, { name = actor and data:name(actor), count = count }),
      confidence = 2,
      stepKey = key .. ':' .. (actor or ''),
    }
  end
  if gid == 'telvanni_hortator' then
    if stage('b7_telvannihort') < 50 then
      telvanni(stage, dead, ctx.factions or {}, add)
    end
    return group.started[1], out
  elseif stage('b8_meetvivec') == 1 then
    trials(stage, dead, ctx.factions or {}, add)
    return 'b8_meetvivec', out
  end
end

return F
