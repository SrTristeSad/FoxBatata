# FoxBatata

Jogo 2D em Lua com Solar2D, inicialmente desenvolvido no Windows
com layout vertical para futura distribuição Android.

## Executar no Windows

1. Instale o [Solar2D](https://solar2d.com/).
2. Clone ou baixe este repositório.
3. Abra o Solar2D Simulator e selecione o arquivo `main.lua`.
4. Escolha uma skin vertical de celular no simulador.

A configuração lógica usa 360 × 720 unidades, 60 FPS e escala letterbox.
Uma futura compilação desktop usa janela de 324 × 648; o simulador
usa as dimensões da skin selecionada. Os botões usam eventos tap
para mouse e toque.

## Estado inicial

- Quarto com formas geométricas provisórias.
- Navegação entre quarto e tela de mensagens.
- Sem IA, envio de mensagens, salvamento ou sprite final nesta versão.
- Não exige servidor nem dependências adicionais além do Solar2D.

## Estrutura

- `main.lua`: navegação e inicialização.
- `config.lua`: configuração da área lógica.
- `build.settings`: orientação e janela desktop.
- `scenes/`: ambientes do jogo.
- `ui/`: componentes reutilizáveis.

A arte autoral será adicionada posteriormente, sem necessidade de
separar suas camadas nesta etapa.
