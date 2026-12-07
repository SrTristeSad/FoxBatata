display.setStatusBar(display.HiddenStatusBar)
display.setDefault("background", 0.10, 0.08, 0.15)

local bedroom = require("scenes.bedroom")
local chat = require("scenes.chat")
local current

local function navigate(name)
    if current then
        display.remove(current)
        current = nil
    end
    if name == "chat" then
        current = chat.create(navigate)
    else
        current = bedroom.create(navigate)
    end
end

navigate("bedroom")
