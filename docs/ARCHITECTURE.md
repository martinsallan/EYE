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
