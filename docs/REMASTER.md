# THE EYE · Remaster do M5.1

**Comando de continuidade** — “Astra, faça a próxima entrega do remaster.”

Este documento guarda o plano e o ponto de retomada entre conversas. Cada linha é uma entrega jogável. Auditoria, modelagem, integração, correções e documentação fazem parte da entrega correspondente. A numeração abaixo substitui a divisão preliminar em R0–R8.

## Quadro de execução

| Ordem | Resultado jogável | Estado |
| --- | --- | --- |
| 1 | Oficina e avenida como referência de produção, com auditoria do capítulo e biblioteca inicial | Pendente |
| 2 | Casa, bairro e cidade inicial exploráveis | Pendente |
| 3 | Estrada, povoado, paradas e chegada ao viaduto | Pendente |
| 4 | Veículo, recursos, proteção e petrificação integrados | Pendente |
| 5 | Interface, apresentação audiovisual e revisão completa do capítulo | Pendente |

### Retomada

Ainda não há execução do remaster. Comece pela inspeção do capítulo no Studio e prossiga até a oficina jogável na mesma entrega. O [README](../README.md) identifica a cópia de recuperação anterior ao remaster. Confira o estado atual do place antes de assumir que corresponde à cópia.

**Decisão sobre o Olho** — Preservar a implementação atual. A avaliação acontece na entrega 1. Uma mudança exige aprovação explícita do usuário. A ausência de decisão mantém o Olho atual e permite concluir as cinco entregas.

## Como executar cada pedido

1. Leia [AGENTS.md](../AGENTS.md), o quadro e a retomada. Confira Git, [roadmap](ROADMAP.md), [design](GAME_DESIGN.md), [arquitetura](ARCHITECTURE.md) e [fluxo de trabalho](../README.md). Na primeira entrega, consulte também o [histórico do Studio](STUDIO_HISTORY.md). Use a [skill de direção artística](../.agents/skills/the-eye-art-direction/SKILL.md), o [guia](ART_DIRECTION.md) e as pranchas do [mundo](art/ferrugem-e-eclipse.png) e da [interface](art/interface.png).
2. Retome a linha **Em andamento** ou selecione a primeira **Pendente**. Marque-a **Em andamento** e registre o alvo antes de iniciar a produção. Confira o que já existe em disco e no Studio, inclusive alterações sem commit. Se a conversa anterior terminou abruptamente, recupere o progresso pelo diff, pelo histórico e pela cena. Evite refazer etapas já verificadas.
3. Execute o conjunto inteiro com autonomia. Decida ferramentas, materiais, variações e composição dentro da direção aprovada. Mostre comparações úteis. Não pare após o diagnóstico, um modelo isolado ou uma prévia. Não avance para outra linha no mesmo pedido.
4. Se houver bloqueio real, agrupe as autorizações necessárias e continue o trabalho independente da mesma entrega. Quando precisar interromper, mantenha a linha **Em andamento**. Substitua a nota de retomada pelo que já funciona, caminhos de fontes e cópias, estado da cena, testes feitos, pendências, bloqueio e próxima ação concreta. Preserve a decisão sobre o Olho. Se possível, salve o progresso antes de uma interrupção por cota.
5. Ao satisfazer os critérios da linha e as verificações comuns, marque **Concluída**, atualize a retomada para a próxima linha e registre resultados, evidências e limitações no roadmap. Revise o diff, preserve o trabalho alheio e faça commit local. Informe ao usuário como observar o resultado, o commit e o próximo objetivo. Após a quinta linha, encerre o remaster e aguarde o playtest do usuário. Mantenha o M6 e o balanceamento fora deste fluxo.

## 1 · Oficina e avenida de referência

**Auditar e produzir na mesma entrega.** Confirme via MCP o place `76527856800261`, identifique uma cópia recuperável antes das mudanças estruturais e capture o estado inicial do capítulo a pé, dirigindo e em vistas gerais. Inclua interiores, pontos de interação, ambiente, animações, efeitos e HUD. Registre condições e medidas disponíveis de desempenho para comparação final.

Preencha a seção **Auditoria de modelos** abaixo com o que encontrar. Apresente a avaliação e prossiga com a produção. Comece a biblioteca com peças reais da oficina e da avenida. Defina o padrão de escala, chanfros, materiais, desgaste, vegetação, bruma e iluminação com a fachada, o interior, equipamentos, sinalização e trecho de rua adjacente. Compare com a prancha e refine até que a região sirva de referência para o restante do mapa.

**Verificação.** Caminhe pela oficina, identifique o carro e o bocal, embarque e saia pela avenida. Compare antes e depois pelos mesmos ângulos, inclusive dirigindo. Confira a leitura dos equipamentos, acessos, luzes e horizonte durante o ciclo.

**Avaliação do Olho.** Com a oficina pronta, compare em capturas reais as três fases e avalie preservar, refinar o acabamento ou reconstruir. Explique coerência, imponência, legibilidade, originalidade e custo de cada opção. Use estudos separados se necessário. Registre a recomendação. Sem autorização específica, conserve geometria, materiais, íris, pupila, pálpebras, veios, animação, expressão, comportamento e posicionamento. Ajuste o ambiente para manter sua leitura.

## 2 · Casa e cidade inicial

