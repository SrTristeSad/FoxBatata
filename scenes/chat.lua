local ui = require("ui.components")
local model = require("core.chat")
local widget = require("widget")
local catalog = require("core.stickers")
local stickerView = require("ui.sticker")
local M = {}

-- Original artwork, inspired by the layout of a familiar messenger.
local C = {
    ink={0.07,0.13,0.15}, muted={0.40,0.46,0.46}, green={0.02,0.37,0.33},
    action={0.00,0.53,0.40}, white={1,1,1}, wall={0.93,0.90,0.85},
    pattern={0.83,0.79,0.73}, sent={0.86,0.97,0.80}, blue={0.20,0.64,0.87}
}
local avatarPath = "assets/chat/flurry-avatar.png"

local function line(parent, color, width, ...)
    local l = display.newLine(parent, ...)
    l:setStrokeColor(unpack(color))
    l.strokeWidth = width
    return l
end

local function circle(parent, x, y, r, color)
    local c = display.newCircle(parent, x, y, r)
    c:setFillColor(unpack(color))
    return c
end

local function avatar(parent, x, y, size)
    local g = display.newGroup()
    parent:insert(g)
    circle(g, 0, 0, size/2, {0.99,0.79,0.60})
    local img = display.newImageRect(g, avatarPath, size, size)
    if img then img.x, img.y = 0, 0
    else ui.text(g, "F", 0, 0, size/2, C.ink) end
    g.x, g.y = x, y
    return g
end

local function icon(parent, x, y, kind, color, callback)
    local g = display.newGroup()
    parent:insert(g)
    g.x, g.y = x, y
    local hit = display.newRect(g, 0, 0, 40, 42)
    hit:setFillColor(0,0,0,0.01)
    hit.isHitTestable = true
    if kind == "back" then
        line(g,color,2,-3,-8,-11,0,-3,8)
        line(g,color,2,-11,0,10,0)
    elseif kind == "menu" then
        for i=-1,1 do circle(g,0,i*6,1.7,color) end
    elseif kind == "smile" then
        local c = circle(g,0,0,10,{0,0,0,0})
        c.strokeWidth=1.5; c:setStrokeColor(unpack(color))
        circle(g,-3,-3,1.2,color); circle(g,3,-3,1.2,color)
        line(g,color,1.5,-4,3,0,5,4,3)
    elseif kind == "sticker" then
        local c=ui.rect(g,0,0,20,20,4,{0,0,0,0})
        c.strokeWidth=1.5; c:setStrokeColor(unpack(color))
        line(g,color,1.5,2,10,2,3,10,3)
        circle(g,-4,-4,1.2,color); circle(g,4,-4,1.2,color)
        line(g,color,1.4,-4,0,0,2,4,0)
    elseif kind == "clip" then
        line(g,color,1.8,-5,6,5,-4,7,-4,9,-1,8,2,-3,13,-8,13,-11,10,-11,5,1,-7)
    elseif kind == "camera" then
        local body=ui.rect(g,0,1,22,15,3,{0,0,0,0})
        body.strokeWidth=1.6; body:setStrokeColor(unpack(color))
        local lens=circle(g,0,1,4.5,{0,0,0,0})
        lens.strokeWidth=1.6; lens:setStrokeColor(unpack(color))
        line(g,color,1.6,-6,-7,-4,-10,4,-10,6,-7)
    elseif kind == "send" then
        local p=display.newPolygon(g,0,0,{-10,-9,12,0,-10,9,-6,1,4,0,-6,-1})
        p:setFillColor(unpack(color))
    elseif kind == "phone" then
        line(g,color,4,-7,-8,-7,-3,-3,3,3,7,8,7)
        line(g,color,4,-8,-9,-4,-6)
        line(g,color,4,5,4,9,8)
    elseif kind == "video" then
        local body=ui.rect(g,-3,0,17,13,2,{0,0,0,0})
        body.strokeWidth=1.6; body:setStrokeColor(unpack(color))
        line(g,color,1.6,6,-3,12,-7,12,7,6,3)
    end
    if callback then g:addEventListener("tap",function() callback(); return true end) end
    return g
