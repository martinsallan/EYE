# THE EYE

Aventura de sobrevivência solo e cooperativa no Roblox. O grupo atravessa um mundo petrificado em direção à Torre do Eclipse. Quando o Olho abre, a Escultura persegue quem está na estrada e os Petrificados tentam arrastar os sobreviventes para fora dos abrigos.

## Estado e próximos passos

**Primeiro bloco · etapa 3 implementada.** A loja do Posto do Viaduto protege da exposição. A cada abertura, parte dos habitantes desperta e tenta arrastar os sobreviventes para fora. Use G, RB ou o botão de defesa. Veja [como jogar](docs/GAME_DESIGN.md#como-jogar) e o [roteiro de playtest](docs/GAME_DESIGN.md#roteiro-de-playtest).

**Etapa 4 em andamento · modelo aprovado.** A [Escultura v02](assets/CATALOG.md#escultura) tem 21 studs de altura e ainda está fora do place. Partir do Blender aprovado para preparar o rig e integrar locomoção procedural, perseguição a pé, ataques pelas aberturas, captura, resgate e áudio.

**Validação pendente da etapa 3.** Conferir antecipação e peso da investida, curvas do arrasto pelas duas portas, fuga solo, libertação em dupla e reinício. A HUD e o ritmo são provisórios.

## Primeiro bloco

O bloco termina quando o grupo consegue chegar ao posto, sobreviver a uma abertura, recuperar os aliados, abastecer e voltar à estrada. Validar cada etapa antes de ampliar o mapa.

| Ordem | Entrega | O que conferir na partida |
| --- | --- | --- |
| 1 | **Chegar e se abrigar · implementada.** Explorar a loja e seguir sob o viaduto. | Dirigir com o Olho aberto, cruzar as duas soleiras e comparar a recuperação na loja com a exposição na rua e no carro. |
| 2 | **Sobreviver à exposição · implementada.** Completar a petrificação individual, a incapacitação, o resgate, a segunda chance solo e o reinício. | Testar o resgate em dupla, a derrota coletiva e as duas incapacitações consecutivas no solo. |
| 3 | **Defender-se no posto · implementada.** Seis habitantes, quatro poses, sorteio e duas saídas de arrasto. | Desviar, empurrar, escapar sozinho e libertar um aliado. Ao fechar o Olho, a criatura congela e solta a vítima. |
| 4 | **Enfrentar a Escultura a pé.** Testar sua aproximação, perseguição, captura e alcance pela janela. | Do interior, reconhecer onde há risco. Um aliado capturado pela Escultura pode ser recuperado após o fechamento. |
| 5 | **Chegar atrasado de carro.** Integrar a perseguição na aproximação ao viaduto, com manobras solo e ajuda do passageiro. | Uma condução habilidosa permite alcançar o posto. O passageiro consegue intervir enquanto o motorista mantém o controle. |
| 6 | **Reabastecer e partir.** Completar o percurso do galão reutilizável entre fonte, carro e armazenamento. Testar a bomba do posto e a extração em um veículo abandonado. | Repor a reserva e retomar a estrada sem reiniciar. Ajustar ritmo, exposição e consumo pela viagem medida. |

### Quando expandir

Testar **chegada antecipada e chegada atrasada**, tanto solo quanto em dupla. Confirmar que há tempo para agir, que as ameaças funcionam juntas, que a partida continua após o posto e que a derrota permite recomeçar sem efeitos residuais. Conferir os controles em tela pequena. Usar os [valores de ritmo](docs/GAME_DESIGN.md#ritmo-e-progressão) como referência para a viagem completa.

Em seguida, montar **um segundo abrigo de planta diferente**. Reaproveitar as regras, variando entradas, janelas, área protegida, posições das figuras e fontes de combustível. Se a perseguição, o arrasto e o resgate funcionarem nos dois locais, expandir por regiões. Economia, frota, eventos raros e final ficam para blocos posteriores.

### Pendências da versão atual

- Cronometrar o percurso em Play e conferir aviso, fixação da íris, áudio, dupla e tela pequena. Há grama no piso da Casa Seca e a íris fica parcialmente enquadrada na chegada.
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
