local unimath = {}

function unimath.lerp(a, b, t)
  return a + (b - a) * t
end

function unimath.clampedLerp(a, b, t)
  t = math.max(0, math.min(1, t))
  return unimath.lerp(a, b, t)
end

return unimath
