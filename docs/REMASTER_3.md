# Remaster 3 · Da saída da cidade ao viaduto

OLHO 76527856800261, 12/12/2026. [Montagem](../src/studio/RemasterRoad.luau) · [Biblioteca](../assets/CATALOG.md) · [Cena recuperável](../assets/places/eye-m5.1-remaster-3.rbxl).

![Povoado sob o aviso do Olho](art/remaster-3/aproximacao.jpg)

## Comparação no Studio

Play solo, iluminação autoral, partida em Ready. Para repetir as vistas, posicione o avatar junto ao marco para carregar a região e use as coordenadas mundiais da câmera e do alvo. As comparações fixas usam reposicionamento. A viagem abaixo ocorreu em outra sequência, com controle do veículo.

| Marco | Antes | Depois | Câmera → alvo em studs |
| --- | --- | --- | --- |
| Posto de saída | [Original](art/remaster-3/antesposto.jpg) | [Bomba e placa](art/remaster-3/depoisposto.jpg) | −711,10,405 → −697,10,382 |
| Povoado | [Original](art/remaster-3/antesvila.jpg) | [Caixa d’água e casas](art/remaster-3/depoisvila.jpg) | −711,13,−136 → −711,14,−190 |
| Abrigo | [Original](art/remaster-3/antesabrigo.jpg) | [Soleira e melhoria](art/remaster-3/depoisabrigo.jpg) | −716,9,−180 → −730,10,−186 |
| Casa Seca | [Original](art/remaster-3/antescasa.jpg) | [Volta à rodovia](art/remaster-3/depoiscasa.jpg) | −738,10,−193 → −754,10,−205 |
| Corte | [Original](art/remaster-3/antescorte.jpg) | [Último galão](art/remaster-3/depoiscorte.jpg) | −711,11,−802 → −705,11,−839 |
| Chegada | [Original](art/remaster-3/antesfim.jpg) | [Cinco vãos](art/remaster-3/depoisfim.jpg) | −711,12,−1225 → −711,19,−1280 |

Na primeira montagem, a rotação aleatória das cercas levava travessas para a faixa. Agora os mourões acompanham o eixo Z. Reduzi o brilho das calhas e dos refletores, acrescentei o nome do abrigo na lateral e substituí a repetição do nome da Casa Seca por duas setas de retorno. As vistas foram repetidas. O mato do Terrain ainda atravessa parte do piso da casa abandonada. Mantive o terreno e as cotas. A coleta ficou acessível.

## Viagem e limites

- **Oficina e posto.** Após as vistas fixas, reposicionei o R6 junto ao piloto na oficina. Embarque pelo prompt. W a partir de Z 737,39, com máximo configurado de 32 studs/s. Parada em 383,77, saída com Espaço, caminhada ao galão e volta à tampa. Reserva de 56,1 para 110. [Saída do posto](art/remaster-3/volante.jpg) e [vale](art/remaster-3/vale.jpg).
- **Povoado.** [Aviso](art/remaster-3/aberto.jpg) e espera em Z −100,78. Estado Field durante a abertura. Nova parada em −185,56. A pé com Humanoid:MoveTo e ativação dos prompts no cliente, abastecimento do armazém de 56,2 para 110, coleta na Casa Seca e [instalação no abrigo](art/remaster-3/interior.jpg). Taxa de 1,4 para 0,8. [Retorno à vista](art/remaster-3/retorno.jpg).
- **Limite real.** Durante Acordado, perto de Z −183, o servidor replicou Shelter em X −728,31, Open em −723,26 e [Shelter](art/remaster-3/protecao.jpg) em −725,30. A soleira fica em −724,5. Volta a pé ao bocal com o galão da casa e reembarque.
- **Chegada.** [Corte de ardósia](art/remaster-3/serra.jpg), [marquise](art/remaster-3/ultimo.jpg) e parada em −827,93. Coleta e abastecimento de 66,9 para 102,9. O [tabuleiro](art/remaster-3/viaduto.jpg) enquadra o céu. [Vitória](art/remaster-3/vitoria.jpg) em X −711, Y 6,26, Z −1270,30, com 74,1 de reserva. O vão permite ver parte da íris no fim. A câmera corta a parte superior do Olho nessa distância. Sem reposicionar carro ou alterar ciclo, recursos e velocidade.

## Custo e recuperação

O SceneAnalysisService registrou 236 → 228 chamadas sem sombras na região do povoado e 155 → 128 na chegada. Soma das passagens exceto Shadows. Câmera de captura temporária, streaming e momentos diferentes da sessão limitam a comparação. Os triângulos opacos passaram de 20.864 para 32.280 no povoado. As amostras não demonstram ganho sustentado de FPS.

Build do Rojo concluído. Console com aviso histórico de tipo do asset 203785492. A pista continuou plana na altura de Arrival, com 147 waypoints. Testes na sessão original. Cópia binária conferida com os 20 scripts desta revisão. Reabertura local, dupla e dispositivos ficam para a entrega 5.
