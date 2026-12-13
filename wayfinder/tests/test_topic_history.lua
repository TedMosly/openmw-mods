local H = dofile('tests/helper.lua')
local Topics = require('scripts.wayfinder.logic.topics')
local id = '107193086989225800'
local records = {}
for i, name in ipairs({ 'Drulene Falen', 'Requirements', 'Advancement' }) do
  records[i] = { id = name:lower(), name = name, infos = { { id = id } } }
end
records[4] = { id = 'verità', name = 'Verità', infos = { { id = '99' } } }
local history = { [1] = true, requirements = {} }
local t = Topics.new(function()
  return records
end, function()
  return history
end)
H.eq(t:lookup(id, 'Drulene Falen').id, 'drulene falen', 'INFO is scoped to a dialogue')
H.eq(t:lookup(id, 'unmatched'), nil, 'ambiguous translated topic is unknown')
H.eq(t:lookup('99', 'Truth').name, 'Verità', 'unique localized INFO')
H.eq(t:discussed(id, 'Requirements'), true, 'previous discussion')
H.eq(t:discussed(id, 'Drulene Falen'), false, 'no discussion, despite duplicate ID')
H.eq(t:discussed('missing'), nil, 'missing INFO')
history = {}
H.eq(t:discussed(id, 'Requirements'), nil, 'empty journal')
history = nil
H.eq(t:discussed(id, 'Requirements'), nil, 'unsupported API')
H.done('test_topic_history')
