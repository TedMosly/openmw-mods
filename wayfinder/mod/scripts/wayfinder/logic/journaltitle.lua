-- TR RU 26.11.19 (2026-11-22) still has two English titles across six records.
-- Translate those labels in Wayfinder only. A later translation always wins.
local U = require('scripts.wayfinder.logic.utf8x')
local M = {}

function M.resolve(records, id, locale)
  local record = records[id]
  local title = record and record.questName
  if locale ~= 'ru' or not title then
    return title
  end
  local label
  if id == 'tr_m4_tj_heartthief' and title == 'The Heart Thief of Tur Julan' then
    label = 'Похититель сердец из Тур Джулана'
  elseif id:match('^tr_m3_kz_ias[abcd]?$') and title == 'The Hall of the Dwemer King' then
    label = 'Зал двемерского короля'
  else
    return title
  end
  -- A Russian base game may still have an English mainland installed.
  local probe = records.tr_m3_oe_breadcrumbtrailjournal
  if probe and U.hasCyrillic(probe.questName or '') then
    return label
  end
  return title
end

return M
