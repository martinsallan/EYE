# Biblioteca de produção · Ferrugem e Eclipse

## Instrumentos e áudio · 12/12/2026

[Integração em Edit e roteiro](../docs/REMASTER_5.md). Autoria interna em Luau para THE EYE, sincronizada pelo Rojo no place 3. Aguardando playtest. Sem upload, imagens externas, malhas, UVs ou colisões.

- [Esmalte](../src/client/Enamel.luau) e [instrumentos](../src/client/Instruments.luau). Grafite, aro de latão, rebites, tipografia Oswald e Gotham, oito segmentos para o ciclo e dez por medidor. Escala em pixels na área segura, variantes desktop, toque e retrato. [Ações](../src/client/ChapterPrompts.client.luau), [registros](../src/client/CityRecords.client.luau) e [abertura](../src/client/CityOpening.luau) usam os mesmos componentes.
- [Som de estrada](../src/client/RoadAudio.luau). Três leituras de `rbxasset://sounds/action_falling.ogg` com filtros de vento, pneus e motor. O motor usa trêmolo de 7 a 19 Hz e ressonância variável pelo deslocamento. A câmera determina a distância de escuta do carro. Os [alertas](../src/client/CycleHud.client.luau) usam `rbxasset://sounds/electronicpingshort.wav` e reduzem o ganho alvo das três camadas a 20% por 1,1 s. Sons nativos para uso no Roblox, sem redistribuição dos arquivos. Mantidos os sinais da oficina móvel.

## Oficina móvel · 12/12/2026

[Peças](../src/shared/WorkshopParts.luau) · [Montagem e movimento](../src/client/VehicleEffects.luau) · [Play solo](../docs/REMASTER_4.md). Produção original interna com materiais nativos, sem UV, atlas, exportação ou LOD externo. Peças ancoradas sem colisão, toque ou consulta. Reconstrução automática pelo Rojo sobre o place 3.

- Galão em óxido, grafite e latão, 17 partes por âncora Fuel, X nas faces ±Z. Escala 0,68 no braço direito R6. Bobina de cobre com flanges em verde-petróleo, eixo X, 14 partes. Caixa com quatro peças adicionais em GeneratorUpgrade. No gerador, escala 0,74 e centro local −1,63 / 3,07 / 3,61.
- Frente −Z, pivô do veículo. 43 partes de acabamento sobre as malhas existentes. Até 18 cubos de Slate no carro. 36 marcas no volume de proteção. Áudio nativo Roblox referenciado diretamente por `rbxasset://sounds/` em VehicleEffects, com switch.wav, snap.wav, impact_water.mp3, bass.wav e button.wav. Uso no motor, sem redistribuição dos arquivos.

## Estrada do viaduto · 12/12/2026

**Integrada e verificada** em Play solo no OLHO 76527856800261. [Fonte manual](../src/studio/RemasterRoad.luau) · [Modelo de acabamento](road/estrada-do-viaduto.rbxm) · [Place](places/eye-m5.1-remaster-3.rbxl) · [Prévias](../docs/REMASTER_3.md). Produção original de THE EYE para uso interno. Sem assets externos novos, licença adicional ou upload.

O RBXM contém 1.815 partes ancoradas sem colisão, toque ou consulta, em 18 grupos. Pivô em (−711 / 5,706 / 466), +Y para cima, percurso em −Z mundial. Escala 1:1 em studs para R6. Materiais nativos, sem UV ou textura externa. Placas Oswald a 36 px/stud, alcance de 135 studs. Sem LOD manual. No reúso isolado, insira em cópia de trabalho e mova o acabamento junto da estrutura correspondente. O RBXM depende dos prédios, postes e pilares do place. A restauração completa requer o RBXL.

| Família | Partes | Encaixe e variações |
| --- | --- | --- |
| FirstFuelBay e ArrivalStation | 110 | Frente −Z local no piso da entrada em X/Z −695,5/382,39 e −722,5/−1276,02. Platibanda verde ou óxido e bomba mecânica. |
| RepairShop, Store, DryHouse e OldHouse | 277 | Mesmo pivô de entrada. X/Z −722/−185,61, −699/−186,61, −748,5/−204,61 e −684/−213,61. Reboco, madeira e fiadas cilíndricas de barro. |
| Caixa d’água e Êxodo | 54 | Centro da torre e primeiro morador em −666/−234,61 e −742/−179,61. Aros metálicos, treliças e ardósia sobre as silhuetas antigas. |
| Soleira, cinco placas e Ponto de apoio | 81 | Borda +X do volume em −724,5/−185,61. Totens no pé dos postes, letreiros nos dois sentidos. Marquise em −692/−832,61. |
| Recape e acostamento, Encostas | 1.198 | Origem do conjunto e −711/−720. Bordos de 19,93, remendos de asfalto, rocha, ipês, cercas e piteiras da avenida. |
| Vãos | 98 | Sob o tabuleiro em −711/−1310,02. Passo de 42. Os seis pares de pilares sólidos ficam em ViaductLandmark, além de Arrival. |

