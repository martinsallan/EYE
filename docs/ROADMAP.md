# Roadmap de THE EYE

## Como avançar

Uma entrega ativa por vez, com uma ação do jogador e um resultado observável. O mesmo agente leva cada incremento do código ao teste no Studio. Ao fechar uma entrega, registre o que o teste mostrou e escolha a próxima com base nisso. Trabalhos independentes e verificáveis, como produzir um asset para um encaixe já definido, podem ser encaminhados pontualmente quando fizer sentido. Regras que ligam Olho, combustível, movimento e proteção precisam ser verificadas juntas no playtest.

| Entrega | Resultado verificável |
| --- | --- |
| M0 · Ambiente | Projeto local versionável, build e conexão com o EYE no Studio. Uma alteração em Luau chega pelo Rojo e é verificada via MCP. |
| M1 · Veículo e primeiro ciclo | Primeiro valide embarque, parada e retomada com dois avatares. Em seguida, faça a menor experiência que conecta Olho, aviso, tanque e campo. O jogador vê a reserva cair, se protege e observa a consequência de ficar exposto. |
| M2 · Viagem curta com desfecho | Dois pontos de coleta, abrigo parcial e uma melhoria. O jogador consegue reabastecer sob pressão, vencer ou perder e reiniciar. Dois clientes observam o mesmo estado, inclusive em uma disputa pelo mesmo combustível. |
| M3 · Ritmo e apresentação | Ajustar a rota curta com playtests solo e em dupla. Observar decisões de sair e voltar, esperas passivas e se a falta de combustível é recuperável. Refinar os sinais do Olho e o HUD antes de investir na arte final. |
| Depois da validação | Evoluir arte, regiões, distância, melhorias e final na Torre do Eclipse com base nos resultados da rota curta. |

## M1 · Transporte validado em 26/11/2026

M0 validado no EYE com build, sync ao vivo e execução de Luau no servidor e em um cliente. O [README](../README.md) registra o procedimento e as limitações do ensaio.

No EYE (PlaceId `76527856800261`), o servidor acumula a distância percorrida a 8 studs/s e desloca um chassi ancorado com `Model:PivotTo()` a cada `Heartbeat`. Dois assentos soldados ao chassi usam o vínculo nativo do Roblox com os avatares. O piloto alterna avanço e parada, o veículo para se o assento do piloto ficar vazio e a chegada encerra o movimento. A rota tem 120 studs em linha reta. O [README](../README.md#reproduzir-o-teste-de-transporte) descreve a cena e os controles.

- **Solo.** O piloto embarcou com **E**. Servidor e cliente registraram a mesma primeira parada, em Z = −33,54. A retomada levou à segunda parada, em Z = −48,07. O vínculo e a posição relativa do piloto se mantiveram nas medições. **Espaço** liberou o assento durante o movimento e o servidor parou o veículo.
- **Servidor e dois clientes.** Ambos os avatares embarcaram antes da partida. Os três processos observaram avanço, parada em Z = −35,00, retomada a partir dessa posição e chegada em Z = −135,00. As primeiras amostras em movimento após a retomada foram Z = −35,25 e Z = −35,39 nos dois clientes. Em cada cliente, os dois vínculos permaneceram presentes e a posição dos avatares relativa ao chassi permaneceu estável nos 899 quadros amostrados em movimento. Ambos os avatares desembarcaram com **Espaço** na chegada.
- **Console.** Playtests encerrados e Studio de volta ao modo Edit. A saída registrou o aviso conhecido de incompatibilidade de tipo de `rbxassetid://203785492`. Nenhum erro do script de transporte apareceu.

## Próxima entrega de gameplay

Integrar o primeiro ciclo do Olho, o aviso, a reserva de combustível e o campo de proteção. Usar a distância autoritativa do veículo para o consumo em movimento e verificar que o ciclo pode suspender o avanço no ponto atual. O transporte foi validado em uma reta plana, com velocidade fixa e rede local do Studio. Curvas, obstáculos e latência de rede real ficam fora da evidência deste teste. O ensaio sustenta manter o movimento cinemático para o primeiro ciclo.
