local Element = require("LoveUI/components/element")

local Button = setmetatable({}, {__index = Element})
Button.__index = Button

Button.tag = "Button"

local _generate_font = function(font_location, font_size)
    if font_location and font_size then
        local new_font = love.graphics.newFont(font_location, font_size)

        return new_font
    else
        print("Error - Could not generate font")
        return love.graphics.getFont()
    end
end

function Button:new(settings)
    local instance = Element.new(self, settings)

    settings = settings or {}

    instance.border.width = settings.border_width or 1

    -- If a font object is supplied then use that
    if settings.font_object then
        instance.font = settings.font_object
    -- If no font object is supplied and a font location has been supplied create a new font object
    elseif settings.font_location then
        instance.font = _generate_font(settings.font_location, settings.font_size)
    -- If no font object or font location have been supplied then use the current font
    else
        instance.font = love.graphics.getFont()
    end

    -- Create a text object using the set font and the supplied value
    -- If no value is supplied then set text to "Placeholder"
    instance.text_object = love.graphics.newText(instance.font, settings.value or "Placeholder")

    instance.action = settings.action or nil

    instance.height = instance:calculate_total_height({instance.text_object})

    return instance
end

-- Draws Button to parent canvas, if parent is not found draws to x/y coordinates
-- function Button:draw()
--     local box_values = self.padding + self.margin + self.border.width

--     -- Draw Border
--     love.graphics.setColor(unpack(self.border.color))
--     love.graphics.rectangle(
--         "line",
--         self.x + self.margin,
--         self.y + self.margin,
--         self.width - self.margin * 2,
--         self.height - self.margin * 2
--     )

--     love.graphics.setColor(0,0,0,1)

--     -- Draw button Text
--     love.graphics.draw(self.text_object, self.x + box_values, self.y + box_values)
-- end

--- Trigger action assigned to button
-- @return Returns true value to indicate item was pressed
function Button:mousepressed()
    if self.action then self:action() end
    return true
end

return Button