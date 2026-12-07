-- Stable identifiers are saved instead of image paths.
local M = {}
M.items = {
    {id="happy", label="Feliz"}, {id="angry", label="Brava"},
    {id="sad", label="Chorando"}, {id="suspicious", label="Desconfiada"},
    {id="love", label="Carinho"}, {id="bored", label="Entediada"},
    {id="sleepy", label="Dormindo"}, {id="hungry", label="Faminta"},
    {id="laugh", label="Rindo"}, {id="judge", label="Julgando"}
}
local byId = {}
for _, item in ipairs(M.items) do
    item.path = "assets/chat/stickers/" .. item.id .. ".png"
    byId[item.id] = item
end
function M.get(id)
    return type(id) == "string" and byId[id] or nil
end
return M
