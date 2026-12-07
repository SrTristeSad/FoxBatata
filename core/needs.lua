local M = {}
local rates = { hunger = 3, hygiene = 2, energy = 4, mood = 2 }
M.keys = {"hunger", "hygiene", "energy", "mood"}

local function clamp(value, fallback)
    if type(value) ~= "number" or value ~= value then value = fallback end
    return math.max(0, math.min(100, value))
end

function M.new(now, raw)
    raw = type(raw) == "table" and raw or {}
    local state = { version = 1, updatedAt = now, sleeping = raw.sleeping == true }
    for _, key in ipairs(M.keys) do
        state[key] = clamp(raw[key], 85)
    end
    if type(raw.updatedAt) == "number" and raw.updatedAt <= now then
        state.updatedAt = raw.updatedAt
    end
    return state
end

function M.advance(state, now)
    if now <= state.updatedAt then return end
    local hours = math.min(now - state.updatedAt, 12 * 3600) / 3600
    local sleepHours = 0
    if state.sleeping then
        sleepHours = math.min(hours, (100 - state.energy) / 20)
    end
    local awakeHours = hours - sleepHours
    for _, key in ipairs(M.keys) do
        if key == "energy" then
            state.energy = clamp(state.energy + 20 * sleepHours - rates.energy * awakeHours, 85)
        else
            state[key] = clamp(state[key] - rates[key] * hours, 85)
        end
    end
    if state.sleeping and (awakeHours > 0 or state.energy >= 100) then
        state.sleeping = false
    end
    state.updatedAt = now
end

function M.toggleSleep(state, now)
    M.advance(state, now)
    if state.sleeping then
        state.sleeping = false
        return "Flurry acordou."
    elseif state.energy >= 100 then
        return "Flurry já está descansada."
    end
    state.sleeping = true
    return "Flurry está dormindo."
end

return M
