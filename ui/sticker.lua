-- Provisional vector art; PNG artwork takes priority when installed.
local catalog=require("core.stickers")
local M={}
local ink={0.25,0.13,0.10}
local orange={1,0.55,0.18}
local cream={1,0.85,0.71}
local pink={1,0.58,0.61}
local purple={0.48,0.23,0.67}

local function ellipse(g,x,y,w,h,color,outline)
    local o=display.newCircle(g,x,y,w/2)
    o.yScale=h/w
    o:setFillColor(unpack(color))
    if outline then o.strokeWidth=1.5; o:setStrokeColor(unpack(ink)) end
    return o
end
local function polygon(g,x,y,points,color)
    local o=display.newPolygon(g,x,y,points)
    o:setFillColor(unpack(color))
    o.strokeWidth=1.2
    o:setStrokeColor(unpack(ink))
    return o
end
local function line(g,color,width,...)
    local o=display.newLine(g,...)
    o:setStrokeColor(unpack(color))
    o.strokeWidth=width
    return o
end

function M.create(parent,id,x,y,size)
    local item=catalog.get(id)
    if not item then return nil end
    local g=display.newGroup()
    parent:insert(g)
    local img
    if system.pathForFile(item.path,system.ResourceDirectory) then
        img=display.newImageRect(g,item.path,size,size)
    end
    if not img then
        local art=display.newGroup()
        g:insert(art)
        ellipse(art,31,13,27,48,orange,true)
        ellipse(art,34,-1,16,18,cream)
        polygon(art,-24,-26,{-13,15,-10,-22,15,12},orange)
        polygon(art,24,-26,{-15,12,10,-22,13,15},orange)
        polygon(art,-24,-27,{-7,8,-5,-12,8,7},pink)
        polygon(art,24,-27,{-8,7,5,-12,7,8},pink)
        ellipse(art,0,10,76,66,cream,true)
        polygon(art,-2,-19,{-33,13,-10,-13,12,-13,34,12,10,4,4,19,-4,5,-20,10},orange)
        local closed=id=="laugh" or id=="sleepy"
        local narrow=id=="bored" or id=="judge" or id=="suspicious"
        for _,ex in ipairs({-17,17}) do
            if closed then
                line(art,ink,2.8,ex-9,0,ex-4,-5,ex+4,-5,ex+9,0)
            elseif id=="love" then
                local red={0.94,0.23,0.39}
                ellipse(art,ex-4,-3,10,10,red)
                ellipse(art,ex+4,-3,10,10,red)
                polygon(art,ex,3,{-9,-4,9,-4,0,9},red)
            else
                ellipse(art,ex,1,20,narrow and 10 or 23,{1,1,1},true)
                ellipse(art,ex+(id=="suspicious" and 3 or 0),1,9,narrow and 8 or 15,purple)
                ellipse(art,ex-2,-3,3,4,{1,1,1})
            end
        end
        ellipse(art,0,11,9,5,ink)
        if id=="angry" then
            line(art,ink,3,-28,-12,-8,-5)
            line(art,ink,3,8,-5,28,-12)
            line(art,ink,2,-7,25,0,19,7,25)
        elseif id=="sad" then
            line(art,ink,2,-8,26,0,19,8,26)
            ellipse(art,-23,15,6,18,{0.26,0.71,0.94})
            ellipse(art,23,15,6,18,{0.26,0.71,0.94})
        elseif id=="hungry" or id=="laugh" then
            ellipse(art,0,22,18,16,ink)
            ellipse(art,0,26,11,5,pink)
        elseif narrow or id=="sleepy" then
            line(art,ink,2,-6,23,6,23)
        else
            line(art,ink,2,-8,19,0,25,8,19)
        end
        ellipse(art,-26,13,9,4,pink)
        ellipse(art,26,13,9,4,pink)
        art:scale(size/104,size/104)
    end
    g.x,g.y=x,y
    return g
end
return M
