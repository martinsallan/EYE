# Biblioteca de produção · Ferrugem e Eclipse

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
