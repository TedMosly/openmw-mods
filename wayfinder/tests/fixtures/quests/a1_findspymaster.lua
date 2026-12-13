return {
  a1_1_findspymaster = {
    stages = {
      [5] = {
        finished = false,
        objectives = {
          {
            next = 10,
            action = 'goto',
            targets = {},
            space = "balmora, caius cosades' house",
            pos = { 100, 200, 0 },
            any = false,
            requires = {},
            hint = 'Find Caius Cosades in Balmora.',
            confidence = 2,
          },
          {
            next = 10,
            action = 'talk',
            targets = { 'caius cosades' },
            any = false,
            requires = {},
            hint = 'Talk to Caius.',
            confidence = 1,
          },
        },
      },
      [10] = { finished = true, objectives = {} },
    },
    start = {
      finished = false,
      objectives = {
        {
          next = 5,
          action = 'talk',
          targets = { 'caius cosades' },
          any = false,
          requires = {},
          hint = 'Talk to Caius.',
          confidence = 2,
        },
      },
    },
  },
  a1_2_antabolisinformant = {
    stages = {
      [0] = {
        finished = false,
        objectives = {
          {
            next = 10,
            action = 'talk',
            targets = { 'guard', 'guard2' },
            any = true,
            requires = { { type = 'journal', id = 'a1_1_findspymaster', op = '>=', value = 10 } },
            hint = 'Ask the guards.',
            confidence = 1,
          },
        },
      },
      [10] = {
        finished = false,
        objectives = {
          {
            next = 20,
            action = 'kill',
            targets = { 'antabolis' },
            any = false,
            requires = {},
            hint = 'Kill Antabolis.',
            confidence = 2,
          },
        },
      },
      [20] = { finished = true, objectives = {} },
    },
  },
}
