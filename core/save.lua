local json = require("json")
local M = {}
local slots = {"foxbatata-a.json", "foxbatata-b.json"}
local generation = 0

local function read(slot)
    local path = system.pathForFile(slot, system.DocumentsDirectory)
    if not path then return nil end
    local file = io.open(path, "r")
    if not file then return nil end
    local contents = file:read("*a")
    file:close()
    local ok, value = pcall(json.decode, contents)
    if ok and type(value) == "table" and type(value.state) == "table"
        and type(value.generation) == "number" and value.generation >= 0
        and value.generation < 1e12 and value.generation % 1 == 0 then
        return value
    end
end

function M.load()
    local a, b = read(slots[1]), read(slots[2])
    local best = a
    if b and (not best or b.generation > best.generation) then best = b end
    if best then
        generation = best.generation
        return best.state
    end
end

-- Alternate slots: the previous valid save survives an interrupted write.
function M.write(state)
    local nextGeneration = generation + 1
    local slot = slots[(nextGeneration - 1) % 2 + 1]
    local path = system.pathForFile(slot, system.DocumentsDirectory)
    if not path then return false end
    local ok, encoded = pcall(json.encode, {generation = nextGeneration, state = state})
    if not ok or type(encoded) ~= "string" then return false end
    local file = io.open(path, "w")
    if not file then return false end
    local wrote = file:write(encoded)
    local closed = file:close()
    if not wrote or not closed then return false end
    generation = nextGeneration
    return true
end

return M
