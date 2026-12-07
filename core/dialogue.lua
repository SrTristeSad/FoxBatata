-- Temporary local dialogue provider. No network or model dependency.
local M = {}

function M.reply(message, pet)
    local text = message:lower()
    local function has(term) return text:find(term, 1, true) ~= nil end
    if pet.sleeping then return "Estava dormindo... pode falar baixinho?" end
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

return M
