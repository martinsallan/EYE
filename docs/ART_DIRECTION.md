# THE EYE · Ferrugem e Eclipse

[Início](../README.md) · [Modelos e medidas](../assets/CATALOG.md)

A direção visual de THE EYE parte de um interior brasileiro que já foi acolhedor e vai perdendo cor e movimento. O jogador deve reconhecer a estrada, os recursos e a ameaça mesmo com a interface oculta. O retorno das cores no eclipse final é uma intenção para a jornada completa.

![Estrada, carro, abrigo e estudos de materiais](art/ferrugem-e-eclipse.png)

As duas imagens são estudos originais gerados com ImageGen em 12/12/2026 para este projeto. Orientam acabamento, luz e contraste. A geometria da rota, o alcance do campo e o comportamento dos objetos seguem o [design](GAME_DESIGN.md) e a [arquitetura](ARCHITECTURE.md). A adoção é progressiva em cada peça criada ou revisada.

## Três famílias de formas

| Origem | Como construir | O que conferir |
| --- | --- | --- |
| Trabalho humano | Volumes simples com chanfros curtos, chapas sobrepostas, reparos assimétricos, tubos e ferragens robustas. Reboco pintado, telhas de barro e concreto nas construções. | A silhueta identifica a função antes que se vejam os parafusos. Desgaste aparece onde há toque, atrito ou chuva. |
| Petrificação | Massas de ardósia fosca em blocos cúbicos de tamanhos variados. Preservar a forma original sob a pedra. No avatar R6, subir das pernas à cabeça. | A perda de cor acompanha o acúmulo real. Uma árvore petrificada e um avatar afetado parecem atingidos pelo mesmo fenômeno. |
| Olho | Fenda orgânica, bordas finas dissolvidas no céu, veios que se ramificam, íris vermelha, pupila quase preta. | Fechado, resta a linha acobreada. No aviso, a íris percorre a fenda. Aberto, a pupila contrai e fixa o centro sobre a estrada. |

## Cor e luz

Use as amostras como ponto de partida para materiais e interface. Preserve a função e o contraste percebido sob a iluminação do capítulo. Ajuste a base conforme o material e a distância.

| Referência | Função |
| --- | --- |
| Grafite `#343238` | Aço, sombras, placas esmaltadas e fundo de instrumentos |
| Verde-petróleo `#49736C` | Máquinas, carroceria e painéis de reposição |
| Óxido `#944737` | Chaparia e galões, com acabamento fosco |
| Latão `#BE944D` | Tampas, pontos de manuseio e ferragens de interesse |
| Menta `#67E5BF` | Contorno luminoso de proteção total ativa |
| Vermelho intenso `#ED3024` | Íris, exposição e perigo imediato |
| Azul-violeta `#656FB5` | Céu, planos distantes e sombras frias |
| Marfim `#F4DCAA` | Letras, pictogramas e sinalização |

Ao entardecer, separe os planos com bruma fria e use luz quente localizada para indicar ocupação humana e paradas. O âmbar contínuo de uma luminária se distingue do aviso pulsante do Olho. Reserve a emissão mais forte para eventos e estados. Evite ruído uniforme, brilho plástico e excesso de pequenas luzes concorrendo com o horizonte.

## Aplicação no primeiro capítulo

- **Oficina e estrada.** Da câmera de direção, preserve a faixa de circulação e o enquadramento do Olho nos trechos abertos. Use casas, postes e encostas para conduzir o olhar ao viaduto. O ritmo dos volumes deve funcionar em velocidade.
- **Veículo e combustível.** Exponha a função do tanque, do gerador e dos assentos. Repita o latão na tampa do galão e no bocal traseiro. A alça e o X estampado identificam o galão até em escala de cinza. Máquinas têm movimentos articulados com peso e pontos de apoio.
- **Povoado.** Marque o abrigo parcial com estrutura aberta, soleira e texto legível. Na espera do campo, use marcas descontínuas de aviso. Só feche o perímetro luminoso menta quando houver proteção total. Respeite o volume real. Na falha, interrompa o contorno e indique perda de energia com uma segunda pista.
- **Produção 3D.** Partes nativas e malhas externas compartilham escala, contraste, densidade de detalhes e acabamento. Compare com o [carro](../assets/vehicles/eye-salvage-car.glb) e os [objetos de cena](../src/server/ChapterIdentity.luau). Reserve detalhes menores para superfícies vistas a pé. Considere a distância da câmera de jogo ao definir encaixes e materiais.

## Interface · estudo de aparência

![Estudo de instrumentos sobre a estrada](art/interface.png)

Use placas de grafite esmaltado, cantos chanfrados, filetes metálicos discretos e pictogramas simples. Prefira títulos condensados de sinalização, algarismos fáceis de distinguir e texto corrido de largura confortável. Aplique desgaste nas bordas externas e mantenha o miolo limpo. Indicadores segmentados podem evocar o painel do carro.

**A HUD atual é provisória.** A posição, o número de painéis, os dados, os ícones específicos e os valores da imagem permanecem em aberto. Menus, prompts e desfechos podem compartilhar o acabamento. Verifique contraste contra céu e asfalto, leitura em tela pequena e ausência de obstrução do Olho e da estrada. Informe estados críticos também por texto, forma ou movimento.

## Critério de revisão

Use a prancha pertinente para avaliar a intenção visual. Considere o que o jogador reconhece de longe, o que descobre de perto e o que muda durante o ciclo. O usuário avalia escala, iluminação, leitura e interação no jogo conforme a [validação econômica](../AGENTS.md#validação-econômica).
