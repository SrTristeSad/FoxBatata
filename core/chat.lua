local dialogue = require("core.dialogue")
local M = { maxMessages = 200, maxBytes = 600 }

local function trim(text)
    if type(text) ~= "string" then return nil end
    text = text:match("^%s*(.-)%s*$")
    if text == "" or #text > M.maxBytes or text:find("%c") then return nil end
    return text
end

local function add(chat, role, text, now)
    chat.messages[#chat.messages + 1] = {role = role, text = text, at = now}
    while #chat.messages > M.maxMessages do table.remove(chat.messages, 1) end
    chat.revision = chat.revision + 1
end

function M.new(raw, now)
    raw = type(raw) == "table" and raw or {}
    local chat = {messages = {}, revision = 0}
    if type(raw.messages) == "table" then
        for i = math.max(1, #raw.messages - M.maxMessages + 1), #raw.messages do
            local item = raw.messages[i]
            if type(item) == "table" and (item.role == "player" or item.role == "flurry")
                and type(item.at) == "number" and item.at >= 0 and item.at < 4102444800 then
                local text = trim(item.text)
                if text then add(chat, item.role, text, math.min(item.at, now)) end
            end
        end
    end
    if #chat.messages == 0 then
        add(chat, "flurry", "Oi! Você também está preso neste celular ou só eu?", now)
    end
    local last = chat.messages[#chat.messages]
    if last.role == "player" then
        -- Recover unanswered messages after an interruption.
        chat.pending = {text = last.text, due = now}
    end
    return chat
end

function M.send(chat, text, now)
    if chat.pending then return false, "Aguarde a resposta." end
    text = trim(text)
    if not text then return false, "Digite uma mensagem válida (até 600 bytes)." end
    add(chat, "player", text, now)
    chat.pending = {text = text, due = now + 1}
    return true
end

function M.advance(chat, pet, now)
    if not chat.pending or now < chat.pending.due then return false end
    local answer = dialogue.reply(chat.pending.text, pet)
    add(chat, "flurry", answer, now)
    chat.pending = nil
    return true
end

return M
