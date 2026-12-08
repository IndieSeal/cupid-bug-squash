local cupid = require("cupid")

local util = {}

function util.overlaps(areaList, area, func)
  for i = #areaList, 1, -1 do
    local element = areaList[i]

    if cupid.overlaps(area, element) then func(element, i) end
  end
end

return util
