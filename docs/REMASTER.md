# THE EYE · Remaster do M5.1

**Comando de continuidade** — “Astra, faça a próxima entrega do remaster.”

Este documento guarda o plano e o ponto de retomada entre conversas. Cada linha é uma entrega jogável. Auditoria, modelagem, integração, correções e documentação fazem parte da entrega correspondente. A numeração abaixo substitui a divisão preliminar em R0–R8.

## Quadro de execução

| Ordem | Resultado jogável | Estado |
| --- | --- | --- |
| 1 | Oficina e avenida como referência de produção, com auditoria do capítulo e biblioteca inicial | Concluída |
| 2 | Casa, bairro e cidade inicial exploráveis | Concluída |
| 3 | Estrada, povoado, paradas e chegada ao viaduto | Pendente |
| 4 | Veículo, recursos, proteção e petrificação integrados | Pendente |
| 5 | Interface, apresentação audiovisual e revisão completa do capítulo | Pendente |

### Retomada

**Próxima entrega · 3, estrada, povoado e viaduto.** Confirme no OLHO 76527856800261 a presença de `TheEyeChapter01.Workshop.CityOpening` (2.542 descendentes), incluindo `Bairro dos Ipês` (1.357), `Oficina e avenida` (507) ao lado de CityOpening e `Lighting.ChapterDuskAuthored`. A [cópia da entrega 2](../assets/places/eye-m5.1-remaster-2.rbxl) inclui as duas montagens e a câmera revisada. Preserve edições posteriores e não reaplique os roteiros.

Parta da [travessia](art/remaster-2/travessia.jpg) e compare os [enquadramentos da cidade](REMASTER_2.md) com a [auditoria da estrada](REMASTER_1.md). As guias da cidade chegam até Z 466. Reaproveite a [biblioteca](../assets/CATALOG.md) e confira a continuidade até o primeiro galão. Preserve os 147 waypoints, as cotas, os volumes e os acessos a pé. Verifique os marcos em movimento até Arrival.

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

Inspeção de 12/12/2026 em Edit e Play solo. [Capturas, posições, limitações de streaming e medições](REMASTER_1.md). As contagens são de partes da cena em Edit, salvo indicação. Baixo, médio e alto estimam o custo adicional de renderização por repetição, luzes, transparência ou geometria. A prioridade é relativa à entrega indicada. Reavaliar ao integrar.

