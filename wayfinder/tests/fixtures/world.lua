-- tiny hand-written world: exterior with a door node into Fargoth's hut
return {
  version = 1,
  spaces = {
    ['@ext'] = { name = 'Vvardenfell' },
    ["seyda neen, fargoth's hut"] = { name = "Seyda Neen, Fargoth's Hut" },
  },
  node_space = { '@ext', "seyda neen, fargoth's hut" },
  node_x = { -11200, 0 },
  node_y = { -70400, 0 },
  node_z = { 100, 0 },
  node_kind = { 'door', 'door' },
  node_ref = { 'in_hut_door', 'in_hut_door' },
  node_label = { "Fargoth's Hut", 'Exit' },
  edges = { { 2, 10, 'door' }, { 1, 10, 'door' } },
  node_lock = {},
  walk = { {}, {} },
  space_nodes = { ['@ext'] = { 1 }, ["seyda neen, fargoth's hut"] = { 2 } },
  divine = {},
  almsivi = {},
}
