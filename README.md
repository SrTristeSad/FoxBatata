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
- Mensagens: navegação para tela provisória; ainda sem envio nem IA.
- Sem servidor e sem dependências além do Solar2D.

Valores iniciais e taxas são provisórios. A alimentação e higiene serão
implementadas em etapas futuras. A arte do quarto é geométrica, não definitiva.

## Arte

Adicione `assets/character.png` com seu desenho completo, sem separar camadas.
Veja `assets/README.md`.

## Estrutura

- `main.lua`: navegação, estado e ciclo de vida.
- `core/needs.lua`: regras de necessidades independentes do motor.
- `core/save.lua`: persistência local.
- `scenes/`: quarto e chat.
- `ui/`: componentes reutilizáveis.
- `tests/`: testes da lógica de necessidades.

Para testar as regras sem o motor, execute `lua tests/needs_test.lua` a partir
da raiz, com Lua instalado. A interface precisa de testes no Solar2D Simulator.
