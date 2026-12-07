-- Temporary local dialogue provider. No network or model dependency.
local M = {}

function M.reply(message, pet)
    local text = message:lower()
    local function has(term) return text:find(term, 1, true) ~= nil end
    if pet.sleeping then return "Estava dormindo... pode falar baixinho?", "sleepy" end
    if has("canibal") or has("uma batata") then
        return "Ei! Respeite as batatas!", "angry"
    end
    if has("carinho") or has("te adoro") then return "Hehe... obrigada!", "love" end
    if has("kkkk") or has("haha") then return nil, "laugh" end
    if has("fome") or has("comida") or has("comer") then
        return pet.hunger < 40 and "Estou com fome! Cadê a comida?"
            or "Tem algo gostoso na cozinha? Não consigo entrar lá."
    end
    if has("presa") or has("celular") or has("sair") then
        return "Eu moro dentro deste celular. Ainda estou procurando a saída."
    end
    if has("oi") or has("bom dia") or has("boa noite") or has("olá") then
        return pet.mood < 35 and "Oi... hoje não estou de muito bom humor."
            or "Oi! A batata mais esperta deste celular está aqui."
    end
    if has("sono") or has("dormir") then
        return pet.energy < 35 and "Estou cansada. Quero minha cama."
            or "Ainda tenho energia para conversar."
    end
    if pet.hunger < 25 then return "Antes de continuar, podemos falar de comida?" end
    return "Ainda estou aprendendo a conversar. Mas pode me contar mais!"
end

function M.replySticker(id, pet)
    if pet.sleeping or pet.energy<20 then return "sleepy" end
    if pet.hunger<25 then return "hungry" end
    if pet.mood<25 then return "judge" end
    local reactions = {
        happy="happy", angry="suspicious", sad="love",
        suspicious="judge", love="love", bored="laugh",
        sleepy="sleepy", hungry="hungry", laugh="laugh", judge="suspicious"
    }
    return reactions[id] or "happy"
end

return M
