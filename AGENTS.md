# THE EYE

Siga o pedido atual. O [README](README.md) reúne o estado do jogo, as pendências e o índice dos guias. O remaster terminou. Preserve o Olho até autorização explícita do usuário.

## Sincronização obrigatória após cada implementação

- **Edite o código nos arquivos de `src/` e sincronize sempre pelo Rojo.** Verifique a conexão com o Rojo e a inicie caso não iniciada. Nunca escreva código de implementação diretamente no Studio, pelo editor, pela barra de comandos ou pelo MCP, salvo ocasiões de testes. Se o Rojo falhar, restabeleça a conexão antes de sincronizar.
- **Antes de cada sincronização, use uma ferramenta local para verificar a sintaxe e detectar erros nos scripts Luau criados ou alterados.** Se o Rojo estiver conectado, desconecte o plugin antes de editar. Corrija os erros e repita a análise após a última mudança, inclusive ajustes de valores. Só sincronize o código validado. Se a verificação estiver bloqueada, informe o motivo e mantenha a sincronização pendente.
- Confirme pelo MCP o place correto em modo Edit e a sincronização do projeto EYE após a última alteração, inclusive ajustes de valores. Dispense a comparação arquivo por arquivo quando o Rojo estiver sincronizado sem pendências.
- Siga o [procedimento de sincronização](docs/ARCHITECTURE.md#sincronização). Preserve edições do usuário e investigue apenas divergências ou falhas concretas. Confira separadamente no Studio as mudanças de cena fora do mapeamento do Rojo.
- Informe o que verificou. Se a sincronização estiver bloqueada, indique o motivo e as pendências. Só declare a implementação concluída ou pronta para testar após a sincronização. Mudanças exclusivas de documentação dispensam sincronização.

## Validação econômica

- **O usuário faz a validação principal no Studio**, incluindo visual, jogabilidade e balanceamento. Economize tempo e cota. Evite testes a cada alteração.
- Revise o diff e informe qual ferramenta usou e o resultado da análise obrigatória. Limite checagens adicionais a dúvidas concretas. Para documentação, basta revisar as alterações. Rode um build só quando ele ajudar a verificar a mudança.
- Além da conferência obrigatória de sincronização, use o Studio e o MCP apenas quando solicitado ou necessário. A conferência dispensa playtests e capturas de tela. Evite ciclos de capturas e ajustes.
- Informe brevemente o que conferiu e, quando útil, indique um ou dois pontos para o usuário observar no jogo. Não declare como testado o que ficou para ele.

## Fluxo de trabalho

- Confira `git status`, preserve alterações do usuário e implemente uma entrega jogável por vez. Reaproveite os sistemas existentes. Consulte só os trechos pertinentes dos guias.
- Para estruturas, rotas ou mudanças visuais, inclusive em código, modelos, animações, efeitos e interface, leia a [skill local](.agents/skills/the-eye-art-direction/SKILL.md), a [direção de arte](docs/ART_DIRECTION.md) e a prancha pertinente.
- Antes de sincronizar ou alterar a cena, confirme o place pelo MCP. Preserve as fontes e siga o [procedimento de backup](docs/ARCHITECTURE.md#backup-e-restauração) ao mudar a cena.
- **O usuário faz manualmente todas as cópias do place.** Quando uma cópia for necessária, informe o caminho absoluto exato de destino, incluindo nome e extensão do arquivo, em formato fácil de copiar. Não baixe, salve ou gere cópias do place por conta própria.
- Ao concluir uma entrega jogável, atualize o [estado e as pendências](README.md#estado-e-próximos-passos). Substitua informações superadas. Atualize o guia do assunto se uma regra, um contrato ou um asset mudar. Deixe o histórico no Git, sem criar relatórios por entrega.
- Faça um commit local apenas da entrega. Publicação, uploads, remotos e operações destrutivas exigem autorização explícita.
