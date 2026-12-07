# FoxBatata

Jogo 2D em Lua com Solar2D, desenvolvido inicialmente no Windows,
com layout vertical para futura distribuição Android.

## Executar no Windows

1. Instale o [Solar2D](https://solar2d.com/).
2. Clone ou baixe este repositório.
3. Abra o Solar2D Simulator e selecione o arquivo `main.lua`.
4. Escolha uma skin vertical de celular.

Resolução lógica 360 × 720, 60 FPS, escala letterbox. A compilação desktop
usa janela de 324 × 648; no simulador valem as dimensões da skin selecionada.

## Protótipo do quarto

- Quatro indicadores: saciedade, higiene, energia e humor.
- Toque na cama para dormir ou acordar. A energia recupera durante o sono.
- Necessidades diminuem com o tempo, inclusive fora do jogo (limite de 12 h).
- Janela muda entre dia e noite conforme o horário local.
- Salvamento local em dois arquivos JSON alternados, a cada 30 s e ao suspender/sair.
- Sem servidor e sem dependências além do Solar2D.

Valores iniciais e taxas são provisórios. Alimentação e higiene ainda
não possuem ações próprias. A arte do quarto é geométrica, não definitiva.

## Mensagens

Abra Mensagens no quarto, escreva e clique Enviar ou pressione Enter.
A interface tem cabeçalho verde, avatar da personagem, perfil de contato,
balões com cauda, datas, horários, rolagem, indicador de digitação e
histórico local de até 200 mensagens. Mensagens aceitam até 600 bytes.
As respostas são regras provisórias, sensíveis à fome, energia, humor e sono.
O módulo `core/dialogue.lua` é o ponto de integração de um futuro provedor
de IA; a versão atual não usa IA, rede, notificações ou microfone.
Conversas são salvas no mesmo progresso local, sem criptografia.
Um tique indica envio local pendente; dois tiques azuis indicam que o
provedor local respondeu (não são confirmações de uma rede externa).
O seletor de emojis funciona; anexos e chamadas exibem aviso de
indisponibilidade. O botão de figurinhas abre uma grade com dez expressões. A foto de perfil é um recorte do desenho original
em `assets/chat/flurry-avatar.png`. Não há envio de fotos nesta versão.
Jogador e Flurry podem enviar figurinhas estáticas. As mensagens de
figurinha são salvas pelo ID; as respostas locais podem escolher uma
figurinha conforme o contexto e as necessidades. Arte vetorial provisória
é substituível por PNGs em `assets/chat/stickers/` (veja README da pasta).
Figurinhas animadas e importação de pacotes externos ainda não implementadas.
A interface e o comportamento do teclado ainda precisam de teste no
Solar2D Simulator e, futuramente, em Android.

## Arte

Adicione `assets/character.png` com seu desenho completo, sem separar camadas.
Veja `assets/README.md`.

## Estrutura

- `main.lua`: navegação, estado e ciclo de vida.
- `core/needs.lua`: necessidades.
- `core/save.lua`: persistência local.
- `core/chat.lua`: histórico e ciclo das mensagens.
- `core/dialogue.lua`: provedor de respostas provisório.
- `scenes/`: quarto e chat.
- `ui/`: componentes reutilizáveis.
- `tests/`: testes de lógica independentes do motor.

Na raiz, com Lua instalado:

    lua tests/needs_test.lua
    lua tests/chat_test.lua
    lua tests/stickers_test.lua
