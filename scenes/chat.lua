local ui = require("ui.components")
local model = require("core.chat")
local widget = require("widget")
local M = {}
local ink = {0.15, 0.22, 0.20}
local muted = {0.36, 0.43, 0.40}
local green = {0.08, 0.40, 0.34}

function M.create(navigate, state, persist)
    local group = display.newGroup()
    local top, bottom = ui.bounds()
    local chat = state.chat
    local closed, rendered = false, -1
    local scroll, field, list
    local visibleCount = 40

    ui.rect(group, 180, 360, 360, 720, 0, {0.92, 0.91, 0.87})
    ui.rect(group, 180, top + 36, 360, 72, 0, green)
    ui.button(group, "<", 27, top + 35, 38, 40, function() navigate("bedroom") end)
    local avatar = display.newCircle(group, 80, top + 35, 21)
    avatar:setFillColor(0.98, 0.74, 0.47)
    ui.text(group, "F", 80, top + 35, 19, ink)
    local name = ui.text(group, "Flurry", 111, top + 25, 20, {1,1,1})
    name.anchorX = 0
    local status = ui.text(group, "Modo local", 111, top + 49, 11, {0.88,0.97,0.93})
    status.anchorX = 0

    local listTop, listBottom = top + 72, bottom - 62
    local viewHeight = math.max(100, listBottom - listTop)
    scroll = widget.newScrollView({
        left = 0, top = listTop, width = 360, height = viewHeight,
        horizontalScrollDisabled = true, hideBackground = true,
        hideScrollBar = false
    })
    group:insert(scroll)

    local warning = ui.text(group, "", 180, bottom - 53, 10, muted, 340)
    ui.rect(group, 180, bottom - 26, 360, 52, 0, {0.98, 0.98, 0.97})
    field = native.newTextField(143, bottom - 26, 260, 40)
    field.placeholder = "Mensagem"
    field.size = 16
    group:insert(field)

    local function render(jump)
        if list then display.remove(list) end
        list = display.newGroup()
        scroll:insert(list)
        local y = 14
        local first = math.max(1, #chat.messages - visibleCount + 1)
        if first > 1 then
            ui.button(list, "Ver mensagens anteriores", 180, y + 18, 260, 36, function()
                visibleCount = visibleCount + 40
                -- Defer removal of the tapped display object.
                timer.performWithDelay(1, function() if not closed then render(false) end end)
            end)
            y = y + 46
        end
        local previousDate
        for i = first, #chat.messages do
            local message = chat.messages[i]
            local date = os.date("%d/%m/%Y", message.at)
            if date ~= previousDate then
                ui.rect(list, 180, y + 10, 112, 20, 8, {0.84,0.88,0.85})
                ui.text(list, date, 180, y + 10, 11, muted)
                y = y + 30
                previousDate = date
            end
            local outgoing = message.role == "player"
            local x = outgoing and 214 or 146
            local bubble = display.newGroup()
            list:insert(bubble)
            local label = display.newText({
                parent = bubble, text = message.text, x = x, y = y + 10,
                width = 234, font = native.systemFont, fontSize = 15, align = "left"
            })
            label.anchorY = 0
            label:setFillColor(unpack(ink))
            local h = label.height + 34
            local bg = ui.rect(bubble, x, y + h / 2, 254, h, 12,
                outgoing and {0.83,0.95,0.76} or {1,1,1})
            bg:toBack()
            local stamp = os.date("%H:%M", message.at)
            ui.text(bubble, stamp, x + 99, y + h - 10, 10, muted)
            y = y + h + 9
        end
        local total = math.max(viewHeight, y + 6)
        scroll:setScrollHeight(total)
        scroll:scrollToPosition({y = jump and math.min(0, viewHeight - total) or 0, time = 0})
        rendered = chat.revision
    end

    local lastSend = -1000
    local function send()
        if closed or system.getTimer() - lastSend < 350 then return end
        local ok, err = model.send(chat, field.text or "", os.time())
        if not ok then warning.text = err; return end
        lastSend = system.getTimer()
        field.text = ""
        native.setKeyboardFocus(nil)
        warning.text = persist() and "" or "Falha ao salvar. Tente novamente."
        render(true)
        status.text = "Digitando..."
    end

    ui.button(group, "Enviar", 312, bottom - 26, 74, 42, send)
    field:addEventListener("userInput", function(event)
        if event.phase == "submitted" then send() end
    end)

    local function refresh()
        if closed then return end
        if rendered ~= chat.revision then render(true) end
        status.text = chat.pending and "Digitando..." or
            (state.sleeping and "Dormindo" or "Modo local")
    end

    local function cleanup()
        closed = true
        if field then
            native.setKeyboardFocus(nil)
            field:removeSelf()
            field = nil
        end
    end

    render(true)
    refresh()
    return group, refresh, cleanup
end

return M
