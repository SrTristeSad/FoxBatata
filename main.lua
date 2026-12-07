display.setStatusBar(display.HiddenStatusBar)
display.setDefault("background", 0.10, 0.08, 0.15)

local bedroom = require("scenes.bedroom")
local chat = require("scenes.chat")
local needs = require("core.needs")
local save = require("core.save")
local state = needs.new(os.time(), save.load())
local current, refresh

local function persist()
    local ok = save.write(state)
    if not ok then print("FoxBatata: falha ao salvar progresso") end
    return ok
end

local function navigate(name)
    needs.advance(state, os.time())
    refresh = nil
    if current then display.remove(current); current = nil end
    if name == "chat" then
        current = chat.create(navigate)
    else
        current, refresh = bedroom.create(navigate, state, persist)
    end
end

navigate("bedroom")
persist()

local function tick()
    needs.advance(state, os.time())
    if refresh then refresh() end
end

timer.performWithDelay(5000, tick, 0)
timer.performWithDelay(30000, function() tick(); persist() end, 0)

Runtime:addEventListener("system", function(event)
    if event.type == "applicationSuspend" or event.type == "applicationExit" then
        needs.advance(state, os.time())
        persist()
    elseif event.type == "applicationResume" then
        tick()
        persist()
    end
end)
