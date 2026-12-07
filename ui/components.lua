local M = {}

function M.rect(parent, x, y, w, h, radius, color)
    local object = display.newRoundedRect(parent, x, y, w, h, radius)
    object:setFillColor(unpack(color))
    return object
end

function M.text(parent, label, x, y, size, color, width)
    local options = {
        parent = parent, text = label, x = x, y = y,
        font = native.systemFont, fontSize = size, align = "center"
    }
    if width then options.width = width end
    local object = display.newText(options)
    object:setFillColor(unpack(color or {0.20, 0.15, 0.28}))
    return object
end

function M.button(parent, label, x, y, w, h, callback)
    local group = display.newGroup()
    parent:insert(group)
    M.rect(group, x, y, w, h, 14, {0.42, 0.27, 0.65})
    M.text(group, label, x, y, 17, {1, 1, 1}, w - 12)
    group:addEventListener("tap", function()
        callback()
        return true
    end)
    return group
end

function M.bounds()
    local top = math.max(0, display.safeScreenOriginY or 0)
    local bottom = math.min(720,
        (display.safeScreenOriginY or 0) +
        (display.safeActualContentHeight or 720))
    return top, bottom
end

return M
