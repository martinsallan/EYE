# Arquitetura e Studio

[Início](../README.md) · [Sincronização](#sincronização) · [Backup e restauração](#backup-e-restauração) · [Sistemas](#mapa-dos-sistemas) · [Cena](#contratos-da-cena)

O projeto usa o place **EYE / OLHO** de ID `76527856800261`. A cena persistente fica no Studio. A [configuração do Rojo](../default.project.json) define três pastas de código e preserva as demais instâncias dos serviços pais.

| Fonte | Destino | Responsabilidade |
| --- | --- | --- |
| [`src/shared`](../src/shared/) | `ReplicatedStorage.TheEyeShared` | Configuração e módulos acessíveis ao cliente. |
| [`src/server`](../src/server/) | `ServerScriptService.TheEyeServer` | Regras e estado da partida. |
| [`src/client`](../src/client/) | `StarterPlayer.StarterPlayerScripts.TheEyeClient` | Controles, câmera, interface, som e apresentação. |
| [`src/studio`](../src/studio/) | Execução manual no modo Edit | Autoria e montagem da cena. Os scripts podem substituir estruturas existentes. |

O EYE usa **Somente R6** nas configurações de avatar da experiência. O Studio confirmou `Humanoid.RigType` como `R6` no nascimento do personagem. Para reproduzir a configuração em outra experiência, use **Arquivo → Configurações de avatar → ⋯ → Somente R6**.

## Sincronização

Os arquivos em `src/` são a fonte de toda implementação, correção ou ajuste de valor. Crie, edite, renomeie e remova scripts do jogo nos arquivos do projeto. Aplique essas mudanças ao Studio exclusivamente pelo Rojo. Nunca escreva código diretamente no Studio nem altere `Source` pelo MCP, mesmo se a conexão falhar. Os roteiros de montagem em `src/studio/` ficam fora do mapeamento e também devem ser escritos nos arquivos locais.

1. Na raiz, use Git e Rokit. O [rokit.toml](../rokit.toml) fixa o Rojo em 7.6.1 e o Luau LSP em 1.69.0. Use `rokit install` para instalar as ferramentas. Se precisar instalar o plugin, execute `rojo plugin install` e reabra o Studio.
2. Abra o EYE ou uma cópia de trabalho. Confirme o place pelo MCP antes de sincronizar ou editar a cena. A configuração também aceita o ID zero para cópias locais. Nesse caso, confira o arquivo aberto.
3. Se o Rojo já estiver conectado, desconecte o plugin antes de editar os arquivos mapeados para evitar a sincronização automática de código em construção.
4. **Antes de sincronizar**, execute `pwsh -NoProfile -File ./tools/check-luau.ps1` na raiz. O [verificador](../tools/check-luau.ps1) analisa todo o `src/`, inclusive os roteiros manuais. Para limitar a análise, passe os caminhos de todos os arquivos ou diretórios afetados após o nome do script. O verificador baixa as definições do Roblox na primeira execução, valida o SHA-256 e gera o mapa do Rojo em `build/`. O Luau LSP usa esses arquivos para verificar a sintaxe, os tipos e as referências entre módulos sem executar o jogo.
5. Confira o código de saída em `$LASTEXITCODE`. Zero indica que a análise passou, mas ainda pode haver avisos. Revise os diagnósticos, corrija os erros e repita a análise da versão final após qualquer ajuste. Se a ferramenta falhar, resolva a falha ou use outra equivalente antes de sincronizar. Revisão visual, `git diff --check` e `rojo build` não substituem essa análise.
6. Se o servidor do projeto ainda não estiver ativo, execute `rojo serve default.project.json --address 127.0.0.1 --port 34876`. Use um servidor por porta. Se o Studio não alcançar o servidor da sandbox, use um terminal local do Windows.
7. No plugin Rojo, conecte a `localhost:34876`, confira o projeto EYE e revise a prévia. O Rojo gerencia todos os filhos das três pastas mapeadas. Preserve qualquer edição local antes de aceitar.

### Conferência após a última alteração

1. Pelo MCP, confirme o place em **Edit** e o painel do Rojo conectado ao projeto EYE da raiz correta, sem erro ou sincronização pendente. Isso basta para o código mapeado. Dispense a comparação arquivo por arquivo. Não encerre uma partida do usuário sem autorização.
2. Se houver falha, confira o servidor, a porta e o plugin. Preserve edições exclusivas do Studio antes de reconciliar os itens divergentes pelo Rojo. Verifique novamente a sincronização. Se persistir o bloqueio, indique o que falta conforme o [AGENTS.md](../AGENTS.md).
3. Confira separadamente pelo MCP as instâncias e propriedades alteradas na cena. Os roteiros de `src/studio/` são manuais. Evite reexecutar montagens durante a conferência.

Para uma checagem de empacotamento, crie a pasta `build/` se necessário e rode `rojo build --output build/EYE-code.rbxlx`. Esse arquivo contém só a árvore do Rojo.

## Backup e restauração

**Cópia para migração** · [EYE / OLHO, 16/12/2026](../assets/places/eye-migracao.rbxl). Para continuar em outro computador, abra uma cópia desse arquivo no Studio e sincronize o código atual da branch `main` pelo Rojo.

**Cena de referência** · [Escultura v03](../assets/places/escultura-v03.rbxl) · etapa 4, com o código da revisão `2352194`.

A cena de referência ainda traz o veículo anterior. Se faltar `ReplicatedStorage.Escultura`, importe o [GLB v03](../assets/escultura/escultura-v03.glb) com rig personalizado, escala Stud e textura. Mova o modelo inteiro para esse caminho fora das pastas Rojo. Confira `RootPart.Origin`, 21 ossos, nove malhas articuladas e a [altura visível](../assets/CATALOG.md#escultura). Não deixe outra instância no Workspace.

1. Abra uma **cópia** do RBXL. Ela já inclui oficina, cidade, estrada, povoado, loja do posto, saída sob o viaduto, terreno e iluminação. Evite repetir as montagens de `src/studio/` ou sobrepor os modelos do catálogo.
2. Siga a [sincronização](#sincronização) com o código da revisão desejada. Para obter o jogo atual, use o código atual do Git. Se faltar o atributo `Vehicle.PickupV01`, insira o modelo Roblox `107528246548424` em `ServerStorage.EyePickupV01` e mantenha a carroceria antiga em `Vehicle.Bodywork`. Depois da sincronização, execute [MountChapterVehicle](../src/studio/MountChapterVehicle.luau) uma vez em Edit. [ChapterIdentity](../src/server/ChapterIdentity.luau) copia as malhas do pacote, corrige escala, cores, vidro e eixos e reserva a carroceria anterior em `ServerStorage.SalvageBody` para a sucata. Se o pacote estiver presente e a montagem ainda não tiver sido feita, o servidor também pode montá-la na partida. Os suportes, as luzes, a interface e o áudio são completados em execução.
3. Ao recuperar uma cena, confira a presença de `Workspace.TheEyeChapter01`, do terreno e das três pastas de código. Uma versão salva do EYE no Studio também serve como base se contiver as montagens.

### Escultura em execução

- [Survival](../src/server/Survival.luau) mantém um único [controlador](../src/server/Sculpture.luau) por partida. Os Petrificados atualizam primeiro. Só o servidor seleciona alvos, desloca a raiz, escolhe uma mão e aplica a queda. O cliente pede a última pose por `SculpturePose`, inclusive na entrada tardia.
- [SculptureRoute](../src/server/SculptureRoute.luau) lê uma vez os volumes estáticos retangulares `EyeShelter` do capítulo, com a base no piso e as faces alinhadas às paredes. Varre a 5 studs do chão em intervalos de até meio stud e diferencia portas e janelas pela passagem a 1,8. Aceita vãos a partir de 3,5 studs. Sonda cobertura e recuo do corpo, tenta posições laterais e calcula desvios pelas quinas. A rota usa a geometria de colisão, inclusive do carro. Construções irregulares ou de vários pisos exigem revisão desses pressupostos.
- [SculptureGait](../src/server/SculptureGait.luau) alterna diagonais, atrasa o apoio traseiro e amostra piso, normal e espaço dos dedos. O servidor envia base, olhar, inclinações, quatro apoios e eventos de contato em até 18 atualizações/s. Ao fechar, envia a última amostra e interrompe o avanço. O próximo ciclo recolhe golpes interrompidos.
- [SculptureRig](../src/shared/SculptureRig.luau) resolve segmentos de comprimento fixo. Ao preparar o golpe em uma abertura, o servidor tenta o eixo e as laterais com as duas mãos, interrompendo a busca no primeiro caminho livre. Resolve apenas o braço consultado e confere o volume dos segmentos e a trajetória da mão durante o avanço. Um obstáculo pode cancelar a tentativa.
- [Cliente](../src/client/Sculpture.client.luau) interpola os apoios no mundo e calcula os quatro membros em `PreSimulation`. Calibra o eixo pelo pescoço e aplica os deltas em `Bone.Transform`. A cópia local não participa da física. A frequência diminui com a distância. O [áudio](../src/client/SculptureAudio.luau) combina sons locais do Roblox com equalização e alturas diferentes no peito e nos apoios. Poeira breve acompanha o impacto próximo, sem deslocar a câmera.

### Perseguição veicular

- [SculptureChase](../src/server/SculptureChase.luau) mede o deslocamento aceito pelo servidor, estima aceleração e curva e prevê até 0,82 s. Reavalia desvios por tempo, mudança do destino e bloqueio. Usa a mesma raiz e navegação da caça a pé. Os parâmetros ficam em `CycleConfig.Chapter.Chase`. A frequência cai para até 9 Hz com alvo conhecido além de 135 studs e sem golpe a pé.
- [SculptureGrip](../src/server/SculptureGrip.luau) calcula os apoios locais nas bordas da caçamba e o acesso lateral pelo banco. Confere IK, chão, obstáculos, trajetória e distância ao ocupante. A carroceria decorativa exige volumes aproximados para laterais, teto e vãos das janelas. Ao trocar o modelo, revise `fittings` e `bodyClear`. A v03 mantém os dedos solidários à palma.
- `Vehicle.GripCount` limita a velocidade à frente no FreeDrive enquanto o Olho está acordado. `GripRight` e `GripLeft` indicam pressões restantes. [ChaseHud](../src/client/ChaseHud.luau) envia `SurvivalAction("Pry", lado)` com 1 para direita e 2 para esquerda. O servidor confere passageiro, condição, fase, mão e intervalo. A captura usa a mesma incapacitação e saída do banco da sobrevivência.
- A pose inclui o pivô do carro durante a perseguição para compensar a diferença de replicação perto do contato. Ao fechar, o servidor zera os apoios no veículo e envia a última pose em coordenadas mundiais. A Escultura não tem vínculo físico com o chassi. O reinício descarta a pose e a apresentação local.

### Cópias manuais do place

O usuário faz todas as cópias do place manualmente, inclusive backups e cópias de trabalho. A IA não deve automatizar o download, o salvamento ou a criação dessas cópias.

1. Antes de alterar dados exclusivos do Studio, confira se já existe uma cópia recuperável. Se precisar de uma nova, informe ao usuário o caminho absoluto de destino em uma linha de código pronta para copiar. Resolva o caminho a partir da raiz real do projeto e inclua pasta, nome e extensão. Escolha um nome livre para preservar as cópias anteriores.
2. Para o place remoto, o usuário escolhe **Arquivo → Baixar uma cópia**. Em uma sessão local, o usuário salva a cópia em arquivo. Aguarde a cópia antes de prosseguir com alterações que dependam dela.
3. Após uma mudança relevante na cena, indique o caminho absoluto do novo arquivo em `assets/places/`. Só atualize o link de referência e a revisão do código após confirmar que o usuário salvou a cópia.

Preserve as fontes e exporte modelos reutilizáveis separadamente. Registre as dependências no [catálogo](../assets/CATALOG.md).

## Mapa dos sistemas

| Assunto | Onde começar | Regra a preservar |
| --- | --- | --- |
| Partida | [Transport](../src/server/Transport.server.luau) e [CycleConfig](../src/shared/CycleConfig.luau) | O servidor coordena ciclo, combustível, coleta, exposição e recuperação individual. Valida estado, proximidade e frequência. O capítulo usa galões reutilizáveis. A pista técnica mantém a coleta original. |
| Direção | [ChapterDrive](../src/client/ChapterDrive.client.luau) e [FreeDrive](../src/server/FreeDrive.luau) | O cliente envia comandos. O servidor valida o piloto, controla aceleração, frenagem e ré, ajusta o chassi com quatro sondas e cobra pela distância real. |
| Veículo e recursos | [ChapterIdentity](../src/server/ChapterIdentity.luau), [FuelService](../src/server/FuelService.luau) e [VehicleEffects](../src/client/VehicleEffects.luau) | Separe a malha visual dos assentos, colisões, volumes e pontos de interação. |
| Abertura e leitura | [CityOpening](../src/client/CityOpening.luau) e [CityRecords](../src/client/CityRecords.client.luau) | Preserve o trajeto da câmera, a visão do Olho e os recados do bairro. |
| Alertas e interface | [CycleHud](../src/client/CycleHud.client.luau), [Instruments](../src/client/Instruments.luau) e [RoadAudio](../src/client/RoadAudio.luau) | Use o estado replicado, emita um sinal por evento e preserve o áudio de direção durante a abertura. |
| Proteção e pedra | [Transport](../src/server/Transport.server.luau) e [Petrification](../src/client/Petrification.client.luau) | A apresentação acompanha os limites e valores calculados pelo servidor. |
| Sobrevivência | [Survival](../src/server/Survival.luau), [SurvivalHud](../src/client/SurvivalHud.luau) e [RescueReach](../src/shared/RescueReach.luau) | O servidor guarda a condição por UserId até o fim da viagem. Revalida alcance, passagem, participantes e tempo. A HUD exibe o prazo do servidor e acompanha um aliado por câmera e foco de streaming. |
| Olho | [ColossalEye](../src/client/ColossalEye.luau) e [SkyEyeModel](../src/client/SkyEyeModel.luau) | A direção aponta para além do viaduto. `EyeState` e `PhaseEnd` sincronizam pálpebras, olhar e pupila. O cliente compõe a fenda, o branco, a tempestade e os veios nos módulos `SkyEye*`. |

## Contratos da cena

### Petrificados

[StoneRoutes](../src/server/StoneRoutes.luau) descreve cada estabelecimento de piso plano em coordenadas locais do interior. Registre centro, saídas além da proteção com folga para dois corpos, pontos de passagem nos dois lados das portas e quinas, habitantes com direção e pose e limite por abertura. O ponto do sentado corresponde ao espaço de levantar, 2,05 studs atrás do assento. Confira os corredores com uma caixa de 2,35 × 4,45 × 2,35 studs.

[Petrified](../src/server/Petrified.luau) escolhe alvos e traça o caminho mais curto entre trechos livres. Revalida o chão e a passagem em movimento. O segundo corpo segue o rastro do primeiro. O servidor replica os centros com a tag `StoneResident`. [StoneResidents](../src/client/StoneResidents.client.luau) articula os corpos e toca os sons locais. Tudo é criado em execução. `SurvivalAction` recebe `Defend` sem alvo escolhido pelo cliente. `Struggle` conta a fuga desde zero, e sua ausência indica que o jogador está solto. `DownCause` continua reservado à incapacitação.

### Elementos do capítulo

Em `Workspace.TheEyeChapter01`, preserve as seguintes referências.

- **Percurso** — `WorkshopSpawn` marca o nascimento. `Route.Waypoints` define o traçado. `Route.Arrival` é a referência de posição do viaduto para a montagem e as dicas. `ViaductAscent.Saída do posto` prolonga o asfalto por 96 studs. A partida permanece ativa após a passagem.
- **Recursos** — `Route.Resources.Fuel` contém marcadores estáticos. O capítulo usa o nome e a pose para [iniciar galões](#combustível-do-capítulo). `FuelAmount` e `Label` pertencem ao sistema anterior.
- **Abrigos** — marque cada volume interno com a tag `EyeShelter`. Use partes ancoradas e invisíveis, sem colisão, toque, consulta ou sombra, sob a cena ativa. O servidor reúne os volumes no início e testa a posição de `HumanoidRootPart` nos eixos locais de cada um. Para plantas irregulares, combine volumes. Alinhe os limites às soleiras e exclua pátios e telhados. A loja usa `ViaductAscent.ArrivalStation.Interior`.
- **Estado individual** — `Exposure` no personagem vale `Shelter` no interior, `Open` durante a exposição, `Down` na incapacitação e `Safe` no restante. `Petrification` varia de 0 a 1. A recuperação restaura a velocidade original. `Player.DownCause` identifica a queda. O servidor chama `survival.incapacitate(player, cause)` com `Stone` ou `Reset`. A causa `Sculpture` bloqueia a recuperação até o primeiro fechamento quando aplicada durante a abertura.
- **Partida** — `Vehicle.MatchState` passa de `Ready` a `Active` na primeira aceleração. Em `Defeat`, o evento `SurvivalAction` aceita `Restart`. O servidor passa por `Resetting`, incrementa `Round` e volta a `Ready`. O retorno usa o pivô inicial do carro. `WorkshopSpawn` fica na casa da introdução.
- **Resgate** — `SurvivalAction` recebe `Begin`, `Cancel` e `Finish`. O servidor publica `RescueEnd` para quem ajuda e `HelpEnd` para a vítima. A conclusão exige a confirmação do cliente e o prazo vencido no servidor. `AutoEnd` e `GraceEnd` usam o mesmo relógio de servidor. A trilha técnica não instala esse sistema.
- **Veículo** — mantenha o pivô do chassi a 0,55 stud do chão entre os eixos. Os quatro modelos com atributo `Wheel` fornecem as sondas de `FreeDrive`. `DriverSeat` e `PassengerSeat` usam prompts nos attachments `Entry` em execução. `Survival` procura piso livre ao sair ou cair. `Vehicle.Bodywork` contém a carroceria. O servidor usa `FuelFiller`, alinhado à tampa dourada, para o prompt e a validação de distância.
- **Iluminação** — o atributo `Lighting.ChapterDuskAuthored` preserva a luz autoral durante a partida.

### Direção e suspensão

[FreeDrive](../src/server/FreeDrive.luau) mantém a trajetória no servidor. A cada proposta de deslocamento, lê o piso e o material sob os quatro cubos, verifica as normais e testa dois volumes com varredura e sobreposição. Na escala de 85%, a proteção da carroceria começa a 2,55 studs do chão e cobre os para-choques. A proteção inferior começa a 1,15 stud e termina 0,85 stud além de cada eixo, deixando espaço para entrar e sair de aclives. Só o percurso aceito consome combustível. A Escultura mede a curva e a frenagem nessa trajetória e usa a pose suspensa para alcançar a caçamba e os ocupantes.

[DriveDynamics](../src/server/DriveDynamics.luau) integra direção, velocidade e quatro molas em intervalos de até 1/120 s, sem repetir as sondas nos subpassos. A média das alturas move a carroceria, as diferenças entre eixos e lados a inclinam e a diferença diagonal fica nas rodas. O pivô do veículo carrega bancos, cabine, bocal e encaixes. O retorno ao repouso continua após a parada, inclusive com tanque vazio.

Ajuste `Chapter.Ride` em [CycleConfig](../src/shared/CycleConfig.luau). `CenterGain` regula as correções curtas, `LowLock` e `HighLock` definem a curva por velocidade e `LooseLoss` reduz a aderência em piso solto. `Coast` e `RollingDrag` controlam a desaceleração livre. `SpringRate` e `Damping` regulam a resposta aos impactos. As referências de carga são 1,95° de inclinação longitudinal e 3,35° lateral, limitadas pelo curso disponível. A v01 admite 0,25 stud de compressão e 0,40 de extensão. Eixos e feixes continuam na malha fixa. Preserve a folga dos arcos externos ao ajustar curso e esterçamento.

O cliente interpola `Steer`, o curso esquerdo e direito em X/Y de `FrontTravel` e `RearTravel` e o percurso assinado em `WheelPath` (X central, Y diferencial de curva, Z tempo acumulado da simulação). O Z dianteiro indica piso solto e o traseiro, impacto. `DriveLoad` transmite velocidade assinada e cargas longitudinal e lateral. A rotação de cada pneu parte de `HubOffset` e do percurso absoluto. O reinício limpa as molas, a direção e os percursos.

[RidePlayback](../src/client/RidePlayback.luau) interpola a pose visual e o giro dos pneus entre amostras aceitas pelo servidor. A janela de referência é de 55 ms em `Ride.RenderDelay`. Quando a fila se esgota, vale a pose replicada. `ChapterWalk` aplica a interpolação antes da câmera apenas às peças decorativas com `RideMount` e às articulações visuais. O cliente nunca reposiciona o modelo `Vehicle`, o chassi ou os bancos. Portas, galões e apoio visual da Escultura usam a pose de renderização. A câmera mantém o afastamento até o fechamento na saída. Se a lente se aproximar demais da folha, o cliente reduz a opacidade da porta e da moldura juntas.

### Cabine articulada

[CabinBody](../src/server/CabinBody.luau) carrega o pacote do criador via `AssetService:LoadAssetAsync(129212631379590)` em execução. Em Edit, mantenha a v01 original. O servidor substitui apenas `Bodywork.PickupBody` após conferir as quatro malhas, o atlas e a escala. Se a carga falhar, a carroceria fixa permanece e o Output informa a falha. Rodas, chassi, vidro, bancos e acessórios permanecem na montagem original.

[CabinAccess](../src/server/CabinAccess.luau) reserva um banco por jogador, consulta o piso de `Survival` e verifica o arco da porta. O servidor controla a raiz, o encaixe via `Seat:Sit` e as interrupções. O personagem continua sujeito a exposição e captura durante a ancoragem. `CabinStart` usa o relógio do servidor. `CabinSide`, `CabinFrom`, `CabinGround` e `CabinExit` descrevem a transição. `CabinSeat` identifica o ocupante para observadores. Ao sentar, o cliente lê também as teclas já pressionadas. Na saída, o servidor espera a liberação de `SeatPart` e `SeatWeld` antes de iniciar a descida. O cliente consome o salto na cabine e solicita `LeaveSeat` em `SurvivalAction`. O servidor confere o ocupante e libera a solda. A interface e o servidor usam `Cabin.outside` para exigir a lateral correta. `ChapterIdentity.mountPanels` adiciona colisão ao teto, capô, para-brisa, fundo e laterais em execução.

[CabinMotion](../src/client/CabinMotion.luau) usa o ciclo de animação de `ChapterWalk` e as medidas de [Cabin](../src/shared/Cabin.luau). Os clientes animam juntas R6, portas, rodas e volante localmente. O mesmo esterçamento move as rodas dianteiras até 24° e o volante até 34° por lado, inclusive em ré. As mãos usam a mesma pose do aro. `CabinPry` sinaliza o instante da defesa aceita, com o sinal indicando o lado.

### Combustível do capítulo

- [CycleConfig](../src/shared/CycleConfig.luau) centraliza o tanque e `Chapter.FuelSystem`. `Road` associa o nome do marcador ao saldo inicial. Para um marcador novo também vale o atributo numérico `InitialFuel`. Use identificadores únicos na rede, inclusive para os galões de `Stations[].Cans`.
- [FuelScene](../src/server/FuelScene.luau) resolve `Path` a partir do capítulo. `At` e `Switch` são CFrames locais ao pivô do estabelecimento. Cada bomba aponta por `Model` para um conjunto com peças `Bomba` (frente −Z local) e `Ponteiro`. Cada sucata instancia uma cópia estática de `ServerStorage.SalvageBody` com volume de colisão, sem bancos funcionais. Posicione o pivô do chassi 0,55 stud acima de piso plano. Configure `Id`, `Reserve` e `Rate` por fonte. Os encaixes usam `Slots` no referencial do veículo. Preserve `Bodywork` e seu attachment `FuelFiller`.
- `Vehicle.FuelNetwork` replica descritores persistentes. O servidor controla `Ground`, `Owner` ou `Slot` por recipiente e `Amount`, `Capacity` e `Level`. `Stored` aponta para o galão no encaixe. `Busy` e `Started` reservam o ponto durante a ação. `Online` indica reativação. Não use a leitura arredondada do painel para calcular o saldo do tanque.
- [FuelControls](../src/client/FuelControls.luau) envia `Begin`, `Hold`, `End` e `Drop` por `Action`. O servidor revalida personagem, disponibilidade, movimento e [alcance](../src/shared/FuelPoints.luau) de 4,6 studs com passagem livre. Comando sem renovação por 0,85 s libera o ponto. Cada parcela usa o menor valor entre saldo, espaço e vazão pelo tempo decorrido.
- [CanPlacement](../src/server/CanPlacement.luau) busca piso livre pela normal, quatro cantos e consulta de volume. Se não houver espaço, a entrega manual mantém o galão na mão. Na perda forçada, o servidor tenta novamente no último apoio próximo. Os galões ancorados não recebem impulsos. [FuelEffects](../src/client/FuelEffects.luau) monta as representações próximas a partir dos descritores, inclusive para quem acaba de entrar. A pose R6 é aplicada depois da caminhada.
- O fechamento do Olho mantém o estado de combustível. Defesa, resgate, captura, agarrão e saída de jogador interrompem o uso. O reinício limpa as interações e reconstrói os saldos no mesmo conjunto de pontos.

### Pista técnica opcional

Para isolar o transporte com `Workspace.TheEyeTransportTest` presente, defina o atributo booleano `Workspace.UseTransportTest` como verdadeiro antes de iniciar. Use **E** para embarcar, **F** para alternar movimento e parada e **Espaço** para sair. Remova o atributo ou defina-o como falso para voltar à estrada. A pista usa os valores `Reference` de `CycleConfig`. A estrada usa `Chapter`.
