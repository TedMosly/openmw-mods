-- Small UTF-8 helpers (pure Lua 5.1; the OpenMW Lua sandbox has no utf8 library guarantee for Cyrillic case mapping).
-- Only 1-4 byte well-formed sequences are treated as characters; stray bytes count as one character each.
local U = {}

--- Byte length of the UTF-8 sequence that starts with byte `b`.
local function seqLen(b)
  if b < 0x80 then
    return 1
  elseif b >= 0xF0 then
    return 4
  elseif b >= 0xE0 then
    return 3
  elseif b >= 0xC0 then
    return 2
  end
  return 1
end

--- Array of characters (strings).
function U.chars(s)
  local out, i, n = {}, 1, #s
  while i <= n do
    local l = seqLen(s:byte(i))
    out[#out + 1] = s:sub(i, i + l - 1)
    i = i + l
  end
  return out
end

function U.len(s)
  local c, i, n = 0, 1, #s
  while i <= n do
    i = i + seqLen(s:byte(i))
    c = c + 1
  end
  return c
end

--- Substring by character positions (1-based, inclusive; negative counts from the end).
function U.sub(s, a, b)
  local cs = U.chars(s)
  local n = #cs
  a = a or 1
  b = b or n
  if a < 0 then
    a = n + a + 1
  end
  if b < 0 then
    b = n + b + 1
  end
  if a < 1 then
    a = 1
  end
  if b > n then
    b = n
  end
  if a > b then
    return ''
  end
  return table.concat(cs, '', a, b)
end

local function codepoint(ch)
  local b = { ch:byte(1, -1) }
  if #b == 1 then
    return b[1]
  end
  if #b == 2 then
    return (b[1] - 0xC0) * 64 + (b[2] - 0x80)
  end
  if #b == 3 then
    return (b[1] - 0xE0) * 4096 + (b[2] - 0x80) * 64 + (b[3] - 0x80)
  end
  return nil
end
local function encode(cp)
  if cp < 0x80 then
    return string.char(cp)
  end
  if cp < 0x800 then
    return string.char(0xC0 + math.floor(cp / 64), 0x80 + cp % 64)
  end
  return string.char(0xE0 + math.floor(cp / 4096), 0x80 + math.floor(cp / 64) % 64, 0x80 + cp % 64)
end
U.codepoint, U.encode = codepoint, encode

local extraLower = { [0x152] = 0x153, [0x178] = 0xFF, [0x1E9E] = 0xDF }
local extraUpper = { [0x153] = 0x152, [0xFF] = 0x178 }
local function lowerCp(cp)
  if cp >= 0x41 and cp <= 0x5A then
    return cp + 32
  end
  if cp >= 0x410 and cp <= 0x42F then
    return cp + 32
  end -- А-Я
  if cp >= 0x400 and cp <= 0x40F then
    return cp + 80
  end -- Ѐ-Џ (Ё = 0x401)
  if cp >= 0xC0 and cp <= 0xDE and cp ~= 0xD7 then
    return cp + 32
  end -- Latin-1 capitals
  return extraLower[cp] or cp
end
local function upperCp(cp)
  if cp >= 0x61 and cp <= 0x7A then
    return cp - 32
  end
  if cp >= 0x430 and cp <= 0x44F then
    return cp - 32
  end
  if cp >= 0x450 and cp <= 0x45F then
    return cp - 80
  end
  if cp >= 0xE0 and cp <= 0xFE and cp ~= 0xF7 then
    return cp - 32
  end
  return extraUpper[cp] or cp
end

local function mapCase(s, f)
  if not s:find('[\128-\255]') then
    return nil
  end
  local out = {}
  for i, ch in ipairs(U.chars(s)) do
    local cp = #ch > 1 and codepoint(ch) or nil
    out[i] = cp and encode(f(cp)) or ch
  end
  return table.concat(out)
end

--- Map ASCII as well as accented and Cyrillic letters in mixed strings.
function U.lower(s)
  local mapped = mapCase(s, lowerCp)
  return (mapped or s):lower()
end

function U.upper(s)
  local mapped = mapCase(s, upperCp)
  return (mapped or s):upper()
end

--- True when the string contains Cyrillic characters.
function U.hasCyrillic(s)
  return s:find('\208[\128-\191]') ~= nil or s:find('\209[\128-\191]') ~= nil
end

--- Does `s` contain `q` ignoring case (plain substring)?
local lowerMemo = {}
--- U.lower with a memo (for sort comparators; names repeat a lot).
function U.lowerMemo(s)
  local r = lowerMemo[s]
  if not r then
    r = U.lower(s)
    lowerMemo[s] = r
  end
  return r
end

-- Fold only for search. Keep record keys, displayed names and topics intact.
local folds = { ['ё'] = 'е', ['œ'] = 'oe', ['æ'] = 'ae', ['ß'] = 'ss', ['’'] = "'" }
for letter, variants in pairs({
  a = 'àáâä',
  c = 'ç',
  e = 'èéêë',
  i = 'ìíîï',
  o = 'òóôö',
  u = 'ùúûü',
  y = 'ÿ',
}) do
  for _, ch in ipairs(U.chars(variants)) do
    folds[ch] = letter
  end
end
local function searchKey(s)
  return (U.lower(s):gsub('[\194-\244][\128-\191]*', folds))
end

function U.contains(s, q)
  return searchKey(s):find(searchKey(q), 1, true) ~= nil
end

return U
