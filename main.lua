display.setStatusBar(display.HiddenStatusBar)
display.setDefault("background", 0.10, 0.08, 0.15)

local bedroom = require("scenes.bedroom")
local chat = require("scenes.chat")
local needs = require("core.needs")
local chatModel = require("core.chat")
local save = require("core.save")
local raw = save.load()
local state = needs.new(os.time(), raw)
state.chat = chatModel.new(raw and raw.chat, os.time())
local current, refresh, cleanup

local function persist()
    local ok = save.write(state)
    if not ok then print("FoxBatata: falha ao salvar progresso") end
    return ok
end

local function navigate(name)
    needs.advance(state, os.time())
    refresh = nil
    if cleanup then cleanup(); cleanup = nil end
    if current then display.remove(current); current = nil end
    if name == "chat" then
        current, refresh, cleanup = chat.create(navigate, state, persist)
    else
        current, refresh = bedroom.create(navigate, state, persist)
    end
end

local function tick()
    local now = os.time()
    needs.advance(state, now)
    if chatModel.advance(state.chat, state, now) then persist() end
    if refresh then refresh() end
end

navigate("bedroom")
tick()
persist()

timer.performWithDelay(1000, tick, 0)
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
