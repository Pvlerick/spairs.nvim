local queue = {}

local status = { first = 0, last = -1 }

function queue.empty()
  return status.first == status.last
end

function queue.push(value)
  local last = status.last + 1
  status.last = last
  queue[last] = value
end

function queue.pop()
  local first = status.first
  if first > status.last then error("list is empty") end
  local value = queue[first]
  queue[first] = nil
  status.first = first + 1
  return value
end

return queue
