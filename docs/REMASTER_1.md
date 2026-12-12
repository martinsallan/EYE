# Oficina da Nina e avenida · 12/12/2026

![Fachada pela avenida](art/remaster-1/fachada-carro.jpg)

O emblema da chave marca a baia de longe. Sob a marquise, a canaleta separa o pátio do carro. A faixa de latão conduz à traseira. Dentro, a ferramenta e a anotação ficam sob a luz de bancada. Na avenida, as cruzetas correm pela margem da mercearia. A bruma fria separa as encostas do asfalto e mantém o céu livre no centro.

## Comparação em Play

| Vista | Antes | Depois |
| --- | --- | --- |
| Aproximação R6 | ![Antes](art/remaster-1/antes-frente.jpg) | ![Depois](art/remaster-1/depois-frente.jpg) |
| Interior | ![Antes](art/remaster-1/antes-baia.jpg) | ![Depois](art/remaster-1/depois-baia.jpg) |
| Bancada | ![Antes](art/remaster-1/bancada.jpg) | ![Depois](art/remaster-1/nina.jpg) |
| Bocal | ![Antes](art/remaster-1/antes-bocal.jpg) | ![Depois](art/remaster-1/depois-bocal.jpg) |
| Saída em movimento | ![Antes](art/remaster-1/antes-volante.jpg) | ![Depois](art/remaster-1/depois-volante.jpg) |

No original, o tanque quase desaparecia depois de sair do cone de luz. Com a nova luz, a tampa permanece dourada e o tanque se destaca dos para-lamas. O traje preto do avatar ainda perde detalhe em contraluz. As paredes de tijolo do bairro aguardam a entrega 2.

**Como repetir.** Studio solo, cliente R6, viewport de 1625 × 764, FOV vertical de 70°, HUD ligada e streaming ativo. Comparações com câmera controlada no cliente, sem esconder o avatar. Posições e alvos mundiais em studs.

| Vista | Câmera | Alvo |
| --- | --- | --- |
| Aproximação | −728 / 12 / 711 | −711 / 16 / 742 |
| Interior | −701 / 11,4 / 744 | −714 / 10 / 764 |
| Bancada | −714 / 11 / 754 | −723 / 10 / 765 |
| Bocal | −705 / 11 / 750 | −711 / 8 / 739 |
| Volante | Chassis + (0 / 7,2 / 16) | Chassis + (0 / 4 / −14) |

Para a saída, embarcar com E e segurar W por cerca de dois segundos. As capturas em movimento mostram 70,6% de tanque e 59 s até o aviso. As paradas para medir ficaram em Z 679,79 e 680,12. As diferenças entre os quadros incluem variação de streaming e de tempo de amostragem.

| Medição do cliente | Triângulos sem sombras | Chamadas sem sombras | Instâncias analisadas | Memória em MB |
| --- | ---: | ---: | ---: | ---: |
| Aproximação antes | 67.639 | 151 | 6.973 | 1.874,4 |
| Aproximação depois | 76.393 | 158 | 7.481 | 1.894,1 |
| Volante parado antes | 122.687 | 331 | 7.027 | 1.910,8 |
| Volante parado depois | 124.634 | 334 | 7.535 | 1.936,6 |

SceneAnalysisService com todos os passes exceto Shadows e memória total de Stats. Uma amostra por enquadramento. Memória de clipes em ambas as sessões de 5.749 bytes na aproximação e 865 no carro parado. Áudio carregado de 2.855.114 bytes nas quatro leituras. Não atribuir toda a variação de memória ao cenário. Sem série de FPS, medição em celular ou dupla nesta etapa.

## Percurso e auditoria

O ensaio usou posicionamento inicial por MCP e trechos caminhados com Humanoid.MoveTo. Com câmera padrão, o R6 [entrou na baia](art/remaster-1/a-pe.jpg), abriu [Teste do gerador](art/remaster-1/leitura.jpg) com E, [embarcou](art/remaster-1/embarque.jpg) e [dirigiu](art/remaster-1/conducao.jpg). A pé, passou à frente do compressor e dos pneus e chegou a 4,10 studs do FuelFiller. O bocal permaneceu em (−709,68 / 8,64 / 740,67). Não houve transferência de combustível nesta entrega.

