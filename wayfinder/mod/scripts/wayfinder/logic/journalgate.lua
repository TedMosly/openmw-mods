-- Stage conditions are shared by quest discovery and navigation.
return function(op, a, b)
  if op == '>=' then
    return a >= b
  elseif op == '>' then
    return a > b
  elseif op == '<=' then
    return a <= b
  elseif op == '<' then
    return a < b
  elseif op == '==' or op == '=' then
    return a == b
  elseif op == '~=' or op == '!=' then
    return a ~= b
  end
  return true
end
