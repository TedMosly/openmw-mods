return {
  ms_fargothring = {
    stages = {
      [10] = {
        finished = false,
        objectives = {
          {
            next = 100,
            action = 'talk',
            targets = { 'fargoth' },
            space = false,
            topic = 'ring',
            choice = 'Give him the ring',
            any = false,
            requires = { { type = 'item', id = 'ring_keley', count = 1 } },
            hint = 'Give the Engraved Ring of Healing to Fargoth.',
            confidence = 3,
          },
        },
      },
      [100] = { finished = true, objectives = {} },
    },
    start = {
      finished = false,
      objectives = {
        {
          next = 10,
          action = 'talk',
          targets = { 'fargoth' },
          space = false,
          topic = 'background',
          choice = false,
          any = false,
          requires = {},
          hint = 'Talk to Fargoth in Seyda Neen.',
          confidence = 2,
        },
      },
    },
  },
}
