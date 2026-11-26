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

## M1 · Primeiro ciclo do Olho validado em 26/11/2026

O primeiro **F** do piloto inicia 8 s de sono, 5 s de aviso e 10 s de abertura. A contagem continua nas paradas. O sono seguinte encerra o ciclo e devolve o comando de avanço se houver combustível e rota disponível. O HUD mostra a contagem, a reserva e a autonomia estimada. Um marcador acima do fim da rota muda de forma e cor, com sinais sonoros provisórios no aviso e na abertura.

O servidor desconta 0,5 unidade por stud em movimento e 8 unidades por segundo de campo, do mesmo tanque de 100 unidades. Na abertura, ele trava o avanço e ativa o campo enquanto houver reserva. O contorno verde delimita um volume de 10 × 7 × 11 studs que acompanha o veículo. O servidor verifica a posição do centro do avatar mesmo a pé. A exposição acrescenta 12 pontos percentuais de petrificação por segundo e torna o avatar cinza. O acúmulo permanece no avatar depois que o Olho fecha.

- **Solo.** O piloto embarcou com **E**, avançou e parou com **F** em Z = −41,26 com 86,9% de reserva. O HUD mostrou o aviso de 5 s. Durante a abertura, o piloto ficou protegido com 0% de petrificação e o combustível caiu com o veículo parado. Ao fechar, o campo apagou, restaram 6,9% e o piloto retomou com **F**, até parar em Z = −49,51.
- **Servidor e dois clientes.** Os dois avatares partiram sentados. No aviso, o ensaio posicionou o passageiro fora do volume via MCP. As duas janelas exibiram o aviso de retorno, o Olho aberto, a parada, o contorno do campo e a reserva em queda. As capturas foram consecutivas e os valores de reserva diferiram pelo consumo entre elas. O servidor registrou parada em Z = −119, antes da chegada, e 31,9% de reserva após 2 s de abertura. Nesse instante, a petrificação era de 0% no piloto e 24,2% no passageiro. Após 4 s, era de 0% e 48,2%, respectivamente.
- **Tanque vazio e volta ao sono.** Após cerca de 6 s de campo, a reserva chegou a zero. O contorno sumiu e o piloto passou a acumular petrificação mesmo sentado. Os dois HUDs mostraram 0% de reserva e campo indisponível. Quando o Olho fechou, o acúmulo parou em 48% no piloto e 100% no passageiro. Pressionar **F** manteve o veículo em Z = −119 com o tanque vazio.
- **Studio e console.** Rojo sincronizou no EYE (PlaceId `76527856800261`) pela conexão existente na porta 34873. Um erro inicial do HUD causado pelo streaming da rota foi corrigido ancorando o marcador em Terrain. A repetição solo e o ensaio em dupla passaram. O console manteve o aviso conhecido de incompatibilidade do asset `rbxassetid://203785492`. Os playtests foram encerrados e o MCP confirmou o modo Edit com a cena original.

O ensaio usou a pista reta e a rede local do Studio. O asset sonoro carregou no cliente solo. Aos 100% de petrificação, esta versão aplica o efeito visual e mantém os controles do avatar. Para repetir o ciclo, reinicie o playtest.

## Próxima entrega de gameplay

Implementar M2 na rota curta, com dois pontos de coleta, abrigo parcial, uma melhoria e condições de vitória, derrota e reinício. Usar o aviso e o consumo medidos em M1 como ponto de partida para testar quando vale a pena sair do veículo. Em dupla, verificar que uma coleta disputada abastece o tanque uma única vez.
