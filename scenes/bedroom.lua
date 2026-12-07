local ui = require("ui.components")
local M = {}

function M.create(navigate)
    local group = display.newGroup()
    local top, bottom = ui.bounds()

    -- Temporary geometric artwork; replace with the original illustration.
    ui.rect(group, 180, 360, 360, 720, 0, {0.94, 0.87, 0.97})
    ui.rect(group, 180, 566, 360, 308, 0, {0.83, 0.72, 0.80})
    ui.rect(group, 253, 205, 132, 140, 12, {0.62, 0.49, 0.73})
    ui.rect(group, 253, 205, 116, 124, 8, {0.72, 0.87, 0.96})
    ui.rect(group, 253, 205, 4, 124, 0, {0.62, 0.49, 0.73})
    ui.rect(group, 253, 205, 116, 4, 0, {0.62, 0.49, 0.73})
    ui.rect(group, 82, 332, 132, 108, 12, {0.60, 0.42, 0.57})
    ui.rect(group, 82, 361, 132, 68, 12, {0.77, 0.58, 0.86})
    ui.rect(group, 82, 325, 94, 35, 12, {1, 0.95, 0.91})
    local rug = display.newCircle(group, 180, 510, 123)
    rug.yScale = 0.28
    rug:setFillColor(0.65, 0.48, 0.74)

    -- Placeholder only: no changes to the approved character artwork.
    ui.rect(group, 180, 450, 140, 150, 50, {0.98, 0.75, 0.50})
    ui.text(group, "FoxBatata", 180, 435, 19)
    ui.text(group, "Sprite provisório", 180, 466, 12)

    ui.rect(group, 180, top + 35, 336, 54, 14, {1, 0.97, 1})
    ui.text(group, "FoxBatata  |  Quarto", 180, top + 35, 20)
    ui.button(group, "Mensagens", 180, bottom - 40, 310, 52,
        function() navigate("chat") end)
    return group
end

return M
