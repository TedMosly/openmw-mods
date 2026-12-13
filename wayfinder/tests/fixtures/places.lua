return {
  regions = {
    ['r:ascadian isles region'] = { name = 'Ascadian Isles' },
    ['r:west gash region'] = { name = 'West Gash' },
  },
  areas = {
    ['a:seyda neen'] = { name = 'Seyda Neen', region = 'r:ascadian isles region' },
    ['r:ascadian isles region'] = { name = 'Ascadian Isles', region = 'r:ascadian isles region', wild = true },
    ['a:balmora'] = { name = 'Balmora', region = 'r:west gash region' },
    ['a:aaa town'] = { name = 'Aaa Town', region = 'r:west gash region' },
    ['r:west gash region'] = { name = 'West Gash', region = 'r:west gash region', wild = true },
    ['a:mournhold'] = { name = 'Mournhold', region = false },
  },
  space_area = {
    ["seyda neen, fargoth's hut"] = 'a:seyda neen',
    ["balmora, caius cosades' house"] = 'a:balmora',
    ['mournhold, temple'] = 'a:mournhold',
  },
  cell_area = {
    ['-2,-9'] = 'a:seyda neen',
    ['-3,-9'] = 'r:ascadian isles region',
    ['0,0'] = 'a:balmora',
    ['0,1'] = 'r:west gash region',
  },
}
