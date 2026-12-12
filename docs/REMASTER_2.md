# Da janela à Praça dos Ipês · 12/12/2026

![Retorno ao R6 após a introdução](art/remaster-2/controle.jpg)

Na casa 17, a sombra das cortinas enquadra a saída da varanda. A chave já não está no gancho. A luz sobre o rádio destaca a letra de Nina. Na praça, as etiquetas continuam nas malas e o último ônibus deixou uma lista. Os toldos listrados identificam as lojas na volta. A baia permanece aberta no fim da avenida.

## Comparação no cliente

Play solo R6, 1625 × 764, câmera de perspectiva a 70°, HUD provisória, entardecer da entrega 1 e partida em espera. As imagens abaixo usam posições controladas no cliente. O avatar ficou perto de (−713, 10, 692). Valores em studs, com câmera e alvo em coordenadas mundiais. O streaming afeta partes distantes e os primeiros quadros dos letreiros. As imagens do percurso abaixo mostram também o avatar junto aos registros.

| Vista e posição → alvo | Antes | Depois |
| --- | --- | --- |
| Rádio · -756 / 11.6 / 759 → -754 / 9.6 / 773 | ![Antes](art/remaster-2/antes-quarto.jpg) | ![Depois](art/remaster-2/depois-quarto.jpg) |
| Varanda · -747 / 11 / 731 → -752 / 13 / 757 | ![Antes](art/remaster-2/antes-casa.jpg) | ![Depois](art/remaster-2/depois-casa.jpg) |
| Avenida · -711 / 11.6 / 707 → -711 / 11 / 632 | ![Antes](art/remaster-2/antes-rua.jpg) | ![Depois](art/remaster-2/depois-rua.jpg) |
| Praça · -686 / 11.5 / 624 → -654 / 10 / 636 | ![Antes](art/remaster-2/antes-praca.jpg) | ![Depois](art/remaster-2/depois-praca.jpg) |
| Mercearia · -733 / 11.4 / 672 → -750 / 10 / 671 | ![Antes](art/remaster-2/antes-loja.jpg) | ![Depois](art/remaster-2/depois-loja.jpg) |
| Janela · -757.733 / 10.271 / 760.316 → -756.547 / 12.022 / 750.542 | ![Antes](art/remaster-2/antes-janela.jpg) | ![Depois](art/remaster-2/depois-janela.jpg) |
| Comércio · -709 / 11.5 / 596 → -710 / 12 / 545 | ![Antes](art/remaster-2/antes-esquina.jpg) | ![Depois](art/remaster-2/depois-esquina.jpg) |
| Saída · -756 / 11.2 / 772 → -750 / 10 / 756 | ![Antes](art/remaster-2/antes-porta.jpg) | ![Depois](art/remaster-2/depois-porta.jpg) |

## Percurso em Play

| Passagem | Observação |
| --- | --- |
| [Saída da varanda](art/remaster-2/fenda.jpg) e [legenda](art/remaster-2/retorno.jpg) | Nascimento R6 na casa. O movimento pela janela termina acima da rua. A fenda fica entre a encosta e os cabos. Na primeira passagem a câmera voltou a Y 8,55, junto à cama. O ajuste em CityOpening passou a enquadrar a porta a Y 13,98. Em outro nascimento, Espaço removeu a sobreposição e devolveu a câmera Custom na mesma altura. |
| [Bilhete de Nina](art/remaster-2/nina.jpg) | Movimentos por Humanoid:MoveTo desde o nascimento. E abriu o bilhete a 4,89 studs. O painel fechou ao sair pela porta. Caminhada pelo acesso da varanda, passeio oeste e faixa até a praça. |
| [Mural](art/remaster-2/mural.jpg) e [último ônibus](art/remaster-2/lista.jpg) | E abriu o comunicado a 5,63 studs e a lista a 5,90. Contorno do chafariz, retorno pela travessia e caminhada até a oficina. |
| [Embarque](art/remaster-2/piloto.jpg), [saída](art/remaster-2/avenida.jpg) e [faixa](art/remaster-2/travessia.jpg) | E a 3,54 studs do DriverSeat. W mudou a partida de Ready para Active. Paradas em Z 672,31 e 636,24 com o eixo em X −711. A última vista alinha a câmera com o sentido de marcha. |
| [Sobrado](art/remaster-2/lia.jpg) | R6 subiu os degraus, contornou a cama pelo lado do guarda-corpo e abriu o diário de Lia com E a 4,03 studs. Ir direto do patamar até a mesa esbarra na cabeceira. |

**Demais visitas.** Para isolar as entradas, o teste reposicionou o avatar do lado de fora de cada imóvel. Ele entrou a pé e ativou o prompt com InputHoldBegin e InputHoldEnd. O título da janela de leitura confirmou o registro. As distâncias são as do teste bem-sucedido. Na [casa dos fundos](art/remaster-2/olavo.jpg), foi preciso aproximar-se pelo lado da mesa para ter linha de visão.

| Interior | Registro | Distância em studs |
| --- | --- | ---: |
| Casa verde | Bilhete de Joana | 4,08 |
| Casa de esquina | Receita de Dona Nair | 5,32 |
| Casa dos fundos | Lista de Olavo | 4,31 |
| Casa do fim da rua | Carta de Miguel | 5,19 |
| Pensão | Livro de hóspedes de Célia | 4,58 |
| Farmácia | Registro de Clara | 4,45 |
| Correios | Última rota de Bento | 4,52 |
| [Mercearia](art/remaster-2/rosa.jpg) | Caderno de Rosa | 4,50 |

**Encaixes.** Na cena integrada, o segmento da câmera desde WindowStart até 12 studs além de WindowEnd passou livre pelas caixas orientadas das peças novas, inclusive as sem consulta física. Do fim do segmento e de 53 posições no eixo da avenida (X −711, Y 12, Z de 735 a 475 a cada 5), o teste de 400 studs na direção do centro do Olho também passou livre. As capturas complementam o teste no centro da fenda.

## Custo observado

Uma amostra por vista no cliente com SceneAnalysisService, excluindo Shadows. Mesma sequência de posições da tabela de imagens. Duas sessões, com variação de streaming e de tempo até a coleta.

| Vista | Triângulos antes → depois | Chamadas antes → depois |
| --- | ---: | ---: |
| Rádio | 8.649 → 11.711 | 31 → 36 |
| Varanda | 34.175 → 36.991 | 76 → 78 |
| Avenida | 92.606 → 111.113 | 240 → 241 |
| Praça | 51.636 → 52.780 | 107 → 104 |
| Mercearia | 5.055 → 6.847 | 26 → 27 |
| Janela | 94.982 → 111.807 | 267 → 243 |
| Comércio | 73.983 → 90.049 | 236 → 250 |
| Saída | 64.077 → 73.677 | 136 → 133 |

A composição do cliente passou de 7.517 para 8.977 instâncias. A memória total de Stats variou de 1.767 a 1.827 MB antes e de 1.835 a 1.837 MB depois. As leituras incluem outros sistemas e não isolam o custo das peças. Sem série de FPS, celular ou dupla. O console repetiu o aviso de tipo do asset 203785492. Sem erro novo do capítulo nas sessões conferidas. [Modelo e medidas](../assets/CATALOG.md) · [Cópia do place](../assets/places/eye-m5.1-remaster-2.rbxl).
