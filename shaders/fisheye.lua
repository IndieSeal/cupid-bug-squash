-- Original from: https://gist.github.com/Volcanoscar/29252b26cd6022a3d219b0dfc74924b3
-- I'm not knowledgeful of shaders, so I asked AI to help me make the shader cover the whole screen

return function(moonshine)
  local shader = love.graphics.newShader[[
    extern number aperture;
    extern number zoom;
    const float PI = 3.1415926535;
    const float INV_SQRT2 = 0.70710678118;

    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
      float apertureHalf = 0.5 * aperture * (PI / 180.0);
      float maxFactor = sin(apertureHalf);

      // Map texture_coords to [-1, 1] and normalize corners to radius 1.0
      vec2 xy = (2.0 * texture_coords.xy - 1.0) * INV_SQRT2;
      float d = length(xy * maxFactor);

      // Clamp d to prevent sqrt(negative) NaN issues
      d = min(d, 0.9999);

      float z = sqrt(1.0 - d * d);
      float r = atan(d, z) / apertureHalf;
      float phi = atan(xy.y, xy.x);

      // Apply zoom so the warped image fills the entire screen
      vec2 uv = vec2(r * cos(phi), r * sin(phi)) * zoom + 0.5;

      vec4 c = Texel(texture, uv);
      return c * color;
    }
  ]]

  local setters = {}
  setters.aperture = function(v)
    shader:send("aperture", math.max(1.0, math.min(179.9, tonumber(v) or 178.0)))
  end
  setters.zoom = function(v)
    shader:send("zoom", tonumber(v) or 0.7)
  end

  local defaults = {
    aperture = 178.0,
    zoom = 0.95
  }

  return moonshine.Effect{
    name = "fisheye",
    shader = shader,
    setters = setters,
    defaults = defaults
  }
end
