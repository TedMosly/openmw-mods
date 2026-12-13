-- Scenario N: what does cell.name return? Log name + resolved space key in several interiors.
local L = require('scripts.wayfinder.dbg_lib')
local Space = require('scripts.wayfinder.logic.space')
local cells = {
  'seyda neen, census and excise office',
  "balmora, caius cosades' house",
  'mournhold, royal palace: courtyard',
  'fort frostmoth, general quarters',
}
local steps = {}
local function probe(c, want)
  local cell = c.self.cell
  local world = c.world
  local alias = world.space_alias and world.space_alias[cell.name]
  c.log(
    string.format(
      'CELLNAME want="%s" cell.name="%s" isExterior=%s alias=%s key="%s" known=%s',
      want,
      tostring(cell.name),
      tostring(cell.isExterior),
      tostring(alias),
      tostring(Space.of(cell, world)),
      tostring(Space.known(world, Space.of(cell, world)))
    )
  )
  c.log('CELLNAME displayName="' .. tostring(cell.displayName) .. '" id="' .. tostring(cell.id) .. '"')
end
for i, name in ipairs(cells) do
  local t = 3 + (i - 1) * 7
  steps[#steps + 1] = {
    at = t,
    name = 'tp ' .. name,
    run = function(c)
      local w = c.world
      for n = 1, #w.node_x do
        if w.node_space[n] == name then
          L.teleport(c, name, w.node_x[n], w.node_y[n], w.node_z[n], 0)
          return
        end
      end
      c.log('no node in ' .. name)
    end,
  }
  steps[#steps + 1] = {
    at = t + 5,
    name = 'probe',
    run = function(c)
      probe(c, name)
    end,
  }
end
steps[#steps + 1] = {
  at = 33,
  name = 'end',
  run = function(c)
    c.log('scenario N complete')
  end,
}
return { steps = steps }
