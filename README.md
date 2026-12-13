# THE EYE

Aventura de sobrevivência solo e cooperativa no Roblox. Do bairro dos Ipês ao viaduto, o grupo divide o combustível entre avançar de carro e se proteger do Olho.

## Estado e próximos passos

**Primeiro capítulo jogável · remaster concluído (M5.1).** A cena, o veículo, as interações, a interface e o som estão integrados. Com o Olho fechado, os veios mantêm 60% do comprimento e acompanham a ondulação e o brilho da fenda. Os veios e suas ramificações têm traços mais espessos na base e afinam nas pontas. Conforme as pálpebras se abrem, eles se alongam, engrossam e ficam vermelhos. Ao despertar, a pupila contrai e surgem novas ramificações. A HUD é provisória. O balanceamento e o M6 dependem do retorno do usuário.

- **Para jogar**, veja os [controles e o roteiro de playtest](docs/GAME_DESIGN.md#como-jogar). Confira da estrada se o movimento da íris no aviso se distingue da fixação ao abrir. A avaliação do usuário inclui áudio, reinício, dupla e tela pequena.
- **Pontos conhecidos** — grama no piso da Casa Seca e íris parcialmente enquadrada na chegada. O desempenho sustentado e a restauração em uma sessão local ainda precisam de confirmação.

## Onde encontrar cada coisa

| Quero… | Abrir |
| --- | --- |
| Entender as regras, a viagem e o que ainda é uma ideia | [Design do jogo](docs/GAME_DESIGN.md) |
| Rodar o projeto, restaurar a cena ou localizar a lógica de um sistema | [Arquitetura e Studio](docs/ARCHITECTURE.md) |
| Criar uma peça, definir cores ou consultar as pranchas | [Direção de arte](docs/ART_DIRECTION.md) |
| Localizar um modelo, sua fonte, medidas ou condições de uso | [Catálogo de assets](assets/CATALOG.md) |
| Saber como a IA trabalha e o que fica para o usuário testar | [Instruções da IA](AGENTS.md) |

## Onde trabalhar

- [`src/`](src/) contém o Luau. Rojo sincroniza `client`, `server` e `shared`. Os roteiros de `studio` são manuais.
- [`assets/`](assets/) guarda fontes, modelos e a [cena para restauração](docs/ARCHITECTURE.md#backup-e-restauração). O build do Rojo contém apenas código.
- [`docs/`](docs/) reúne os três guias e as duas pranchas. O histórico de implementações fica no Git.
