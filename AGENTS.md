# THE EYE

Siga o pedido atual. O [README](README.md) reúne o estado do jogo, as pendências e o índice dos guias. O remaster terminou. Preserve o Olho até autorização explícita do usuário.

## Sincronização obrigatória após cada implementação

- **Após cada implementação, inclusive um ajuste de valor, confirme a sincronização no Studio pelo MCP antes da entrega.** Se fizer outra correção, repita a conferência. Essa etapa é dispensável quando a tarefa altera apenas a documentação.
- Siga o [procedimento de sincronização](docs/ARCHITECTURE.md#sincronização). No place correto, em modo Edit, compare o conteúdo completo de cada script afetado com a versão local final. Confira também criações, remoções, renomeações e alterações na cena. Um commit, um build ou o Rojo conectado, por si só, não comprovam a sincronização.
- Se houver divergência, preserve as edições do usuário, corrija a sincronização e confira novamente. Informe na resposta o que verificou. Se algo impedir a conferência, indique o bloqueio e os itens pendentes. Não declare a implementação concluída nem pronta para testar enquanto a sincronização estiver pendente.

## Validação econômica

- **O usuário faz a validação principal no Studio**, incluindo visual, jogabilidade e balanceamento. Economize tempo e cota. Evite testes a cada alteração.
- Ao final da tarefa, revise o diff e faça apenas a checagem local mais barata que esclareça uma dúvida concreta. Para documentação, basta revisar as alterações. Rode um build só quando ele ajudar a verificar a mudança.
- Além da conferência obrigatória de sincronização, use o Studio e o MCP apenas quando solicitado ou necessário. A conferência dispensa playtests e capturas de tela. Evite ciclos de capturas e ajustes.
- Informe brevemente o que conferiu e, quando útil, indique um ou dois pontos para o usuário observar no jogo. Não declare como testado o que ficou para ele.

## Fluxo de trabalho

- Confira `git status`, preserve alterações do usuário e implemente uma entrega jogável por vez. Reaproveite os sistemas existentes. Consulte só os trechos pertinentes dos guias.
- Para estruturas, rotas ou mudanças visuais, inclusive em código, modelos, animações, efeitos e interface, leia a [skill local](.agents/skills/the-eye-art-direction/SKILL.md), a [direção de arte](docs/ART_DIRECTION.md) e a prancha pertinente.
- Edite Luau em `src/`. Antes de sincronizar ou alterar a cena, confirme o place pelo MCP. Preserve as fontes e siga o [procedimento de backup](docs/ARCHITECTURE.md#backup-e-restauração) ao mudar a cena.
- Ao concluir uma entrega jogável, atualize o [estado e as pendências](README.md#estado-e-próximos-passos). Substitua informações superadas. Atualize o guia do assunto se uma regra, um contrato ou um asset mudar. Deixe o histórico no Git, sem criar relatórios por entrega.
- Faça um commit local apenas da entrega. Publicação, uploads, remotos e operações destrutivas exigem autorização explícita.
