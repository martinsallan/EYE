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

A implementação atual segue a distância ao longo da rota e move o chassi ancorado com `Model:PivotTo()`. No M5.1, evoluir primeiro a resposta de arranque, frenagem e orientação sobre essa base. Se o movimento ganhar rampas, o servidor continua determinando a distância percorrida, a parada por abertura ou tanque vazio e o gasto correspondente. A câmera, a animação de rodas e a oscilação visual da carroceria podem responder à velocidade sem alterar o chassi, os assentos ou o volume do campo. Usar a pista técnica para mudanças no transporte e validar também curvas e subidas do capítulo com dois clientes.

Comece com os arquivos necessários à entrega atual. Separe ciclo do Olho, veículo, combustível, proteção, coleta, rota e partida conforme surgirem responsabilidades concretas. Centralize parâmetros de balanceamento e mantenha o reinício sob responsabilidade do servidor.

## Integração da estrada com o Studio

`Workspace.TheEyeChapter01` contém o veículo de dois assentos, o `WorkshopSpawn` e a pasta `Route`. A rota tem peças em `Waypoints` com nomes numéricos preenchidos com zeros. O servidor percorre essas posições em ordem de nome, mede a distância em três dimensões e orienta o veículo ao longo da estrada. A peça `Arrival` é o último ponto e seu atributo `Label` completa a mensagem de chegada. `EyeMarker` ancora o Olho no céu.

`Route.Resources` contém as peças `GeneratorUpgrade`, `PartialShelterVolume` e os galões em `Fuel`. Cada galão tem os atributos `FuelAmount` e `Label`. O servidor usa a posição e o tamanho do volume para calcular a proteção parcial. A reserva, os prompts e os estados dos recursos são restaurados no reinício.

Ao iniciar o capítulo, `ChapterIdentity` monta a carroceria sobre o pivô do veículo, os galões sobre os pontos de coleta e a sinalização do abrigo nas bordas do volume. A geometria decorativa fica sem colisão. `ChapterSignals` desenha as silhuetas do Olho e o perímetro do campo a partir da âncora, do volume e dos atributos replicados. A autoria em Git combina o roteiro de cena `src/studio/BuildChapter01.luau` com esses módulos sincronizados pelo Rojo. Os elementos do M5 aparecem em Play.

O servidor seleciona o capítulo quando a cena está presente. Para ensaiar a pista de referência, defina o atributo booleano `UseTransportTest` no Workspace antes do playtest. O HUD carrega a configuração da cena selecionada pelo servidor.

## Acabamento do primeiro capítulo

- **Montagem e colisões.** Preservar os contratos da rota, do pivô, dos assentos, das âncoras dos recursos e dos volumes. Definir encaixes de rodas, tanque, luzes e emissores quando a primeira carroceria acabada precisar deles. A malha visual pode ser trocada sem mudar a posição dos prompts ou o cálculo da proteção. Alterações de colisão e de volumes precisam ter um motivo de jogo e um ensaio correspondente.
- **Apresentação.** Usar o estado replicado para acionar fases do Olho, sinais sonoros, HUD e efeitos do campo. Manter os alertas de partida legíveis sobre ambiência, motor e ruídos de interação. As transições devem emitir um sinal por evento, e o reinício deve limpar animações, sons contínuos e efeitos do estado anterior.
- **Autoria e reprodução.** Guardar os arquivos-fonte de modelagem e áudio, a montagem e os encaixes no projeto. Manter instruções de importação e registrar origem, licença e identificação dos assets usados. Validar a integração em uma parada do povoado antes de repetir o processo para a oficina e a subida. A separação em módulos e assets reutilizáveis deve acompanhar o uso real no capítulo.
- **Medição.** Usar `CycleConfig` para os valores de balanceamento. Nas comparações, registrar configuração, unidade de medida, posição da parada e fase do Olho. Capturar dados no servidor para movimento e recursos, e observar apresentação e controles em cada cliente. A revisão de referência deve permitir reconstruir a experiência a partir da cena e do código versionados.