end

local function dayLabel(at)
    local date=os.date("%Y-%m-%d",at)
    if date==os.date("%Y-%m-%d") then return "Hoje" end
    if date==os.date("%Y-%m-%d",os.time()-86400) then return "Ontem" end
    return os.date("%d/%m/%Y",at)
end

local function wallpaper(parent, top, bottom)
    local g=display.newGroup()
    parent:insert(g)
    for y=top+18,bottom-8,48 do
        for x=18,350,55 do
            local xx=x+((math.floor(y/48)%2)*12)
            if xx<350 then
                local c=circle(g,xx,y,4,{0,0,0,0})
                c.strokeWidth=0.8; c:setStrokeColor(unpack(C.pattern))
                line(g,C.pattern,0.8,xx+9,y-5,xx+12,y-8,xx+15,y-5,xx+12,y-2,xx+9,y-5)
                line(g,C.pattern,0.8,xx-7,y+10,xx-4,y+7,xx-1,y+10)
            end
        end
    end
    g.alpha=0.45
end

function M.create(navigate,state,persist)
    local group=display.newGroup()
    local top,bottom=ui.bounds()
    local chat=state.chat
    local closed,rendered=false,-1
    local scroll,field,list,overlay,picker
    local visibleCount=40
    local warning,status
    local header=60
    local listTop,listBottom=top+header,bottom-64
    local viewHeight=math.max(100,listBottom-listTop)

    local function notice(title, message)
        native.showAlert(title,message,{"OK"})
    end

    local function unavailable(feature)
        notice(feature, "Ainda indisponível neste protótipo. O chat funciona localmente.")
    end

    ui.rect(group,180,360,360,720,0,C.wall)
    wallpaper(group,listTop,listBottom)
    ui.rect(group,180,top+header/2,360,header,0,C.green)
    icon(group,20,top+30,"back",C.white,function() navigate("bedroom") end)
    local profile=avatar(group,58,top+30,38)
    local name=ui.text(group,"Flurry",84,top+20,19,C.white)
    name.anchorX=0
    status=ui.text(group,"Chat local",84,top+41,11,C.white)
    status.anchorX=0

    local function closeOverlay()
        if overlay then display.remove(overlay); overlay=nil end
        if field and not closed then field.isVisible=true end
    end

    local function openProfile()
        if closed or overlay or picker then return end
        native.setKeyboardFocus(nil)
        field.isVisible=false
        overlay=display.newGroup()
        group:insert(overlay)
        local bg=ui.rect(overlay,180,360,360,720,0,{0.96,0.96,0.96})
        bg:addEventListener("tap",function() return true end)
        ui.rect(overlay,180,top+28,360,56,0,C.green)
        icon(overlay,24,top+28,"back",C.white,closeOverlay)
        ui.text(overlay,"Dados do contato",188,top+28,18,C.white)
        avatar(overlay,180,top+142,124)
        ui.text(overlay,"Flurry",180,top+226,25,C.ink)
        ui.text(overlay,"Sua raposa-batata",180,top+255,15,C.muted)
        ui.rect(overlay,180,top+323,336,86,10,C.white)
        ui.text(overlay,"Sobre",180,top+300,13,C.muted)
        ui.text(overlay,"Morando dentro do seu celular.",180,top+329,16,C.ink,306)
        ui.text(overlay,"Conversa local • FoxBatata",180,top+388,13,C.muted)
    end

    profile:addEventListener("tap",function() openProfile(); return true end)
    name:addEventListener("tap",function() openProfile(); return true end)
    icon(group,250,top+30,"video",C.white,function() unavailable("Chamada de vídeo") end)
    icon(group,294,top+30,"phone",C.white,function() unavailable("Chamada de voz") end)
    icon(group,338,top+30,"menu",C.white,function()
        native.showAlert("Conversa", "Flurry", {"Dados do contato","Sobre o chat","Cancelar"},
            function(e)
                if closed or e.action~="clicked" then return end
                if e.index==1 then openProfile()
                elseif e.index==2 then notice("Chat local","As mensagens ficam neste jogo. Não é uma conexão com o WhatsApp.") end
            end)
    end)

    scroll=widget.newScrollView({
        left=0,top=listTop,width=360,height=viewHeight,
        horizontalScrollDisabled=true,hideBackground=true,hideScrollBar=false
    })
    group:insert(scroll)

    warning=ui.text(group,"",180,bottom-57,10,C.muted,340)
    ui.rect(group,153,bottom-28,300,46,23,C.white)
    field=native.newTextField(145,bottom-28,196,36)
    field.placeholder="Mensagem"
    field.size=16
    field:setTextColor(unpack(C.ink))
    -- Windows does not support transparent native fields.
    if system.getInfo("platform")~="win32" then field.hasBackground=false end
    group:insert(field)

    local function render(jump)
        if list then display.remove(list) end
        list=display.newGroup()
        scroll:insert(list)
        local y=10
        local first=math.max(1,#chat.messages-visibleCount+1)
        if first>1 then
            ui.button(list,"Mensagens anteriores",180,y+17,230,34,function()
                visibleCount=visibleCount+40
                timer.performWithDelay(1,function() if not closed then render(false) end end)
            end)
            y=y+42
        end
        local previousDate
        for i=first,#chat.messages do
            local message=chat.messages[i]
            local date=os.date("%Y-%m-%d",message.at)
            if date~=previousDate then
                ui.rect(list,180,y+12,110,24,8,{0.97,0.96,0.94})
                ui.text(list,dayLabel(message.at),180,y+12,11,C.muted)
                y=y+34
                previousDate=date
            end
            local outgoing=message.role=="player"
            if message.kind=="sticker" then
                local x=outgoing and 270 or 90
                stickerView.create(list,message.stickerId,x,y+65,130)
                local stamp=os.date("%H:%M",message.at)
                ui.rect(list,x+30,y+135, outgoing and 65 or 45,20,7,{0.97,0.96,0.94})
                ui.text(list,stamp,x+(outgoing and 22 or 30),y+135,10,C.muted)
                if outgoing then
                    local pending=chat.pending and i==#chat.messages
                    local color=pending and C.muted or C.blue
                    line(list,color,1.5,x+43,y+135,x+47,y+138,x+54,y+131)
                    if not pending then line(list,color,1.5,x+48,y+135,x+51,y+138,x+58,y+131) end
                end
                y=y+151
            else
            local color=outgoing and C.sent or C.white
            local bubble=display.newGroup()
            list:insert(bubble)
            local label=display.newText({parent=bubble,text=message.text,x=0,y=0,
                font=native.systemFont,fontSize=15,align="left"})
            local w=math.max(94,math.min(270,label.width+22))
            if label.width>248 then
                display.remove(label)
                label=display.newText({parent=bubble,text=message.text,x=0,y=0,
                    width=w-22,font=native.systemFont,fontSize=15,align="left"})
            end
            local x=outgoing and 348-w or 12
            local h=label.height+28
            label.anchorX,label.anchorY=0,0
            label.x,label.y=x+10,y+7
            label:setFillColor(unpack(C.ink))
            local bg=ui.rect(bubble,x+w/2,y+h/2,w,h,8,color)
            local firstInRun=i==first or chat.messages[i-1].role~=message.role
                or os.date("%Y-%m-%d",chat.messages[i-1].at)~=date
            if firstInRun then
                local points=outgoing and {-6,-4,6,-4,-6,6} or {-6,-4,6,-4,6,6}
                local tail=display.newPolygon(bubble,outgoing and x+w-1 or x+1,y+5,points)
                tail:setFillColor(unpack(color))
                tail:toBack()
            end
            bg:toBack()
            local stamp=ui.text(bubble,os.date("%H:%M",message.at),
                x+w-(outgoing and 44 or 25),y+h-10,10,C.muted)
            if outgoing then
                local pending=chat.pending and i==#chat.messages
                local tickColor=pending and C.muted or C.blue
                local tx,ty=x+w-17,y+h-11
                line(bubble,tickColor,1.5,tx-6,ty,tx-2,ty+4,tx+5,ty-4)
                if not pending then line(bubble,tickColor,1.5,tx-1,ty+1,tx+2,ty+4,tx+9,ty-4) end
            end
            y=y+h+5
            end
        end
        local total=math.max(viewHeight,y+8)
        scroll:setScrollHeight(total)
        scroll:scrollToPosition({y=jump and math.min(0,viewHeight-total) or 0,time=0})
        rendered=chat.revision
    end

    local lastSend=-1000
    local function send()
        if closed or overlay or picker or system.getTimer()-lastSend<350 then return end
        local ok,err=model.send(chat,field.text or "",os.time())
        if not ok then warning.text=err; return end
        lastSend=system.getTimer()
        field.text=""
        native.setKeyboardFocus(nil)
        warning.text=persist() and "" or "Falha ao salvar."
        render(true)
        status.text="digitando..."
    end

    local function closePicker()
        if picker then display.remove(picker); picker=nil end
        if field and not closed then field.isVisible=true end
    end

    local function openEmoji()
        native.showAlert("Emojis","Escolha um emoji",{"😊","❤️","😂","Cancelar"},
            function(e)
                if closed or overlay or picker or e.action~="clicked" or e.index>3 then return end
                local emojis={"😊","❤️","😂"}
                field.text=(field.text or "")..emojis[e.index]
            end)
    end

    local function openPicker()
        if closed or overlay or picker then return end
        native.setKeyboardFocus(nil)
        field.isVisible=false
        picker=display.newGroup()
        group:insert(picker)
        local shade=ui.rect(picker,180,360,360,720,0,{0,0,0,0.25})
        shade:addEventListener("tap",function() closePicker(); return true end)
        shade:addEventListener("touch",function() return true end)
        local panel=ui.rect(picker,180,bottom-174,360,348,14,{0.98,0.98,0.97})
        panel:addEventListener("tap",function() return true end)
        ui.text(picker,"Figurinhas",183,bottom-326,18,C.ink)
        ui.button(picker,"Emojis",49,bottom-326,76,32,function()
            closePicker()
            openEmoji()
        end)
        ui.button(picker,"X",333,bottom-326,36,32,closePicker)
        for i,item in ipairs(catalog.items) do
            local id=item.id
            local col=(i-1)%4
            local row=math.floor((i-1)/4)
            local x=45+col*90
            local y=bottom-264+row*96
            local tile=display.newGroup()
            picker:insert(tile)
            ui.rect(tile,x,y,82,87,8,{1,1,1})
            stickerView.create(tile,id,x,y-8,63)
            ui.text(tile,item.label,x,y+32,10,C.muted)
            tile:addEventListener("tap",function()
                local ok,err=model.sendSticker(chat,id,os.time())
                closePicker()
                if not ok then warning.text=err; return true end
                warning.text=persist() and "" or "Falha ao salvar."
                render(true)
                status.text="digitando..."
                return true
            end)
        end
    end

    icon(group,25,bottom-28,"smile",C.muted,openPicker)
    icon(group,254,bottom-28,"clip",C.muted,function() unavailable("Anexos") end)
    icon(group,287,bottom-28,"camera",C.muted,function() unavailable("Fotos") end)
    circle(group,332,bottom-28,23,C.action)
    icon(group,332,bottom-28,"send",C.white,send)

    field:addEventListener("userInput",function(event)
        if event.phase=="submitted" then send() end
    end)

    local function refresh()
        if closed then return end
        if rendered~=chat.revision then render(true) end
        status.text=chat.pending and "digitando..." or
            (state.sleeping and "dormindo" or "Chat local")
    end

    local function cleanup()
        closed=true
        if picker then display.remove(picker); picker=nil end
        if field then
            native.setKeyboardFocus(nil)
            field:removeSelf()
            field=nil
        end
    end

    render(true)
    refresh()
    return group,refresh,cleanup
end

return M