Aplique a referência à casa, abertura pela janela, interiores, imóveis exploráveis, comércio, praça, ruas, calçadas e mobiliário urbano. Reutilize módulos com variações de cor, reparos e desgaste. Preserve a história da evacuação, os registros dos moradores, a escala R6 e a ligação com a oficina.

**Verificação.** Teste o nascimento, a introdução e a opção de pular. Percorra a casa, leia recados, atravesse a praça e chegue ao carro. Confira portas, colisões, câmera, iluminação interna, acesso aos registros e transição para a avenida.

## 3 · Estrada, povoado e viaduto

Trate o percurso inteiro como uma paisagem contínua. Integre asfalto, acostamentos, relevos, cortes de rocha, árvores, vegetação, petrificação ambiental, casas, postos, abrigo, último galão, sinalização e viaduto. Reaproveite a biblioteca. Preserve a estrada plana, as paradas, os caminhos a pé, os recursos e a chegada. Reserve o horizonte para o Olho nos trechos abertos.

**Verificação.** Dirija da oficina ao posto final, avalie marcos na velocidade atual, pare no povoado e alcance os recursos e o abrigo a pé. Confira visibilidade, emendas, obstáculos, orientação de retorno, limite do abrigo e disparo da vitória.

## 4 · Veículo, recursos e fenômenos

Execute as decisões da auditoria para o carro e seus componentes, galões, tanque, motor, gerador e melhoria. Finalize materiais, animações mecânicas e sinais visuais e sonoros de coleta, transporte, transferência, instalação, exposição e recuperação. Integre o campo e a petrificação ao mundo e ao avatar R6. Preserve assentos, pivôs, rodas, prompts, volumes e estados do servidor.

**Verificação.** Teste embarque, condução, ré, coleta, abastecimento e melhoria. No ciclo real, compare exposição direta, abrigo parcial e campo ativo. Verifique perda e restauração de energia, acúmulo de pedra, derrota e reinício. O botão de teste visual do Olho não reproduz esses estados de gameplay.

## 5 · Interface e revisão do capítulo completo

Redesenhe a HUD provisória, prompts, objetivos, registros, avisos, transições e desfechos. A prancha orienta aparência. Defina composição, hierarquia, dados e posições conforme as decisões do jogador. Preserve a leitura da estrada e do Olho. Integre animações, ambiência, motor, alertas e demais efeitos. Uniformize as regiões, corrija inconsistências levantadas na auditoria e finalize o catálogo.

**Verificação.** Confira tela pequena e desktop, direção e exploração, vitória, derrota e reinício. Faça a conferência técnica solo e com dois clientes, incluindo estados compartilhados. Compare as mesmas vistas e condições de desempenho da entrega 1. Corrija regressões, confira a recuperação da cena e apresente o antes e depois e um roteiro curto para o playtest completo do usuário.

## Auditoria de modelos

Preencher na entrega 1 por família observada. Para cada família, registre localização e evidência, problema, decisão, justificativa artística e técnica, potencial de reúso, prioridade, custo de desempenho estimado ou medido, dependências e entrega responsável. Atualize a decisão quando a integração trouxer evidência nova.

Classifique entre preservar, refinar no Studio, remodelar no Blender, combinar Studio e Blender, substituir por módulos reutilizáveis ou propor remoção de redundância. Avalie o carro por componente. Considere arquitetura e encaixes, mobiliário urbano e doméstico, oficina, máquinas, natureza, rochas, objetos de gameplay e tudo mais que aparecer na inspeção. Compare ganho de silhueta e acabamento na câmera real, frequência de uso, facilidade de edição, colisões e custo de renderização.

## Biblioteca de produção

A partir das primeiras peças, mantenha o catálogo em `assets/CATALOG.md`. Organize por família em `assets/`, preservando caminhos existentes. Combine a skill de direção artística com as skills pertinentes de Blender, modelagem, UV, materiais, animação, exportação e revisão. Use medidas reais do Studio.

Guarde fontes editáveis, exportações, texturas e prévias pertinentes. Registre nome, variações, escala, orientação, pivôs, encaixes, materiais compartilhados, UVs, resolução, densidade de geometria, colisões, níveis de detalhe quando úteis, origem, licença, identificadores disponíveis e instruções de integração. Diferencie modelo local, modelo integrado e modelo verificado. Reutilize malhas e materiais onde houver ganho. Preserve os originais até validar as substituições.

## Verificações comuns

- Siga o [fluxo do projeto](../README.md). Use cópias de trabalho para experimentos de risco. Confirme o place pelo MCP antes de sincronizar ou alterar a cena. Publicações, uploads, operações remotas e destrutivas exigem autorização explícita. Sem autorização de upload, preserve os arquivos locais e registre a integração pendente.
- Preserve os contratos de gameplay, parâmetros do ciclo, economia, velocidade e dificuldade. Mantenha o código em `src/`. Confira build do Rojo, console e integração no Studio. Uma renderização externa sozinha não comprova a integração.
- Compare capturas antes e depois com a câmera de jogo, iluminação do capítulo e estados relevantes. Observe silhueta, proporções, texturas, sombras, encaixes, colisões, contraste, navegação e desempenho. Corrija e repita os testes afetados. Registre o que foi medido e o que continua sem verificação.
- Guarde a cópia recuperável de mudanças relevantes da cena e documente sua relação com o código. Só encerre a entrega quando seu resultado jogável estiver integrado e verificado.
