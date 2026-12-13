-- Space keys: how a game cell maps to the data's space key (pure Lua 5.1).
-- Lua's string.lower does not lowercase Cyrillic, so the data build ships `world.space_alias[<cell name as in the ESM>]`.
local U = require('scripts.wayfinder.logic.utf8x')

local S = {}

--- @param cell table with isExterior, name
function S.of(cell, world)
  if not cell then
    return nil
  end
  if cell.isExterior then
    return '@ext'
  end
  local name = cell.name or ''
  local alias = world and world.space_alias
  local a = alias and alias[name]
  if a then
    return a
  end
  return U.lower(name)
end

--- Is this key a space the data knows about?
function S.known(world, key)
  if key == '@ext' then
    return true
  end
  return world and world.spaces and world.spaces[key] ~= nil or false
end

--- Cyrillic text decoded with a single-byte Western code page shows up as UTF-8 "À-ÿ" runs (C3 80..C3 BF).
function S.looksLikeMojibake(name)
  if not name or U.hasCyrillic(name) then
    return false
  end
  -- Two separated accents are normal in French and German. Misdecoded
  -- Cyrillic instead forms long consecutive runs of high bytes.
  local runs = name:gsub('\195[\128-\191]', '\1')
  return runs:find('\1\1\1', 1, true) ~= nil
end

--- Encoding-mismatch heuristic for the interior the player is standing in.
-- @return nil when nothing is wrong, else 'mojibake' | 'locale'
function S.mismatch(cell, world, meta)
  if not cell or cell.isExterior then
    return nil
  end
  local name = cell.name or ''
  if name == '' then
    return nil
  end
  local key = S.of(cell, world)
  if S.known(world, key) then
    return nil
  end
  if S.looksLikeMojibake(name) then
    return 'mojibake'
  end
  if meta and meta.encoding == 'win1251' and not U.hasCyrillic(name) and world and world.space_alias then
    return 'locale'
  end
  return nil
end

return S
