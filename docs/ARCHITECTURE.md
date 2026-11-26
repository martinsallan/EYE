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

O primeiro teste de movimento deve parar e retomar um veículo simples em uma rota curta e transportar dois avatares. Observe no Studio a estabilidade dos assentos, o embarque e a replicação. Escolha a implementação de movimento após esse teste.

Comece com os arquivos necessários à entrega atual. Separe ciclo do Olho, veículo, combustível, proteção, coleta, rota e partida conforme surgirem responsabilidades concretas. Centralize parâmetros de balanceamento e mantenha o reinício sob responsabilidade do servidor.

## Integração da estrada com o Studio

`Workspace.TheEyeChapter01` contém o veículo de dois assentos, o `WorkshopSpawn` e a pasta `Route`. A rota tem peças em `Waypoints` com nomes numéricos preenchidos com zeros. O servidor percorre essas posições em ordem de nome, mede a distância em três dimensões e orienta o veículo ao longo da estrada. A peça `Arrival` é o último ponto e seu atributo `Label` completa a mensagem de chegada. `EyeMarker` ancora o Olho no céu.

`Route.Resources` contém as peças `GeneratorUpgrade`, `PartialShelterVolume` e os galões em `Fuel`. Cada galão tem os atributos `FuelAmount` e `Label`. O servidor usa a posição e o tamanho do volume para calcular a proteção parcial. A reserva, os prompts e os estados dos recursos são restaurados no reinício.

Ao iniciar o capítulo, `ChapterIdentity` monta a carroceria sobre o pivô do veículo, os galões sobre os pontos de coleta e a sinalização do abrigo nas bordas do volume. A geometria decorativa fica sem colisão. `ChapterSignals` desenha as silhuetas do Olho e o perímetro do campo a partir da âncora, do volume e dos atributos replicados. A autoria em Git combina o roteiro de cena `src/studio/BuildChapter01.luau` com esses módulos sincronizados pelo Rojo. Os elementos do M5 aparecem em Play.

O servidor seleciona o capítulo quando a cena está presente. Para ensaiar a pista de referência, defina o atributo booleano `UseTransportTest` no Workspace antes do playtest. O HUD carrega a configuração da cena selecionada pelo servidor.
