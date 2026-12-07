local ui = require("ui.components")
local needs = require("core.needs")
local M = {}

local palette = {
    wall = {0.94, 0.88, 0.97}, floor = {0.82, 0.72, 0.77},
    ink = {0.24, 0.18, 0.32}, paper = {1, 0.98, 1},
    purple = {0.57, 0.40, 0.72}, wood = {0.65, 0.47, 0.43}
}
local indicators = {
    {"hunger", "Saciedade", {0.93, 0.62, 0.34}},
    {"hygiene", "Higiene", {0.32, 0.68, 0.77}},
    {"energy", "Energia", {0.58, 0.53, 0.85}},
    {"mood", "Humor", {0.42, 0.72, 0.53}}
}

local function meter(group, info, x, y)
    ui.rect(group, x, y, 78, 52, 10, palette.paper)
    ui.text(group, info[2], x, y - 15, 10)
    local number = ui.text(group, "", x, y + 1, 13)
    ui.rect(group, x, y + 17, 58, 6, 3, {0.89, 0.85, 0.92})
    local fill = display.newRect(group, x - 29, y + 17, 58, 6)
    fill.anchorX = 0
    fill:setFillColor(unpack(info[3]))
    return function(value)
        fill.isVisible = value > 0
        fill.width = math.max(0.1, 58 * value / 100)
        number.text = tostring(math.floor(value + 0.5)) .. "%"
    end
end

function M.create(navigate, state, persist)
    local group = display.newGroup()
    local top, bottom = ui.bounds()

    ui.rect(group, 180, 360, 360, 720, 0, palette.wall)
    ui.rect(group, 180, 560, 360, 320, 0, palette.floor)
    ui.rect(group, 180, 400, 360, 8, 0, palette.wood)

    -- Bedroom scenery, provisional and independent of the character.
    ui.rect(group, 255, 242, 134, 148, 12, palette.purple)
    local sky = ui.rect(group, 255, 242, 120, 134, 8, {0.68, 0.85, 0.95})
    ui.rect(group, 255, 242, 5, 134, 0, palette.purple)
    ui.rect(group, 255, 242, 120, 5, 0, palette.purple)
    ui.rect(group, 255, 317, 148, 9, 4, palette.wood)

    ui.rect(group, 65, 310, 94, 166, 8, palette.wood)
    ui.rect(group, 65, 308, 82, 150, 5, {0.86, 0.68, 0.57})
    ui.rect(group, 65, 308, 2, 150, 0, palette.wood)
    ui.rect(group, 55, 310, 4, 15, 2, palette.wood)
    ui.rect(group, 75, 310, 4, 15, 2, palette.wood)

    local rug = display.newCircle(group, 182, 535, 125)
    rug.yScale = 0.32
    rug:setFillColor(0.69, 0.52, 0.76)

    local bed = display.newGroup()
    group:insert(bed)
    ui.rect(bed, 80, 419, 145, 110, 10, palette.wood)
    ui.rect(bed, 80, 433, 137, 78, 12, {0.77, 0.62, 0.87})
    ui.rect(bed, 80, 390, 102, 35, 10, palette.paper)
    ui.text(bed, "Cama", 80, 438, 13, palette.paper)

    -- Load the author's full sprite when available. Do not split or crop it.
    local pet
    if system.pathForFile("assets/character.png", system.ResourceDirectory) then
        pet = display.newImage(group, "assets/character.png")
    end
    if pet then
        local scale = math.min(180 / pet.width, 180 / pet.height)
        pet:scale(scale, scale)
        pet.x, pet.y = 228, 473
    else
        pet = display.newGroup()
        group:insert(pet)
        ui.rect(pet, 0, 0, 112, 126, 48, {0.98, 0.76, 0.52})
        ui.text(pet, "Sprite\nprovisório", 0, 0, 14, palette.ink, 94)
        pet.x, pet.y = 228, 473
    end

    ui.rect(group, 180, top + 25, 340, 42, 12, palette.paper)
    ui.text(group, "FoxBatata • Quarto", 180, top + 25, 18)
    local meters = {}
    for i, info in ipairs(indicators) do
        meters[i] = meter(group, info, 54 + (i - 1) * 84, top + 81)
    end
    local status = ui.text(group, "", 180, bottom - 107, 13, palette.ink, 330)

    local function refresh()
        for i, info in ipairs(indicators) do meters[i](state[info[1]]) end
        status.text = state.sleeping and "Flurry está dormindo." or "Flurry está acordada."
        local hour = tonumber(os.date("%H"))
        if hour >= 6 and hour < 18 then
            sky:setFillColor(0.68, 0.85, 0.95)
        else
            sky:setFillColor(0.20, 0.24, 0.43)
        end
        pet.alpha = state.sleeping and 0.70 or 1
    end

    bed:addEventListener("tap", function()
        local message = needs.toggleSleep(state, os.time())
        refresh()
        status.text = message
        if not persist() then status.text = message .. " (save falhou)" end
        return true
    end)
    ui.button(group, "Mensagens", 180, bottom - 40, 310, 52,
        function() navigate("chat") end)
    refresh()
    return group, refresh
end

return M
