-- Quest categories for the quest list (pure Lua 5.1). Derived only from signals that are reliable in the data:
-- a "Faction: " prefix of the group name first, then the journal id prefix.
local U = require('scripts.wayfinder.logic.utf8x')
local M = {}

--- Ordered list; `key` doubles as the l10n key suffix ("cat_<key>").
M.ORDER = {
  'main',
  'tribunal',
  'bloodmoon',
  'mainland',
  'houses',
  'fighters',
  'mages',
  'thieves',
  'temple',
  'cult',
  'legion',
  'moragtong',
  'company',
  'daedric',
  'vampire',
  'misc',
  'journal',
}
M.RANK = {}
for i, k in ipairs(M.ORDER) do
  M.RANK[k] = i
end

local NAME_PREFIX = {
  ['house redoran'] = 'houses',
  ['house hlaalu'] = 'houses',
  ['house telvanni'] = 'houses',
  ['fighters guild'] = 'fighters',
  ['mages guild'] = 'mages',
  ['thieves guild'] = 'thieves',
  ['temple'] = 'temple',
  ['imperial cult'] = 'cult',
  ['imperial legion'] = 'legion',
  ['morag tong'] = 'moragtong',
  ['east empire company'] = 'company',
  ['haus redoran'] = 'houses',
  ['haus hlaalu'] = 'houses',
  ['haus telvanni'] = 'houses',
  ['kriegergilde'] = 'fighters',
  ['magiergilde'] = 'mages',
  ['diebesgilde'] = 'thieves',
  ['tempel'] = 'temple',
  ['kaiserlicher kult'] = 'cult',
  ['kaiserliche legion'] = 'legion',
  ['ost-kaiserliche händlergilde'] = 'company',
  ['maison rédoran'] = 'houses',
  ['maison hlaalu'] = 'houses',
  ['maison telvanni'] = 'houses',
  ['guilde des guerriers'] = 'fighters',
  ['guilde des mages'] = 'mages',
  ['guilde des voleurs'] = 'thieves',
  ['culte impérial'] = 'cult',
  ['légion impériale'] = 'legion',
  ["compagnie de l'empire oriental"] = 'company',
  -- Russian localisation (names as shown by the official translation; ids stay the primary signal)
  ['гильдия бойцов'] = 'fighters',
  ['гильдия магов'] = 'mages',
  ['гильдия воров'] = 'thieves',
  ['храм'] = 'temple',
  ['имперский культ'] = 'cult',
  ['имперский легион'] = 'legion',
  ['морак тонг'] = 'moragtong',
  ['мораг тонг'] = 'moragtong',
  ['ост-эмпайрская компания'] = 'company',
  ['дом редоран'] = 'houses',
  ['дом хлаалу'] = 'houses',
  ['дом телванни'] = 'houses',
}

local ID_OVERRIDE = { mt_db_contact = 'mages', mt_writbemis = 'mages' }

local ID_PREFIX = {
  { '^[abc]%d', 'main' },
  { '^cx_', 'main' },
  { '_nerevarine$', 'main' },
  { 'hortator', 'main' },
  { '^tr_', 'tribunal' },
  { '^tr%d', 'tribunal' },
  { '^bm_', 'bloodmoon' },
  { '^hr_', 'houses' },
  { '^hh_', 'houses' },
  { '^ht_', 'houses' },
  { '^house_', 'houses' },
  { '^redoran_', 'houses' },
  { '^fg_', 'fighters' },
  { '^mg_', 'mages' },
  { '^tg_', 'thieves' },
  { '^tt_', 'temple' },
  { '^temple_', 'temple' },
  { '^imperial_cult', 'cult' },
  { '^ic%d', 'cult' },
  { '^ic_', 'cult' },
  { '^il_', 'legion' },
  { '^mt_', 'moragtong' },
  { '^co_', 'company' },
  { '^east_empire', 'company' },
  { '^da_', 'daedric' },
  { '^va_', 'vampire' },
}

--- Drop a leading "<category>: " from a group name when the list already shows that category as its header.
-- `catLabel` is the category header text in the active language; the data prefix (any language) is matched via NAME_PREFIX
-- and via the header text itself. Returns the (possibly unchanged) name.
function M.stripPrefix(name, catKey, catLabel)
  local prefix, rest = (name or ''):match('^([^:]+):%s*(.+)$')
  if not prefix then
    return name
  end
  local p = U.lower(prefix):gsub('%s+$', '')
  if (NAME_PREFIX[p] and NAME_PREFIX[p] == catKey) or (catLabel and p == U.lower(catLabel)) then
    return rest
  end
  return name
end

--- Category of a group. Language independent: decided by the journal id only (names differ per game language).
-- `ID_OVERRIDE` holds the groups whose id prefix alone would misfile them (e.g. "mt_" ids that belong to another faction).
function M.classify(gid)
  gid = (gid or ''):lower()
  if ID_OVERRIDE[gid] then
    return ID_OVERRIDE[gid]
  end
  if gid:find('hortator', 1, true) or gid:find('_nerevarine$') then
    return 'main'
  end
  for _, e in ipairs(ID_PREFIX) do
    if gid:find(e[1]) then
      return e[2]
    end
  end
  return 'misc'
end

-- TR_ is used by both Tribunal and Tamriel Rebuilt. Only indexed groups
-- have reliable category metadata. Avoid guessing a plugin from its ID.
function M.forGroup(g)
  if g.journalOnly then
    return 'journal'
  end
  if g.mainland then
    return 'mainland'
  end
  return M.classify(g.id)
end

return M
