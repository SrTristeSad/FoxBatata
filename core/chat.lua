local dialogue = require("core.dialogue")
local stickers = require("core.stickers")
local M = { maxMessages = 200, maxBytes = 600 }

local function trim(text)
    if type(text) ~= "string" then return nil end
    text = text:match("^%s*(.-)%s*$")
    if text == "" or #text > M.maxBytes or text:find("%c") then return nil end
    return text
end

local function add(chat, role, kind, value, now)
    local item = {role=role, kind=kind, at=now}
    if kind == "sticker" then item.stickerId=value else item.text=value end
    chat.messages[#chat.messages+1] = item
    while #chat.messages > M.maxMessages do table.remove(chat.messages,1) end
    chat.revision=chat.revision+1
end

local function pending(item, due)
    return {kind=item.kind, text=item.text, stickerId=item.stickerId, due=due}
end

function M.new(raw, now)
    raw=type(raw)=="table" and raw or {}
    local chat={messages={}, revision=0}
    if type(raw.messages)=="table" then
        for i=math.max(1,#raw.messages-M.maxMessages+1),#raw.messages do
            local item=raw.messages[i]
            if type(item)=="table" and (item.role=="player" or item.role=="flurry")
                and type(item.at)=="number" and item.at>=0 and item.at<4102444800 then
                local at=math.min(item.at,now)
                if item.kind=="sticker" and stickers.get(item.stickerId) then
                    add(chat,item.role,"sticker",item.stickerId,at)
                elseif item.kind==nil or item.kind=="text" then
                    local text=trim(item.text)
                    if text then add(chat,item.role,"text",text,at) end
                end
            end
        end
    end
    if #chat.messages==0 then
        add(chat,"flurry","text","Oi! Você também está preso neste celular ou só eu?",now)
    end
    local last=chat.messages[#chat.messages]
    if last.role=="player" then chat.pending=pending(last,now) end
    return chat
end

local function send(chat,kind,value,now)
    if chat.pending then return false,"Aguarde a resposta." end
    if kind=="sticker" then
        if not stickers.get(value) then return false,"Figurinha indisponível." end
    else
        value=trim(value)
        if not value then return false,"Digite uma mensagem válida (até 600 bytes)." end
    end
    add(chat,"player",kind,value,now)
    chat.pending=pending(chat.messages[#chat.messages],now+1)
    return true
end

function M.send(chat,text,now)
    return send(chat,"text",text,now)
end

function M.sendSticker(chat,id,now)
    return send(chat,"sticker",id,now)
end

function M.advance(chat,pet,now)
    if not chat.pending or now<chat.pending.due then return false end
    local p=chat.pending
    local answer, stickerId
    if p.kind=="sticker" then
        stickerId=dialogue.replySticker(p.stickerId,pet)
    else
        answer,stickerId=dialogue.reply(p.text,pet)
    end
    local valid=trim(answer)
    if valid then add(chat,"flurry","text",valid,now) end
    if stickers.get(stickerId) then
        add(chat,"flurry","sticker",stickerId,now)
    elseif not valid then
        add(chat,"flurry","text","Não sei o que responder agora.",now)
    end
    chat.pending=nil
    return true
end

return M