A montagem também repinta as estruturas originais, desliga os cinco letreiros flutuantes fixos e redistribui os pilares. Execute uma única vez sobre a base da entrega 2 no place confirmado. Preserve o volume do abrigo e as placas dinâmicas de ChapterIdentity e RouteProps.

## Cidade inicial · 12/12/2026

**Integrada e verificada** no OLHO 76527856800261. [Autoria em Luau](../src/studio/RemasterCity.luau) · [CityOpening editável](city/cidade-inicial.rbxm) · [place completo](places/eye-m5.1-remaster-2.rbxl) · [comparações e medições](../docs/REMASTER_2.md). Produção original de THE EYE para uso interno, sem assets externos novos, licença adicional ou upload.

O RBXM contém o modelo CityOpening completo com 2.542 descendentes, incluindo os 12 registros, colisores originais, alterações de reboco, luzes e placas. Pivô mundial (−697,75 / 17,91 / 622,67), eixos mundiais. A oficina, o spawn, a estrada principal, a iluminação global e os scripts ficam no place. Use a cópia completa para recuperação. Para reuso, insira o RBXM numa cena de trabalho vazia. Copie a estrutura original e o acabamento homônimo em `Bairro dos Ipês` juntos e desloque ambos pela mesma transformação. Os atributos de câmera estão em coordenadas mundiais. Não duplique registros nem execute a montagem sobre a cópia pronta.

Escala urbana 1,3 já aplicada, medidas em studs para R6. O grupo de acabamento tem pivô no centro do assoalho da casa. Cada imóvel usa o centro da face superior do próprio piso, com +Y para cima e frente em −Z local. Pivôs arredondados e partes novas por módulo na tabela.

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

As 1.307 partes novas são ancoradas e dispensam colisão, toque e consulta. Duas luzes adicionais, no pendente e no ponto. Placas em SurfaceGui a 36 px/stud, nove textos novos. Materiais nativos Concrete, Brick, Wood, WoodPlanks, Metal, Slate, Fabric, Grass e Neon. Sem UVs, atlas ou mapas externos. Cada água do telhado usa oito perfis de barro. Sem LOD próprio. Manter as ferragens de leitura próxima nos interiores e conferir o custo antes de repetir conjuntos inteiros.

## Oficina da Nina e avenida · 12/12/2026

Conjunto original de THE EYE, de uso interno no projeto, sem licença externa ou novo ID de asset. **Integrado e verificado** no OLHO 76527856800261. [Fonte de autoria](../src/studio/RemasterWorkshop.luau) · [modelo editável](workshop/oficina-e-avenida.rbxm) · [cena completa](places/eye-m5.1-remaster-1.rbxl) · [fachada](../docs/art/remaster-1/fachada.jpg) · [interior](../docs/art/remaster-1/interior.jpg) · [rua](../docs/art/remaster-1/depois-volante.jpg).

O modelo é o grupo `TheEyeChapter01.Workshop.Oficina e avenida` exportado do Studio. Contém as adições, inclusive os dois volumes de colisão. O letreiro com texto, a carcaça, a bancada e seu recado, os postes preexistentes, a pista e Lighting pertencem à cena. Para restaurar o capítulo use a cena completa. Para reutilizar partes, insira o RBXM em uma cópia de trabalho e clone o submodelo desejado pelo pivô. Não sobreponha o conjunto à oficina pronta.

Escala 1:1 em studs para R6. Pivô do grupo na projeção da cobertura original sobre o chão em (−711, 5,706, 754,29), girado 180° em Y. +Z local aponta para o viaduto (−Z mundial), +X para a casa, +Y para cima. Na tabela os pivôs são locais, separados por barras. Todos os grupos mantêm essa orientação.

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

São 466 partes ancoradas, 507 descendentes e uma luz nova. Só os dois volumes consultáveis colidem. Sem eventos de toque. A cerca, a arborização e as guias são cenográficas. Manter fora da faixa dirigível. Detalhes finos dispensam sombras. Sem LOD próprio. Para longas distâncias, usar a silhueta sem ferragens ou grelhas e medir novamente em Play.

Metal em grafite, óxido, verde-petróleo e latão, reboco de Concrete, tijolo nas perdas de pintura, madeira, borracha, vidro e Grass. Materiais nativos sem atlas, mapas ou UVs externos. Texto das novas placas em SurfaceGui a 36 px/stud. Luz âmbar constante, bruma azul-violeta, relógio 17,81 e exposição +0,17. O atributo `Lighting.ChapterDuskAuthored` mantém a luz autoral em Play. As peças não controlam o ciclo.
