--- Base Element Class
-- Extended to create all other classes
local Element = {}
Element.__index = Element

Element.tag = "Element"

function Element:new(settings)
    local instance = setmetatable({}, self)

    settings = settings or {}

    instance.x = settings.x or 0
    instance.y = settings.y or 0
    instance.width = settings.width or 0
    instance.height = settings.height or 0

     -- Needs to update on creation to take into account line_heights of text, paddings and margins
    instance.total_height = 0

    instance.margin = settings.margin or 0
    instance.padding = settings.padding or 0

    instance.font_size = settings.font_size or nil

    instance.parent = nil

    instance.id = settings.id or "Element"
    instance.value = settings.value or nil

    instance.border = {
        width = settings.border_width or 0,
        color = settings.border_color or {0, 0, 0, 1},
        radius = settings.border_radius or 0
    }

    instance.background_color = settings.background_color or nil

    return instance
end

function Element:draw()
    local box_values = self.padding + self.margin + self.border.width

    self:draw_background()

    self:draw_border()

    love.graphics.setColor(0,0,0,1)

    -- Draw button Text
    love.graphics.draw(self.text_object, self.x + box_values, self.y + box_values)
end

--- Generic mousepressed handler
-- Handles Mouse press on any element that doesn't have an explicitly defined mousepressed function
-- @return Returns True to indicate element was pressed
function Element:mousepressed()
    return true
end

--- Link Element to parent container
-- @param parent Parent Container object to be linked to.
-- @return self.total_height The Height of the element, used for layout with nested containers
function Element:link_parent(parent)
    self.parent = parent

    local parent_box_values = parent.margin * 2 + parent.padding * 2 + parent.border.width *2

    self.x = parent_box_values / 2
    self.y = parent_box_values / 2
    self.width = parent.width - parent_box_values

    return self.height
end

--- Update the X and Y coordinate position of the element
-- @param coordinate_table Table containing 2 values, x and y
-- @return nothing
function Element:update_location(coordinate_table)
    self.x,self.y = coordinate_table.x or self.x, coordinate_table.y or self.y
end

-- Update the Width and Height values of the element
-- @param width Integer - New width of the element
-- @param height Integer - New height of the element
-- @return nothing
function Element:update_dimensions(dimension_table)
    -- Update the dimensions to account for width of container
    self.width, self.height = dimension_table.width or self.width, dimension_table.height or self.height
end

function Element:calculate_total_height(extra_objects)
    extra_objects = extra_objects or {}
    local content_height = 0
    local box_values = self.margin * 2 + self.padding * 2 + self.border.width *2
    -- total_height = total_height +  (self.padding * 2) + (self.margin * 2) + (self.border.width * 2)
    for _,eo in ipairs(extra_objects) do
        content_height = content_height + eo:getHeight()
    end
    return content_height + box_values
end

function Element:draw_background()
    if self.background_color then
        love.graphics.setColor(unpack(self.background_color))
        love.graphics.rectangle(
            "fill",
            self.x + self.margin,
            self.y + self.margin,
            self.width - self.margin * 2,
            self.height - self.margin * 2
        )
    end
end

function Element:draw_border()
     if self.border.width > 0 then
        -- Draw Border
        love.graphics.setLineWidth(self.border.width)
        love.graphics.setColor(unpack(self.border.color))
        love.graphics.rectangle(
            "line",
            self.x + self.margin,
            self.y + self.margin,
            self.width - self.margin * 2,
            self.height - self.margin * 2
        )
    end
end



return Element