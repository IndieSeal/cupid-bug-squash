local unimath = {}

function unimath.lerp(a, b, t)
  return a + (b - a) * t
end

function unimath.clampedLerp(a, b, t)
  t = math.max(0, math.min(1, t))
  return unimath.lerp(a, b, t)
end

function unimath.normalize(x, y)
  local length = math.sqrt(x*x + y*y)
  if length > 0 then return x/length, y/length end

  return 0, 0
end

return unimath
