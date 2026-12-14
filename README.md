# THE EYE

Aventura de sobrevivência solo e cooperativa no Roblox. O grupo atravessa um mundo petrificado em direção à Torre do Eclipse. Quando o Olho abre, a Escultura persegue quem está na estrada e os Petrificados tentam arrastar os sobreviventes para fora dos abrigos.

## Estado e próximos passos

**Jogável hoje · remaster concluído (M5.1).** O percurso vai do bairro dos Ipês ao posto no pé do viaduto. O carro ainda tem campo de proteção e chegar ao posto encerra a partida. Veja os [controles e o teste da versão atual](docs/GAME_DESIGN.md#como-jogar). A HUD é provisória.

**Design aprovado para desenvolvimento.** As [regras da viagem](docs/GAME_DESIGN.md#regras-da-viagem) substituem o campo por uma corrida até o abrigo. O combustível serve apenas ao deslocamento. O viaduto passa a ser uma parada da viagem de 100 km. As novas regras e criaturas ainda não estão implementadas.

## Primeiro bloco proposto

Usar o **posto no pé do viaduto como primeiro abrigo**. O bloco termina quando o grupo consegue chegar, sobreviver a uma abertura, recuperar os aliados, abastecer e voltar à estrada. Incluir uma saída curta depois do posto para testar a retomada da viagem. Manter o visual do Olho e o trecho já construído.

Cada linha é uma entrega jogável proposta. Validar uma por vez antes de ampliar o mapa. Na primeira, medir o tempo da oficina até a porta do posto, com e sem parada. Usar essas medidas para ajustar o aviso durante os testes. O ciclo de cinco minutos é a meta da viagem completa.

| Ordem | Entrega | O que conferir na partida |
| --- | --- | --- |
| 1 | **Chegar e se abrigar.** Trocar a vitória automática por uma parada. Retirar o campo, a bobina, a derrota por petrificação do carro e a parada forçada. Transferir a função de abrigo do povoado para o interior do posto. | O carro continua dirigível com o Olho aberto e só consome combustível em movimento. Atravessar a soleira interrompe a exposição e inicia a recuperação. Voltar à rua reexpõe o jogador. |
| 2 | **Sobreviver à exposição.** Completar a petrificação individual, a incapacitação, o resgate, a segunda chance solo e o reinício. | Testar o resgate em dupla, a derrota coletiva e as duas incapacitações consecutivas no solo. |
| 3 | **Defender-se no posto.** Começar com um Petrificado, uma entrada e uma rota de arrasto. Depois variar poses e sorteio. | Desviar, empurrar, escapar sozinho e libertar um aliado. Ao fechar o Olho, a criatura congela e solta a vítima. |
| 4 | **Enfrentar a Escultura a pé.** Testar sua aproximação, perseguição, captura e alcance pela janela. | Do interior, reconhecer onde há risco. Um aliado capturado pela Escultura pode ser recuperado após o fechamento. |
| 5 | **Chegar atrasado de carro.** Integrar a perseguição na aproximação ao viaduto, com manobras solo e ajuda do passageiro. | Uma condução habilidosa permite alcançar o posto. O passageiro consegue intervir enquanto o motorista mantém o controle. |
| 6 | **Reabastecer e partir.** Completar o percurso do galão reutilizável entre fonte, carro e armazenamento. Testar a bomba do posto e a extração em um veículo abandonado. | Repor a reserva e retomar a estrada sem reiniciar. Ajustar ritmo, exposição e consumo pela viagem medida. |

### Quando expandir

Testar **chegada antecipada e chegada atrasada**, tanto solo quanto em dupla. Confirmar que há tempo para agir, que as ameaças funcionam juntas, que a partida continua após o posto e que a derrota permite recomeçar sem efeitos residuais. Conferir os controles em tela pequena. Usar os [valores de ritmo](docs/GAME_DESIGN.md#ritmo-e-progressão) como referência para a viagem completa.

Em seguida, montar **um segundo abrigo de planta diferente**. Reaproveitar as regras, variando entradas, janelas, área protegida, posições das figuras e fontes de combustível. Se a perseguição, o arrasto e o resgate funcionarem nos dois locais, expandir por regiões. Economia, frota, eventos raros e final ficam para blocos posteriores.

### Pendências da versão atual

- Conferir leitura do aviso e da fixação da íris, áudio, reinício, dupla e tela pequena. Há grama no piso da Casa Seca e a íris fica parcialmente enquadrada na chegada.
- O desempenho sustentado e a restauração em uma sessão local ainda precisam de confirmação.

## Onde encontrar cada coisa

| Quero… | Abrir |
| --- | --- |
| Consultar as decisões aprovadas e jogar a versão atual | [Design do jogo](docs/GAME_DESIGN.md) |
| Rodar o projeto, restaurar a cena ou localizar a lógica de um sistema | [Arquitetura e Studio](docs/ARCHITECTURE.md) |
| Criar uma peça, definir cores ou consultar as pranchas | [Direção de arte](docs/ART_DIRECTION.md) |
| Localizar um modelo, sua fonte, medidas ou condições de uso | [Catálogo de assets](assets/CATALOG.md) |
| Saber como a IA trabalha e o que fica para o usuário testar | [Instruções da IA](AGENTS.md) |

## Onde trabalhar

- [`src/`](src/) contém o Luau. Rojo sincroniza `client`, `server` e `shared`. Os roteiros de `studio` são manuais.
- [`assets/`](assets/) guarda fontes, modelos e a [cena para restauração](docs/ARCHITECTURE.md#backup-e-restauração). O build do Rojo contém apenas código.
- [`docs/`](docs/) reúne os três guias e as duas pranchas. O histórico de implementações fica no Git.
