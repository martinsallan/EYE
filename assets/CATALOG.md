# Catálogo de assets

[Início](../README.md) · [Restaurar a cena](../docs/ARCHITECTURE.md#backup-e-restauração) · [Direção de arte](../docs/ART_DIRECTION.md)

A [cena da etapa 4](places/escultura-v03.rbxl) já contém as montagens e a Escultura em `ReplicatedStorage`. Use os modelos abaixo para reaproveitar peças em uma cópia de trabalho. As medidas estão em studs para R6.

| Conjunto | Arquivo editável | Fonte ou montagem |
| --- | --- | --- |
| Oficina e avenida | [RBXM](workshop/oficina-e-avenida.rbxm) | [RemasterWorkshop](../src/studio/RemasterWorkshop.luau) |
| Cidade inicial | [RBXM](city/cidade-inicial.rbxm) | [RemasterCity](../src/studio/RemasterCity.luau) |
| Estrada e viaduto | [RBXM](road/estrada-do-viaduto.rbxm) | [RemasterRoad](../src/studio/RemasterRoad.luau) |
| Loja do posto | [RBXM](road/posto-do-viaduto.rbxm) | [BuildViaductStop](../src/studio/BuildViaductStop.luau) |
| Caminhonete v01 | [GLB de jogo](vehicles/pickup-v01/pickup-game.glb) | [Blender](vehicles/pickup-v01/pickup-game.blend) · [otimização](vehicles/pickup-v01/optimize.py) · [montagem](../src/studio/MountChapterVehicle.luau) |
| Cabine articulada v01 | [GLB](vehicles/pickup-v01/cabin.glb) · modelo Roblox `129212631379590` | [Blender](vehicles/pickup-v01/cabin.blend) · [separação](vehicles/pickup-v01/cabin.py) · [integração](../docs/ARCHITECTURE.md#cabine-articulada) |
| Sucata | [GLB anterior](vehicles/eye-salvage-car.glb) | [Modelagem](vehicles/model-salvage-car.mjs) |
| Escultura v02 aprovada | [Blender](escultura/escultura-v02.blend) · [GLB estático](escultura/escultura-v02.glb) | [Conceito fornecido](escultura/conceito.png) |
| Escultura v03 articulada | [Blender](escultura/escultura-v03.blend) · [GLB com rig](escultura/escultura-v03.glb) | [Oito poses procedurais](escultura/poses-v03.png) |
| Olho | [GLB de referência](eye/colossal-eye.glb) | O [modelo em jogo](../src/client/SkyEyeModel.luau) é gerado pelo cliente. |

## Cabine articulada

O Blender parte de `pickup-game.blend`. A frente aponta para +X e o motorista fica em +Y. O GLB contém a carroceria sem portas, duas portas com puxadores e volante. As quatro malhas compartilham o atlas `103638277800592`. Cada unidade equivale a 3,74 studs no jogo. As dobradiças ficam em (0,87, ±1,10, 0,79) e o eixo do volante passa por (0,598, 0,46, 1,582) na fonte. As travessas superiores das janelas são peças nativas criadas por `CabinBody` e estão representadas na prévia do Blender.

## Escultura

A v02 continua como fonte visual aprovada. Consulte o [rosto](escultura/rosto-v02.png), o [perfil](escultura/perfil-v02.png) e a [vista lateral](escultura/lateral-v02.png). A altura definida para o jogo substitui a escala ilustrada na prancha. Em escala Stud, a pose mede 21 de altura (4,2 vezes o R6 de 5), 15,34 de largura e 25,65 de comprimento. A origem fica no chão sob o tronco. A frente aponta para +Y no Blender e −Z no GLB.

A v03 preserva as nove malhas, 46.700 triângulos, UVs e textura de 2048 × 2048. O relevo fino é exclusivo do Blender. Os 21 ossos incluem a raiz sem peso, pelve, peito, pescoço, cabeça e quatro cadeias de quatro ossos. O rosto, os cachos e a coroa seguem juntos. Os pesos dos membros mudam nas juntas e mantêm os dedos solidários à palma.

No Studio, a textura de cor é `rbxassetid://125808990589338`. A caixa inclui a raiz invisível e mede 22 studs. As malhas visíveis medem 21. Para comparação, a caminhonete montada mede aproximadamente 9,46 × 8,83 × 21,37 studs, a faixa pavimentada tem largura 21 e a loja tem interior de 32 × 10,38 × 22. A prancha de poses foi renderizada no Blender a partir de amostras da IK com alvo simulado em Edit.

## Cenário

**Oficina e avenida.** O modelo contém as adições de `TheEyeChapter01.Workshop.Oficina e avenida`, incluindo os dois volumes de colisão. A estrutura original, a bancada com o recado, o letreiro, os postes existentes, a pista e a iluminação dependem da cena. Pivô mundial (−711 / 5,706 / 754,29), girado 180° em Y. +Z local aponta para o viaduto e +X para a casa. Mantenha a vegetação fora da faixa dirigível.

<details>
<summary>Oficina · pivôs locais e encaixes</summary>

| Modelo | Pivô X / Y / Z | Partes | Encaixe, variações e uso |
| --- | --- | ---: | --- |
| Marquise | 0 / 14,33 / 12,83 | 40 | Testeira de 40, suportes sobre os quatro pilares, remendos assimétricos e chanfro de 0,18. Ajustar vãos antes de usar no comércio. |
| Emblema de Nina | 0 / 17,7 / 13,3 | 17 | Medalhão de 4,9 e moldura sobre placa de 24,4 × 3,25. Reservar a chave para Nina. Reutilizar filetes e rebites. |
| Barra pintada | 0 / 0 / −12,09 | 71 | Parede interna de 34,56, faixa a 4,18, pares de basculantes, gavetas com chanfro de 0,11. As ferramentas completam os cabos existentes. |
| Enrolador | 17,12 / 5 / 0,7 | 14 | Encostar o carretel na lateral +X, disco voltado para −X. |
| Compressor | 0 / 0 / −9,35 | 33 | Frente +Z, pés no chão. Volume sólido único de 6,65 × 3,22 × 2,45. Manômetro e motor estáticos. |
| Borracharia | −14,62 / 0 / 6,6 | 9 | Três pneus e aro superior. Volume de 3,28 × 2,98 × 3,28. |
| Canaleta | 0 / −0,026 / 10 | 32 | Grelha de 14 × 0,98 na cota do pátio. Reservar para inspeção a pé. |
| Guias e remendos | 0 / 0 / 16 | 44 | Avenida de 27,3. Guias de 7,82 com juntas, bordo a ±12,74 e recape alternado. Respeitar travessias. |
| Rede da avenida | 19,5 / 0 / 27 | 71 | Primeiro poste completo, dois prolongamentos a partir de Y 13 e quatro arandelas. A primeira tem luz própria, as demais usam as existentes. Refazer os cabos se mudar o intervalo. |
| Beira da rua | 0 / 0 / 18 | 135 | Clonar pela raiz individual do ipê, piteira ou cerca. Três escalas de copa, folhas em leque e travessas de 18,3. Reassentar conforme o terreno. |

</details>

**Cidade inicial.** O modelo inclui `CityOpening`, colisores, luzes e 12 registros. Pivô mundial (−697,75 / 17,91 / 622,67), escala urbana 1,3 já aplicada. Mova a estrutura e o acabamento correspondente em `Bairro dos Ipês` juntos. Os atributos de câmera usam coordenadas mundiais. Preserve a trajetória e evite duplicar registros. Frente dos imóveis em −Z local.

<details>
<summary>Cidade · pivôs mundiais por imóvel</summary>

| Módulo | Pivô mundial X / Y / Z | Partes | Variação e encaixe |
| --- | --- | ---: | --- |
| Casa do jogador | −752,60 / 6,03 / 765,99 | 161 | Açafrão e petróleo. Cortinas em vão de 7,07 × 4,94, venezianas, rádio, pendente e varanda de 26. Preservar a trajetória da câmera. |
| Casa verde | −667,52 / 5,78 / 700,88 | 77 | Verde claro, travessa diagonal, gavetas e faixa tecida. |
| Casa de esquina | −669,62 / 5,78 / 665,19 | 75 | Ocre e óxido na lateral da praça. |
| Casa dos fundos | −648,44 / 5,78 / 576,19 | 75 | Salmão e verde, cobertura de duas águas. |
| Casa do fim da rua | −762,74 / 5,78 / 490,56 | 77 | Verde e madeira, venezianas escoradas. |
| Sobrado | −753,17 / 5,78 / 638,64 | 99 | Dois níveis, escrivaninha de Lia no alto. Preservar a escada e o patamar. |
| Mercearia | −746,75 / 5,78 / 671,09 | 92 | Toldo verde de 25,48, balcão de 15,31. |
| Correios | −751,30 / 5,78 / 539,79 | 112 | Toldo óxido de 30,68 e platibanda com friso. |
| Farmácia | −675,90 / 5,78 / 563,19 | 112 | Toldo verde de 30,68. Reaproveita o balcão de 18,54 dos Correios. |
| Pensão | −638,64 / 5,78 / 542,68 | 91 | Placa sobre a soleira, mobiliário dos quartos e balcão de chaves. |
| Praça dos Ipês | −653,82 / 5,90 / 632,03 | 58 | Eixos mundiais, pivô sob a taça. Bancos, malas, fila, mural e calha no ponto. |
| Passeio e travessia | −711 / 5,706 / 617,79 | 278 | Eixos mundiais. Guias de 7,82, juntas a cada 12, pés de poste, sete ipês e dez piteiras da avenida. |

</details>

**Estrada e viaduto.** O modelo contém o acabamento sem colisão. Depende das estruturas, postes e pilares do place. Mova cada grupo junto da estrutura correspondente. Pivô (−711 / 5,706 / 466), +Y para cima, percurso em −Z mundial. A loja é um modelo separado. Preserve as placas dinâmicas.

<details>
<summary>Estrada · posições e dependências</summary>

| Família | Partes | Encaixe e variações |
| --- | --- | --- |
| FirstFuelBay | 55 | Frente −Z local no piso da entrada em X/Z −695,5/382,39. Platibanda verde e bomba mecânica. |
| RepairShop, Store, DryHouse e OldHouse | 274 | Mesmo pivô de entrada. X/Z −722/−185,61, −699/−186,61, −748,5/−204,61 e −684/−213,61. Reboco, madeira e fiadas cilíndricas de barro. |
| Caixa d’água e Êxodo | 54 | Centro da torre e primeiro morador em −666/−234,61 e −742/−179,61. Aros metálicos, treliças e ardósia sobre as silhuetas antigas. |
| Cinco placas e Ponto de apoio | 73 | Totens no pé dos postes, letreiros nos dois sentidos. Marquise em −692/−832,61. |
| Recape e acostamento, Encostas | 1.096 | Origem do conjunto e −711/−720. Bordos de 19,93, remendos de asfalto, rocha, ipês, cercas e piteiras da avenida. |
| Vãos | 98 | Sob o tabuleiro em −711/−1310,02. Passo de 42. Os seis pares de pilares sólidos ficam em ViaductLandmark, além de Arrival. |

</details>

**Loja do Posto do Viaduto.** Pivô na soleira frontal (−727,5 / 5,706 / −1276,02). Frente em −Z local, voltada para +X mundial. Duas entradas de 7 e 6,5, quatro janelas abertas, balcão, prateleiras, mesa, bomba e marquise. O volume `Interior` mede 32 × 10,38 × 22 e usa a tag `EyeShelter`. Mova o conjunto pelo pivô. O pátio, a sinalização da estrada e a saída ficam na cena. Para autoria sobre a base antiga, execute BuildViaductStop após RemasterRoad. O roteiro reaproveita a bomba, a placa e a luminária da baia original.

## Veículo e recursos

A [fonte aprovada](vehicles/pickup-v01/pickup-v01.blend) e o [GLB original](vehicles/pickup-v01/pickup.glb) permanecem em `pickup-v01`. Nessa pasta, execute `blender -b pickup-v01.blend --python-exit-code 1 -P optimize.py` com Blender 5.3. A versão de jogo reúne 19.332 triângulos em seis malhas, com vidro e um atlas de 2048 × 2048 para a pintura, o desgaste e as ferragens. Os bancos e o piso foram rebaixados para R6 e as janelas laterais ficam abertas.

O modelo Roblox `107528246548424` usa a textura `103638277800592`. A [montagem](../docs/ARCHITECTURE.md#backup-e-restauração) transforma +X no Blender em −Z no veículo, com escala efetiva de 3,74 studs por unidade. [PickupGeometry](../src/shared/PickupGeometry.luau) aplica 85% da montagem inicial em relação ao chão. Os galões mantêm o tamanho original. As rodas têm pivôs locais em X ±3,5567, Y 1,32 e Z ±5,8344. O pacote original fica separado da montagem. Para recuperar a carroceria anterior de 17 malhas, use a cena de referência ou regenere o GLB com `node assets/vehicles/model-salvage-car.mjs`. O roteiro anterior está na revisão `6c4b43d`.

[WorkshopParts](../src/shared/WorkshopParts.luau) e [VehicleEffects](../src/client/VehicleEffects.luau) montam os adereços em execução, sem colisão, toque ou consulta. O galão reutilizável usa escala 0,54 na mão direita R6, no chão e nos suportes. Mede aproximadamente 1,12 × 1,35 × 0,69 stud. Chapa óxido, dupla nervura em X, ferragens da alça, gargalo com tampa de latão e quatro marcas de nível nas duas faces.

[FuelHardware](../src/client/FuelHardware.luau) monta os dois berços sobre os suportes externos à esquerda da tampa da caçamba, com sapata, guias, cintas e trava. O conjunto do posto aproveita a bomba mecânica e substitui o ponteiro em execução. A alavanca esmaltada fica atrás do balcão. [FuelScene](../src/server/FuelScene.luau) deriva a carcaça de `ServerStorage.SalvageBody` com tonalidade envelhecida, casco ancorado e conexão traseira. [FuelEffects](../src/client/FuelEffects.luau) anima o conjunto e reutiliza sons locais de líquido, trava, motor e conclusão. As peças existem durante a partida.

## Interface e áudio

[Enamel](../src/client/Enamel.luau) e [Instruments](../src/client/Instruments.luau) desenham os instrumentos com Oswald e Gotham. [RoadAudio](../src/client/RoadAudio.luau) usa `action_falling.ogg` para vento, rodagem e motor. Os alertas usam `electronicpingshort.wav` e reduzem essas camadas a 20% por 1,1 s. Os efeitos do veículo usam `switch.wav`, `impact_water.mp3` e `bass.wav`.

## Origem e uso

Modelos, materiais autorais e módulos foram produzidos para uso interno de THE EYE. O cenário usa materiais nativos. Os sons vêm de `rbxasset://sounds/` para uso no Roblox, sem redistribuição dos arquivos. Para assets externos, registre junto à fonte o ID, a origem, a versão ou data, a licença e as dependências. Preserve fontes e exportações reutilizáveis.
