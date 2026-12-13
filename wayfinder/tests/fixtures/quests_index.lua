return {
  groups = {
    ms_fargothring = {
      name = "Fargoth's Ring",
      ids = { 'ms_fargothring' },
      file = 'ms_fargothring',
      hidden = false,
    },
    a1_1_findspymaster = {
      name = 'Report to Caius Cosades',
      ids = { 'a1_1_findspymaster', 'a1_2_antabolisinformant' },
      file = 'a1_findspymaster',
      hidden = false,
    },
    hidden_thing = { name = '', ids = { 'hidden_thing' }, file = 'hidden_thing', hidden = true },
  },
  quest_group = {
    ms_fargothring = 'ms_fargothring',
    a1_1_findspymaster = 'a1_1_findspymaster',
    a1_2_antabolisinformant = 'a1_1_findspymaster',
    hidden_thing = 'hidden_thing',
  },
}
