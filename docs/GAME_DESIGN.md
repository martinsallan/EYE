# Design do jogo

[Início](../README.md) · [Regras aprovadas](#regras-da-viagem) · [Criaturas](#criaturas) · [Ritmo](#ritmo-e-progressão) · [Versão jogável](#como-jogar)

**Decisões aprovadas para desenvolvimento.** Os valores iniciais orientam os testes. O [primeiro bloco proposto](../README.md#primeiro-bloco-proposto) organiza a implementação. A [versão jogável atual](#como-jogar) ainda usa as regras anteriores.

## Regras da viagem

Uma entidade no céu petrificou grande parte da humanidade. Sozinho ou em grupo, o jogador sai de casa no bairro dos Ipês, atravessa a praça e encontra o carro na oficina da Nina. O objetivo é percorrer cerca de **100 km até a Torre do Eclipse** e devolver as cores ao mundo.

A viagem é contínua, sem capítulos. A distância percorrida indica o progresso. A estrada conduz o grupo por regiões distintas, com limites naturais nas laterais e liberdade para sair da pista, visitar estabelecimentos e voltar pelo caminho. O viaduto faz parte do trecho inicial.

| Fase do Olho | O que muda | Decisão do jogador |
| --- | --- | --- |
| Adormecido | As criaturas ficam imóveis. A petrificação parcial recua. | Dirigir, explorar, sinalizar paradas e repor combustível. |
| Despertando | O aviso sonoro e visual anuncia o perigo. As figuras dão sinais de atividade. | Terminar a coleta ou procurar abrigo enquanto há tempo. |
| Acordado | A exposição acumula pedra. A Escultura caça na rua e os Petrificados podem entrar nos estabelecimentos. | Escapar de carro ou a pé, defender-se no abrigo e ajudar aliados. |
| Fechando | A exposição cessa e as criaturas congelam onde estão. | Resgatar incapacitados, conferir reservas e seguir viagem. |

### Veículo e combustível

- **Direção livre e manual** com aceleração, frenagem, ré e desvios. O motorista continua no controle durante a abertura. O carro não oferece escudo nem proteção parcial contra o Olho.
- **O consumo depende apenas da distância percorrida**, inclusive em ré. Com o tanque vazio, o carro para e o grupo pode buscar combustível a pé.
- **Combustível é o único recurso essencial inicial.** Encher galões reutilizáveis em postos, reservatórios ou veículos abandonados. Carregá-los até o bocal e abastecer manualmente. Alguns locais exigem uma ação simples, como religar a bomba.
- Cada jogador carrega **um objeto grande por vez**. Galões cheios ou vazios ocupam encaixes físicos limitados no carro. As fontes devem ser frequentes o suficiente para que a capacidade de transporte motive as paradas.
- Passageiros observam a estrada, sinalizam locais, administram reservas e ajudam durante perseguições. Toda ação necessária à sobrevivência tem uma alternativa solo.
- Ficam fora do escopo atual o piloto automático, o gerador veicular e suas melhorias, a derrota por petrificação do carro, danos, manutenção e troca de componentes.

### Abrigos e exposição

Os estabelecimentos exploráveis substituem os abrigos isolados com galões. **O interior protege da exposição ao Olho, mas os Petrificados conseguem entrar.** A Escultura permanece do lado de fora e pode alcançar quem fica perto de portas e janelas.

Na rua ou no carro, a pedra avança pelo corpo e reduz moderadamente a mobilidade. A petrificação **parcial** regride automaticamente sob abrigo ou com o Olho fechado. O grupo não precisa carregar um recurso de cura. A petrificação completa incapacita o sobrevivente.

## Criaturas

### Petrificados

Distribuir habitantes manualmente em estabelecimentos e pontos específicos da estrada. Usar quatro poses iniciais reutilizáveis — em pé, sentados, ajoelhados e agachados. A cada abertura, sortear uma parte das figuras com um limite por estabelecimento.

1. O Petrificado anda devagar e faz investidas rápidas em linha reta. Ele pode entrar no abrigo.
2. O jogador pode desviar, usar obstáculos ou empurrá-lo. O empurrão derruba ou interrompe a criatura por pouco tempo e exige uma pausa antes de ser repetido. A defesa é não letal.
3. Ao alcançar alguém, a figura agarra a vítima e tenta arrastá-la para o exterior. Uma interação rápida permite escapar sozinho. Um aliado pode soltar a vítima imediatamente.
4. Quando o Olho fecha, a figura congela onde parou e o arrasto termina.

### Escultura

Há **uma Escultura por partida**. Após a introdução, ela desperta a cada abertura. Aproxima-se de longe, inicialmente fora do campo de visão, anunciada pelo som de pedra e passos pesados. Ao fechar o Olho, congela de imediato.

| Situação | Comportamento e resposta |
| --- | --- |
| A pé | Alterna movimentos lentos com arrancadas muito rápidas. Para escapar, usar obstáculos e alcançar uma construção. |
| No abrigo | Escala fachadas, circula pelo prédio, aproxima o rosto de janelas e tenta alcançar quem fica junto às aberturas. |
| Na estrada | Nas arrancadas, supera ligeiramente a velocidade máxima do carro. Os intervalos de recuperação permitem ganhar distância. |
| Em contato com o carro | Agarra a traseira, reduz a velocidade e tenta capturar passageiros pelas laterais. Os passageiros soltam as mãos da Escultura do carro. Em solo, o motorista usa manobras evasivas. |
| Captura | A vítima fica incapacitada imediatamente. Um aliado pode resgatá-la depois que o Olho fechar. |

### Resgate e derrota

| Estado | Como sair |
| --- | --- |
| Agarrado por um Petrificado | Escapar por conta própria, receber ajuda imediata ou sobreviver até o fechamento. |
| Incapacitado por petrificação completa | Um aliado realiza uma interação de **5 segundos**. |
| Incapacitado pela Escultura | Após o fechamento, um aliado realiza o resgate de **5 segundos**. |
| Primeira incapacitação solo | Usar a única recuperação automática da partida. |
| Grupo inteiro incapacitado ou nova incapacitação solo | Derrota e opção de reiniciar. |

## Ritmo e progressão

| Medida | Referência inicial para balanceamento |
| --- | --- |
| Introdução | 1–2 minutos |
| Ciclo de 5 minutos | 4 minutos adormecido, 20 segundos de aviso e 40 segundos acordado |
| Viagem completa | 45–60 minutos, com cerca de 9–12 aberturas |
| Oportunidades de parada | 2–4 por ciclo, sem obrigação de visitar todas |
| Tanque cheio | Cerca de 15 km de autonomia |

| Distância | Experiência pretendida |
| --- | --- |
| 0–10 km | Aprender a dirigir, abastecer e se abrigar. Encontrar poucos Petrificados. |
| 10–30 km | Enfrentar perseguições completas e explorar estabelecimentos simples. |
| 30–60 km | Lidar com mais Petrificados em ambientes de circulação mais complexa. |
| 60–85 km | Escapar de uma Escultura mais agressiva e explorar sob maior pressão. |
| 85–100 km | Sobreviver aos encontros mais intensos e preparar o eclipse. |

### Expansão e final

- **Regiões previstas** — bairro, zona rural, rodovia, cidade, região industrial e território devastado. O desenho de cada trecho fica para sua implementação.
- **Paradas** — postos, mercados, fazendas, oficinas, restaurantes, hospitais, igrejas e motéis. A exploração opcional rende moedas, colecionáveis e pistas sobre a história.
- **Eventos especiais** — congestionamentos, tempestades, túneis, pontes e grandes concentrações de Petrificados.
- **Entre partidas** — distância, exploração e conclusão da jornada rendem moedas permanentes. Carro popular, caminhonete, van, esportivo e ônibus serão desbloqueáveis, com vantagens distintas.
- **Vitória** — na Torre do Eclipse, ativar três geradores durante uma última abertura prolongada. O eclipse artificial encerra a influência do Olho e devolve as cores ao mundo.

---

## Como jogar

**Versão atual · M5.1.** Estas instruções valem enquanto o novo ciclo está em desenvolvimento. O [contrato da cena](ARCHITECTURE.md#contratos-da-cena) descreve os objetos usados hoje.

A abertura começa na casa do jogador. Veja a cena ou pule para explorar o bairro. Atravesse a praça e encontre o carro na oficina da Nina. O objetivo é chegar **de carro ao posto no pé do viaduto**.

| Ação | Controle |
| --- | --- |
| Embarcar | Aproxime-se do assento e pressione **E**. |
| Dirigir | Use **WASD**, as setas, o direcional do controle ou os botões de toque. Solte o acelerador para frear e use **S** para dar ré. |
| Desembarcar | Pressione **Espaço**. |
| Abastecer | Colete um galão a pé, leve-o à tampa dourada na traseira e use a ação indicada. |
| Melhorar o campo | Instale a bobina no povoado. Acompanhe a autonomia no painel. |

### Regras ainda em vigor

| Fase do Olho | Decisão do jogador |
| --- | --- |
| Adormecido | Dirigir, explorar ou buscar recursos. A estrada admite desvios pelo terreno transitável. |
| Despertando | Usar o aviso sonoro e visual para decidir se dá tempo de voltar ou procurar abrigo. |
| Acordado | O carro para. Com combustível, o campo liga automaticamente e protege quem está dentro dele. Fora do campo, um abrigo comum reduz a exposição. |

O mesmo tanque paga o deslocamento, inclusive em ré, e o tempo de campo ativo. A melhoria do gerador reduz o consumo do campo. Sem combustível, o carro perde movimento e proteção. O tanque vazio por si só não encerra a partida.

A exposição acumula pedra. O avatar perde mobilidade. O veículo pode se recuperar de petrificação parcial quando a proteção volta. **A petrificação total do veículo derrota o grupo.** Tanto a vitória quanto a derrota permitem reiniciar na oficina. Em dupla, fase, carro e reserva são compartilhados. A exposição depende da posição de cada jogador.

### Percurso atual

| Trecho | Decisão | Sinais para o jogador |
| --- | --- | --- |
| Oficina e avenida | Onde parar para o primeiro abastecimento? | Saída visível, galão reconhecível e caminho de volta até a tampa traseira. |
| Povoado petrificado | Instalar a melhoria, voltar do armazém ou buscar o galão da Casa Seca? | Soleira do abrigo, limite do campo e segundos de autonomia após a melhoria. |
| Corte de rocha e viaduto | Parar no último galão ou seguir até o posto? | Reserva para movimento e proteção, posto de chegada e resultado da partida. |

A rota deve permitir uma vitória consistente com boas decisões, solo ou em dupla. Ameaça, proteção, coleta e falha precisam de sinais distintos. Os alertas devem sobressair ao motor e à ambiência. A [direção de arte](ART_DIRECTION.md) orienta a leitura do mundo e da interface.

## Roteiro de playtest

Este roteiro verifica a versão atual. Os critérios do próximo bloco ficam no [README](../README.md#quando-expandir).

1. Veja ou pule a abertura, leia um recado e embarque. Observe quando os instrumentos aparecem.
2. Abasteça na saída e ouça o aviso durante a viagem. Veja se dá tempo de avaliar a volta.
3. No povoado, compare rua, abrigo e campo ativo. Instale a bobina e confira a autonomia.
4. Chegue ao posto e reinicie. Em outra viagem, esgote o tanque, observe a petrificação do veículo até a derrota e reinicie.
5. Em dupla, compare os recursos compartilhados e a exposição individual. Em tela pequena, confira a leitura dos recados e o espaço para dirigir.