Após a saída, [fachada](art/remaster-1/fachada.jpg), [baia](art/remaster-1/interior.jpg) e [rua](art/remaster-1/rua.jpg) ficaram livres para inspeção. Com o veículo estacionado na avenida, a [luz da oficina](art/remaster-1/aberta-oficina.jpg) permaneceu acesa enquanto o [avatar exposto](art/remaster-1/pedra.jpg) petrificou. A oficina não oferece abrigo. O contorno menta e a imobilização acompanharam o campo real. Depois do ciclo, o piloto cruzou a [travessia](art/remaster-1/travessia.jpg) até Z 604,41 e desembarcou com Espaço.

Em Edit, nenhum colisor novo invadiu a caixa de 27,29 × 10 × 115 centrada em (0 / 5,1 / 74) no referencial da garagem. Foram 24 raios contra o conjunto novo, a cada 5 studs de Z local 17 a 132, sem interceptar a direção do centro do Olho. A avaliação visual inclui também as peças sem consulta física.

**Base para as demais entregas.** [Vista geral em Edit](art/remaster-1/bairro.jpg), [casa](art/remaster-1/casa.jpg), [primeiro galão](art/remaster-1/posto.jpg) e [povoado](art/remaster-1/povoado.jpg) antes da montagem. Nas vistas distantes, mover só a câmera deixou partes descarregadas. A inspeção do [abrigo](art/remaster-1/abrigo.jpg), [corte e último galão](art/remaster-1/ultimo.jpg) e [chegada](art/remaster-1/chegada.jpg) foi repetida com o avatar no local e luz experimental no cliente, antes da montagem. Essas vistas documentam geometria e acessos, sem validar a viagem integral nem a luz final do restante da rota.

## Avaliação do Olho

| Estado | Captura do ciclo real, sem botão de teste |
| --- | --- |
| Adormecido | ![Linha acobreada](art/remaster-1/adormecido.jpg) |
| Despertando | ![Busca lateral e aviso amarelo](art/remaster-1/despertando.jpg) |
| Acordado | ![Íris central e campo ativo](art/remaster-1/acordado.jpg) |

Na [luz anterior ao aviso](art/remaster-1/antes-aviso.jpg) e [com o Olho aberto antes da revisão](art/remaster-1/antes-campo.jpg), o céu rosado aproximava o tom da fenda do horizonte. O novo céu separa melhor a linha acobreada do fundo. Os avisos foram capturados em momentos diferentes da abertura. A busca lateral, a fixação central e a contração da pupila distinguem as fases. A abertura domina o eixo da estrada, mas a esclera muito clara e os veios discretos reduzem a força do vermelho em relação à prancha.

| Opção | Coerência, presença e leitura | Identidade e custo |
| --- | --- | --- |
| Preservar agora | A abertura orgânica contrasta com as máquinas, mantém a escala e distingue os três estados. | Conserva a busca irregular e a expressão atual. Sem custo novo de geometria ou animação. |
| Refinar o acabamento se autorizado | Testar o contraste da íris e a dissolução das bordas para aproximar o vermelho da prancha sem ampliar a fenda. | Preserva a assinatura do olhar. Custo intermediário de calibrar cores, veios e luminosidade em toda a rota, com nova medição de transparências. |
| Reconstruir | Permitiria outra silhueta e mais relevo, com risco de perder a imponência no horizonte e esconder a antecipação do aviso. | Risco de descaracterizar a busca. Custo alto de refazer malhas, sincronização visual, recortes, tempestade e testes por distância. |

**Recomendação.** Preservar a versão atual. Se houver autorização futura, comparar primeiro um estudo isolado de contraste. Nenhuma mudança na geometria, materiais, expressão, animação, posição ou estados do Olho. A condição em `applyDusk` apenas evita sobrescrever a iluminação autoral.
