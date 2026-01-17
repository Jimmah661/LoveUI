local Element = require("LoveUI/components/element")

local HR = setmetatable({}, {__index = Element})
HR.__index = HR

function HR:new(settings)
    local instance = Element.new(self, settings)

    local settings = settings or {}

    instance.color = settings.color or {0,0,0,1}

    return instance
end

-- Draws HR to parent canvas, if parent is not found draws to x/y coordinates
function HR:draw()
    love.graphics.setColor(unpack(self.color))
    love.graphics.print(self.value, self.x, self.y)
end

return HR