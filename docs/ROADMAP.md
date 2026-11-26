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

## Próxima entrega de gameplay

M0 validado no EYE com build, sync ao vivo e execução de Luau no servidor e em um cliente. O [README](../README.md) registra o procedimento e as limitações do ensaio.

No place EYE, montar um veículo provisório e um trecho curto. Confirmar que dois avatares conseguem embarcar, acompanhar o movimento, desembarcar e ver a mesma parada. Usar o resultado para escolher como implementar o movimento antes de integrar o primeiro ciclo do Olho.
