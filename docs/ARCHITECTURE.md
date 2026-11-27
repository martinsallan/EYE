# Arquitetura inicial

## Fronteira de edição

| Fonte | Responsabilidade |
| --- | --- |
| `src/shared` → `ReplicatedStorage.TheEyeShared` | Configurações compartilhadas e código que o cliente pode ler. |
| `src/server` → `ServerScriptService.TheEyeServer` | Regras da partida e estado autoritativo. |
| `src/client` → `StarterPlayer.StarterPlayerScripts.TheEyeClient` | Input, HUD, som e apresentação. |
| Studio | Cenário, terreno, iluminação e instâncias autorais fora das três pastas gerenciadas. |

O Rojo preserva instâncias desconhecidas nos serviços pais e gerencia os filhos das três pastas mapeadas. O Studio e o MCP servem para trabalhar na cena e ler ou testar o resultado. Defina nomes ou atributos de integração com a cena à medida que o primeiro sistema passar a depender deles. O [README](../README.md) descreve como recuperar o place e aplicar o código.

## Autoridade e transporte

O servidor mantém ciclo do Olho, posição lógica do veículo, combustível, petrificação, coleta, melhorias e desfecho. O cliente representa o estado replicado e solicita interações. O servidor verifica estado da partida, proximidade e frequência das solicitações. Uma coleta só pode alterar a reserva uma vez, inclusive se dois jogadores interagirem com ela no mesmo instante.

No capítulo, `ChapterDrive` transmite o acelerador e a direção do assento do piloto. O servidor valida o ocupante e controla arranque, frenagem e ré. `FreeDrive` ajusta o chassi ancorado ao chão com quatro sondas, verifica obstáculos ao mover e girar, e roda as malhas das rodas a partir do deslocamento. O combustível é debitado pela distância real, inclusive em ré. A abertura do Olho e o tanque vazio param o carro. A pista técnica mantém o avanço por distância com `Model:PivotTo()`.

Comece com os arquivos necessários à entrega atual. Separe ciclo do Olho, veículo, combustível, proteção, coleta, rota e partida conforme surgirem responsabilidades concretas. Centralize parâmetros de balanceamento e mantenha o reinício sob responsabilidade do servidor.

## Integração da estrada com o Studio

`Workspace.TheEyeChapter01` contém o veículo de dois assentos, o `WorkshopSpawn` e a pasta `Route`. As peças em `Waypoints` marcam o traçado da estrada. Chegar de carro à área de `Arrival` no nível do posto conclui o capítulo, e o atributo `Label` completa a mensagem de chegada.

`Route.Resources` contém as peças `GeneratorUpgrade`, `PartialShelterVolume` e os galões em `Fuel`. Cada galão tem os atributos `FuelAmount` e `Label`. O servidor usa a posição e o tamanho do volume para calcular a proteção parcial. A reserva, os prompts e os estados dos recursos são restaurados no reinício.

A carroceria importada fica em `Vehicle.Bodywork`. O roteiro `src/studio/MountChapterVehicle.luau` alinha a malha ao chassi, ancora seus componentes sem colisão, define os pivôs das rodas e posiciona `FuelFiller` sobre a tampa dourada. O servidor ancora ali o prompt de abastecimento e valida a distância até ele. Em cópias anteriores à importação, `ChapterIdentity` ainda monta a carroceria provisória. O módulo também monta os galões e a sinalização do abrigo. `ChapterSignals` desenha o perímetro do campo a partir do volume e dos atributos replicados.

`SkyEyeModel` monta as pálpebras, a íris e a pupila no espaço 3D do cliente. `SkyEyeSclera` pinta o branco do Olho com degradês, recortado pela fenda conforme a posição da câmera. `SkyEyeStorm` coordena relâmpagos, os fragmentos de `SkyEyeAnomalies` e os veios. `SkyEyeVeins` deforma a rede com as ondulações das pálpebras, recorta os trechos que passam atrás da fenda e faz os ramos acobreados crescerem na abertura. `ColossalEye` calcula a direção do Olho a partir de um ponto fixo além do viaduto e limita a distância de desenho da geometria ao alcance do Studio. A animação usa `EyeState` e `PhaseEnd` para sincronizar pálpebras, sacadas do olhar e contração da pupila. O reinício restaura a pose adormecida. A abertura da cidade enquadra o mesmo ponto no céu. Proteção e petrificação seguem sob autoridade do servidor.

O servidor seleciona o capítulo quando a cena está presente. Para ensaiar a pista de referência, defina o atributo booleano `UseTransportTest` no Workspace antes do playtest. O HUD carrega a configuração da cena selecionada pelo servidor.

## Acabamento do primeiro capítulo

- **Montagem e colisões.** Preservar os contratos da rota, do pivô, dos assentos, das âncoras dos recursos e dos volumes. Definir encaixes de rodas, tanque, luzes e emissores quando a primeira carroceria acabada precisar deles. A malha visual pode ser trocada sem mudar a posição dos prompts ou o cálculo da proteção. Conferir no Studio o encaixe das malhas, colisões, prompts e limites visuais dos volumes.
- **Apresentação.** Usar o estado replicado para acionar fases do Olho, sinais sonoros, HUD e efeitos do campo. Manter os alertas de partida legíveis sobre ambiência, motor e ruídos de interação. As transições devem emitir um sinal por evento, e o reinício deve limpar animações, sons contínuos e efeitos do estado anterior.
- **Autoria e reprodução.** Guardar os arquivos-fonte de modelagem e áudio, a montagem e os encaixes no projeto. Manter instruções de importação e registrar origem, licença e identificação dos assets usados. Validar a integração em uma parada do povoado antes de repetir o processo para a oficina e a subida. A separação em módulos e assets reutilizáveis deve acompanhar o uso real no capítulo.
- **Balanceamento posterior.** Manter valores de economia e do ciclo em `CycleConfig` e as quantidades dos recursos nas âncoras da cena. Usar a configuração atual durante a produção e reservar ajustes de ritmo e dificuldade para depois da avaliação do usuário.