| Família e evidência | Decisão, motivo e reúso | Dependência e custo | Entrega · prioridade |
| --- | --- | --- | --- |
| [Garagem](art/remaster-1/antes-frente.jpg), fachada e encaixes | Refinada no Studio. O beiral sumia no escuro. Marquise com chanfro, placa e ferragens reutilizáveis. | Vãos originais e saída do carro. 57 partes de fachada adicionadas. | 1 · alta |
| [Bancada](art/remaster-1/bancada.jpg), estoque, eletricidade e máquinas | Preservar recado e estante. Equipar a baia vazia com compressor, enrolador, pneus e barra pintada. Clonar nas oficinas. | Painel e calhas existentes, 159 partes incluindo canaleta, só dois volumes sólidos. | 1 · alta |
| [Avenida](art/remaster-1/antes-volante.jpg), postes, calçadas e vegetação | Substituir a repetição de bordas lisas por módulos de guia, fiação e margem. Reusar luminárias e cercas. | Travessia e eixo livre. 250 partes e uma luz adicional. | 1 · alta |
| [Casa](art/remaster-1/casa.jpg), mobília e recados de CityOpening | Refinar no Studio. Cama e mesa comprimem a câmera. Reusar batentes, pés, gavetas e pintura em casas e pensão. | Escala 1,3, R6, janela e ReadCityRecord. Médio por interior repetido. | 2 · alta |
| [Bairro](art/remaster-1/bairro.jpg), comércio e telhados | Substituir panos cegos de tijolo por módulos de reboco, beirais e telhas. Variar reparos e preservar aberturas. | CityOpening tinha 1.184 descendentes. Custo alto se repetir telha individual. | 2 · alta |
| [Praça, bancos, avisos e travessia](art/remaster-1/travessia.jpg) | Refinar no Studio. Dar continuidade ao passeio e destacar a evacuação com placas esmaltadas e bancos modulares. | Cruzamento, luminárias e cabos já alinhados. Médio. | 2 · média |
| [Pista e acostamentos](art/remaster-1/ultimo.jpg) | Preservar topo plano. Refinar recape, juntas e sinalização modular nos trechos nus. | Road tem 368 partes. 147 waypoints, sondas de FreeDrive. Médio pela extensão. | 3 · alta |
| [Relevo, cortes e flora](art/remaster-1/bairro.jpg) | Preservar Terrain. Combinar massas maiores de ardósia, copas cúbicas e piteiras. Reduzir cascalho redundante apenas após comparar à distância. | Landscape tem 1.856 partes. Alto se copiar densidade urbana pelo vale. | 3 · média |
| [Primeiro posto](art/remaster-1/posto.jpg), casas, caixa d’água e petrificados do [povoado](art/remaster-1/povoado.jpg) | Substituir caixas lisas por módulos da cidade e oficina. Refinar caixa d’água e silhuetas dos moradores no Studio. | PetrifiedVillage tem 31 partes. Preservar acesso a Fuel e letreiros. Médio. | 3 · alta |
| [Abrigo e soleira](art/remaster-1/abrigo.jpg) | Refinar cobertura aberta e placa para distinguir a proteção parcial do campo. Reusar pilares e pintura. | PartialShelterVolume e acesso à melhoria. Baixo. | 3 · alta |
| [Posto final e viaduto](art/remaster-1/chegada.jpg) | Refinar no Studio com vãos repetidos e posto reconhecível. Testar o pilar central que encobre a direção do Olho na chegada. | ViaductAscent tem 21 partes. Arrival e cota da pista. Médio. | 3 · alta |
| [Galões](art/remaster-1/posto.jpg) e [melhoria](art/remaster-1/abrigo.jpg) | Refazer como módulos nativos com alça, X, tampa e bobina. Diferenciar a peça de gerador do bloco azul à distância. | ChapterIdentity, quatro âncoras de combustível, GeneratorUpgrade e prompts. Baixo. | 4 · alta |
| [Campo](art/remaster-1/acordado.jpg), [pedra R6](art/remaster-1/pedra.jpg) e caminhada | Preservar sincronização. Refinar no Studio contorno em espera, brilho contínuo ativo e tom da ardósia sob luz quente. Reusar no ambiente. | ChapterSignals, ChapterWalk, Petrification e volumes reais. Médio por avatar e transparência. | 4 · alta |
| [HUD, prompts e registros](art/remaster-1/leitura.jpg), efeitos e som | Refinar instrumentos com a linguagem da placa. O painel cobre a margem esquerda. Separar avisos, motor e ambiência. | Estados reais, reinício e dispositivos. Médio por camadas e áudio simultâneo. | 5 · alta |
| [Olho e tempestade](art/remaster-1/acordado.jpg) | Preservar. A fenda e a busca são reconhecíveis. [Comparação das três alternativas](REMASTER_1.md#avaliação-do-olho). | Cliente, câmera e PhaseEnd. Nenhum acréscimo ao modelo. | 1 · avaliação concluída |

### Veículo por componente

[Traseira](art/remaster-1/depois-bocal.jpg) · [Frente](art/remaster-1/fachada-carro.jpg) · [Assentos](art/remaster-1/embarque.jpg) · [Em movimento](art/remaster-1/conducao.jpg). Entrega 4. Bodywork tem 66 MeshParts no Studio. A [fonte local](../assets/vehicles/model-salvage-car.mjs) gera 18 malhas e 19.960 triângulos no GLB. Priorizar reúso das malhas existentes. Qualquer reimportação com upload depende de autorização.

| Componentes em Bodywork | Decisão e potencial de reúso | Encaixe, custo estimado e prioridade |
| --- | --- | --- |
| Chassi e para-choques, capô e frente em cunha | Preservar a silhueta baixa. Refinar chapas e desgaste nas extremidades no Studio com ferragens da oficina. | Chassis e sondas. Baixo · média |
| Quatro caixas de roda e quatro rodas | Preservar giro e pivôs. Refinar sulco e cubo só se houver ganho em movimento. Replicar por eixo. | FreeDrive e curso de giro. Alto se multiplicar gomos · alta |
| Bancos do piloto e passageiro, santo-antônio e estribos | Preservar aberta a linha de embarque. Refinar cintas e apoios em pares. | DriverSeat, PassengerSeat e cabeça R6. Baixo · alta |
| Painel e volante | Refinar no Studio a leitura durante a curva, com escala de instrumento da oficina. | Pose do piloto e comando de direção. Baixo · média |
| Motor exposto | Refinar com aletas, correia e movimento articulado. Reusar a linguagem do compressor. | Folga do capô e estado de movimento. Médio · média |
| Tanque compartilhado e tampa | Preservar tampa dourada e posição. Refinar cintas e repetir o latão no galão para reduzir dependência do texto. | FuelFiller e transferência. Baixo · alta |
| Gerador do campo | Refinar ventilação e conexão com a melhoria. Distinguir do tanque mesmo sem cor e repetir peças na bancada. | Pivô, estado de energia e instalação. Médio · alta |

## Biblioteca de produção

A partir das primeiras peças, mantenha o catálogo em `assets/CATALOG.md`. Organize por família em `assets/`, preservando caminhos existentes. Combine a skill de direção artística com as skills pertinentes de Blender, modelagem, UV, materiais, animação, exportação e revisão. Use medidas reais do Studio.

Guarde fontes editáveis, exportações, texturas e prévias pertinentes. Registre nome, variações, escala, orientação, pivôs, encaixes, materiais compartilhados, UVs, resolução, densidade de geometria, colisões, níveis de detalhe quando úteis, origem, licença, identificadores disponíveis e instruções de integração. Diferencie modelo local, modelo integrado e modelo verificado. Reutilize malhas e materiais onde houver ganho. Preserve os originais até validar as substituições.

## Verificações comuns

- Siga o [fluxo do projeto](../README.md). Use cópias de trabalho para experimentos de risco. Confirme o place pelo MCP antes de sincronizar ou alterar a cena. Publicações, uploads, operações remotas e destrutivas exigem autorização explícita. Sem autorização de upload, preserve os arquivos locais e registre a integração pendente.
- Preserve os contratos de gameplay, parâmetros do ciclo, economia, velocidade e dificuldade. Mantenha o código em `src/`. Confira build do Rojo, console e integração no Studio. Uma renderização externa sozinha não comprova a integração.
- Compare capturas antes e depois com a câmera de jogo, iluminação do capítulo e estados relevantes. Observe silhueta, proporções, texturas, sombras, encaixes, colisões, contraste, navegação e desempenho. Corrija e repita os testes afetados. Registre o que foi medido e o que continua sem verificação.
- Guarde a cópia recuperável de mudanças relevantes da cena e documente sua relação com o código. Só encerre a entrega quando seu resultado jogável estiver integrado e verificado.
