# THE EYE

O remaster do M5.1 está concluído. As cinco entregas são histórico. Siga o pedido atual do usuário sem retomar o plano antigo nem aguardar o playtest para outras implementações. Preserve o Olho até autorização explícita. O retorno do usuário orientará o balanceamento e a passagem ao M6.

## Validação econômica

- **O usuário faz a validação principal no Studio**, incluindo visual, jogabilidade e balanceamento. Economize tempo e cota. Evite testes a cada alteração.
- Ao final da tarefa, revise o diff e faça apenas a checagem local mais barata que esclareça uma dúvida concreta. Para documentação, basta revisar as alterações. Rode um build só quando ele ajudar a verificar a mudança.
- Não abra o Studio, consulte o MCP, inicie playtests ou tire prints por rotina. Use esses recursos se o usuário pedir ou se forem indispensáveis para implementar a mudança ou investigar um problema específico. Limite a verificação ao ponto necessário e evite ciclos de capturas e ajustes.
- Informe brevemente o que conferiu e, quando útil, indique um ou dois pontos para o usuário observar no jogo. Não declare como testado o que ficou para ele.

## Fluxo de trabalho

- Consulte apenas as partes relevantes do [roadmap](docs/ROADMAP.md), do [design](docs/GAME_DESIGN.md) e da [arquitetura](docs/ARCHITECTURE.md). Implemente uma entrega jogável por vez e reaproveite os sistemas existentes.
- Para estruturas, rotas ou mudanças visuais, inclusive em código, modelos, animações, efeitos e interface, leia a [skill local de direção de arte](.agents/skills/the-eye-art-direction/SKILL.md), o guia [Ferrugem e Eclipse](docs/ART_DIRECTION.md) e a prancha pertinente. A HUD atual é provisória.
- Edite Luau em `src/`. Para sincronizar ou alterar a cena, confirme antes o place pelo MCP. Preserve os arquivos de autoria e siga o [procedimento de backup](README.md#backup-e-restauração) ao mudar a cena.
- Registre entregas jogáveis e limitações no roadmap. Confira `git status` e o diff, preserve mudanças do usuário e faça um commit local apenas da entrega. Publicação, uploads, remotos e operações destrutivas exigem autorização explícita.
