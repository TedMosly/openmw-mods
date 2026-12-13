-- Scenario M: encoding mismatch warning capture.
return {
  steps = {
    {
      at = 2.2,
      name = 'shot',
      run = function(c)
        c.log('SHOT m01_encoding_warning_a')
      end,
    },
    {
      at = 4.2,
      name = 'shot',
      run = function(c)
        c.log('SHOT m02_encoding_warning_b')
      end,
    },
    {
      at = 6,
      name = 'end',
      run = function(c)
        c.log('scenario M complete')
      end,
    },
  },
}
