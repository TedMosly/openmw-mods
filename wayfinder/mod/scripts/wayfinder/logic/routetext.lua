-- Localised route lines built from route steps (pure Lua 5.1). Replaces Router.describe for display; the router API is untouched.
-- Nominative-only patterns (no declension), data names arrive in the active game language.

local M = {}

local SERVICE_KEYS =
  { strider = 'svc_strider', boat = 'svc_boat', gondola = 'svc_gondola', guild = 'svc_guild' }

local function edgeIndex(world, step)
  local e = world and world.edges and step.node and world.edges[step.node]
  if type(e) ~= 'table' or not step.to_node then
    return nil
  end
  local k = 0
  for i = 1, #e, 3 do
    k = k + 1
    if e[i] == step.to_node then
      return k
    end
  end
  return nil
end

--- English-data fallback: service id from the edge label.
local function serviceFromLabel(label)
  local l = (label or ''):lower()
  if l:find('silt strider', 1, true) then
    return 'strider'
  end
  if l:find('boat', 1, true) then
    return 'boat'
  end
  if l:find('gondola', 1, true) then
    return 'gondola'
  end
  if l:find('guild', 1, true) then
    return 'guild'
  end
  return nil
end

--- Display name of the destination of a travel step.
local function destOf(world, step, k)
  local nm = k
    and world
    and world.edge_to_name
    and world.edge_to_name[step.node]
    and world.edge_to_name[step.node][k]
  if type(nm) == 'string' and nm ~= '' then
    return nm
  end
  local label = step.label or ''
  local d = label:match('^%a[%a ]* to (.+)$') -- "Gondola to Vivec, Arena"
  return d or label
end

local function npcOf(label)
  return label and label:match('%((.-)%)%s*$')
end

---@param ctx {world: table?, names: table<string, string>?, tr: fun(key: string, args?: table): string}
function M.describe(route, ctx)
  local out = {}
  if not route then
    return out
  end
  local tr, world, names = ctx.tr, ctx.world, ctx.names
  for _, s in ipairs(route.steps or {}) do
    local txt
    if s.kind == 'door' then
      local dest = s.label or tr('rt_door_unknown')
      local key = s.to_space == '@ext' and 'rt_door_leave' or 'rt_door_enter'
      -- In Tel Mothrivra the prison transfer is a scripted chest.
      if s.ref == 'tr_m2_mothrivra_mimic' then
        key = 'rt_chest_enter'
      end
      txt = tr(key, { dest = dest })
      if s.lock then
        local extra = tr('rt_locked', { level = s.lock.level or 0 })
        -- the key only by its name: a record id says nothing to the player
        local keyName = s.lock.key and names and names[s.lock.key]
        if keyName then
          extra = extra .. ', ' .. tr('rt_key', { key = keyName })
        end
        txt = txt .. ' (' .. extra .. ')'
      end
    elseif s.kind == 'travel' then
      local k = edgeIndex(world, s)
      local svc = world and world.node_service and s.node and world.node_service[s.node]
      if not svc then
        svc = serviceFromLabel(s.label)
      end
      local service = svc and SERVICE_KEYS[svc] and tr(SERVICE_KEYS[svc]) or tr('svc_travel')
      local dest = destOf(world, s, k)
      local who = npcOf(s.node_label)
      if dest and dest ~= '' then
        txt = tr(who and 'rt_travel_who' or 'rt_travel', { service = service, dest = dest, npc = who })
      else
        txt = tr('rt_travel_plain', { service = service })
      end
    elseif s.kind == 'teleport' then
      txt = s.label and tr('rt_teleport', { label = s.label }) or tr('rt_teleport_default')
      local needName = s.requires and names and names[s.requires]
      if needName then
        txt = txt .. ' (' .. tr('rt_needs', { item = needName }) .. ')'
      end
    else
      -- no name (an invisible marker such as a script trigger): the generic line, never the record id
      local nm = s.id ~= nil and names and names[s.id] or nil
      if s.target then
        txt = nm and tr('rt_target', { name = nm }) or tr('rt_target_default')
      else
        txt = s.label and tr('rt_walk', { label = s.label }) or tr('rt_walk_default')
      end
    end
    out[#out + 1] = txt
  end
  return out
end

return M
