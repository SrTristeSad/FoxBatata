local ui = require("ui.components")
local M = {}

function M.create(navigate)
    local group = display.newGroup()
    local top, bottom = ui.bounds()
    ui.rect(group, 180, 360, 360, 720, 0, {0.93, 0.91, 0.96})
    ui.rect(group, 180, top + 36, 360, 72, 0, {0.31, 0.23, 0.49})
    ui.text(group, "Flurry", 180, top + 36, 22, {1, 1, 1})
    ui.rect(group, 180, top + 132, 312, 80, 14, {1, 1, 1})
    ui.text(group, "A conversa aparecerá aqui.\nIA ainda não integrada.",
        180, top + 132, 16, nil, 280)
    ui.button(group, "Voltar ao quarto", 180, bottom - 40, 310, 52,
        function() navigate("bedroom") end)
    return group
end

return M
