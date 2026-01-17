local Element = require("LoveUI/components/element")

local Container = setmetatable({}, {__index = Element})
Container.__index = Container

function Container:new(settings, children)
    local instance = Element.new(self, settings)

    -- settings = settings or {} -- Commenting out till settings are required
    children = children or {}

    instance.children = children or {} -- Child elements in this container
    instance.parent = nil -- Set with the link_parent function

    -- For all child elements, link to this container
    -- Function returns the height of the child that can then be added to the container total height
    for _,child in ipairs(children) do
        if child.link_parent then
            local child_height = child:link_parent(instance)
            instance.total_height = instance.total_height + child_height
        end
    end

    instance.canvas = love.graphics.newCanvas(instance.width, instance.height)

    instance.canvas_dirty = true

    return instance
end

function Container:draw()

    -- Save graphics state
    love.graphics.push()
    self:draw_background()

    -- Set graphics to default
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setLineStyle("smooth")
    love.graphics.setLineWidth(1)

    -- If Canvas has changed, redraw
    if (self.canvas_dirty) then
        self:_redraw_canvas()
    end

    -- Restore Graphics State
    love.graphics.pop()

    love.graphics.draw(self.canvas, self.x, self.y)

    self:draw_border()
end

function Container:_redraw_canvas()
    local total_height = 0
    -- Store current canvas settings
    local previous_canvas = love.graphics.getCanvas()
    -- Set to the containers Canvas
    love.graphics.setCanvas({self.canvas, stencil=true})

    -- Set apply background if available
    -- if self.background_color then
    --     love.graphics.setColor(unpack(self.background_color)) -- Set Color for background
    --     love.graphics.rectangle("fill", 0, 0, self.width, self.height)
    -- end

    -- Draw all child elements
    for _, child in ipairs(self.children) do
        -- Update the X/Y position of the element for the draw list
        child:update_location({
            -- x = box_values / 2, -- box_values / 2
            y = total_height
        })

        -- Draw the Element
        if child.draw then
            child:draw()
        end

        -- Update the total height variable for the next element
        total_height = total_height + child.height
    end

    -- Restore Canvas to previous
    love.graphics.setCanvas(previous_canvas)

    -- Mark the Canvas as clean to prevent further redraws
    self.canvas_dirty = false
end

--- Loop through all elements in the container and return as a table
-- @param ignored_elements Table - Optional table of elements to ignore
-- @return Table - A Named value pair table of all fields in the container
function Container:grab_values(ignored_elements)
    ignored_elements = ignored_elements or {}
    local element_values = {}

    for _,element in ipairs(self.children) do
        -- Assign local value to keep track if element should be ignored
        local ignored = false

        -- Search table to see if this element should be ignored
        for _,ignored_element in ipairs(ignored_elements) do
            -- if found, set ignored to true
            if ignored_element == element.tag then ignored = true end
        end

        -- If the element should be not ignored then add it to the table
        if not ignored then
            table.insert(element_values, {
                label = element.id,
                value = element.value
            })
        end
    end

    return element_values
end

-- function Container:update(dt)
-- end

function Container:mousepressed(x, y, button, isTouch)
    if -- If MouseClick is in container
    x > self.x and
    x < self.x + self.width and
    y > self.y and
    y < self.y + self.height
    then
        -- Adjust X and Y values to account for container offsets
        x = x - self.x
        y = y - self.y
        for i = #self.children, 1, -1 do -- Reverse loop through children stopping when one returns true
            local child = self.children[i]
            if
                x > child.x and
                x <= child.x + child.width and
                y > child.y and
                y <= child.y + child.height
            then
                if child:mousepressed(x, y, button, isTouch) then return end
            end
        end
    end
end

function Container:keypressed(key, scancode, isrepeat)
    for _, element in ipairs(self.children) do
        if element.active then
            element:keypressed(key, scancode, isrepeat)
        end
    end
end

-- Add a child element to the container
-- Marks the canvas as dirty to force a redraw
-- @param child - Child element to be added to the container
-- @param index - Optional - Index at which to insert, if not specified append to end
-- @return boolean - returns true on complete
function Container:add_child(child, index)
    local insert_point = index or #self.children + 1
    if child.link_parent then child:link_parent(self) end
    table.insert(self.children, insert_point, child)
    self.canvas_dirty = true
    return true
end

-- Remove a child element from the container
-- Marks the canvas as dirty to force a redraw
-- @param index - Index at which to remove the child
-- @return boolean - returns true on complete
function Container:remove_child(index)
    table.remove(self.children, index)
    self.canvas_dirty = true
    return true
end

return Container