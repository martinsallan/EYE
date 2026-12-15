# Design do jogo

[Início](../README.md) · [Regras aprovadas](#regras-da-viagem) · [Criaturas](#criaturas) · [Ritmo](#ritmo-e-progressão) · [Versão jogável](#como-jogar)

**Decisões aprovadas para desenvolvimento.** Os valores iniciais orientam os testes. O [primeiro bloco](../README.md#primeiro-bloco) organiza a implementação. A [versão jogável atual](#como-jogar) implementa a etapa 6.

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

**Primeiro bloco · etapa 6.** Veja ou pule a abertura, atravesse a praça dos Ipês e procure o carro na oficina da Nina. A primeira aceleração inicia o ciclo compartilhado. O Posto do Viaduto é uma parada no caminho da Torre do Eclipse. Os 100 km são a meta da viagem completa.

| Ação | Controle |
| --- | --- |
| Embarcar | Com o carro parado, aproxime-se da porta livre e pressione **E** ou use a ação indicada. O banco fica reservado durante a subida de 1,78 s. Os dois lados podem ser usados em paralelo. |
| Dirigir | Use **WASD**, setas, direcional do controle ou botões de toque. O analógico esquerdo dosa o esterçamento. Solte o acelerador para perder velocidade aos poucos. Pressione a direção de marcha oposta para frear e mantenha pressionada para inverter a marcha após a parada. |
| Desembarcar | Use o salto (**Espaço** no teclado). A descida leva 1,48 s. Em movimento, durante o agarrão da Escultura ou sem espaço para abrir a porta, a saída é imediata. |
| Pegar, guardar ou retirar | **Q**, **Y** ou toque no comando. Use o encaixe indicado, atrás do carro parado. |
| Colocar no chão | **Z**, **↓ do direcional** a pé ou toque em **Pôr no chão**. |
| Religar, encher, extrair ou abastecer | Segure **R**, **LT** ou o botão na tela. Solte para interromper. Também é possível clicar e segurar com o mouse. |
| Resgatar | A pé, a até 7 studs e sem obstáculos, segure **F**, **LB** ou o botão na tela por 5 s. |
| Recomeçar | Após a derrota, qualquer jogador pode pressionar **F**, **LB** ou tocar em **Recomeçar na oficina** para todo o grupo. |

Os dois assentos ficam expostos. O carro continua dirigível em todas as fases. O tanque paga apenas a distância percorrida, inclusive em ré. Guarde ou deposite o galão antes de embarcar. O tanque vazio impede o deslocamento e permite buscar combustível a pé.

### Reabastecer e partir

1. A partir da primeira aceleração, procure os galões de chapa óxido com X estampado. Na estrada há 4 unidades na saída, um vazio no povoado, 16 na reserva da Casa Seca e 6 no corte. Na loja há um vazio do lado do café e outro com 3 no estoque.
2. Contorne o balcão e segure a alavanca **BOMBA** por 2,4 s contínuos. A posição da alavanca, o piloto, o mostrador e o som indicam o resultado. É possível religar com as mãos livres enquanto outra pessoa busca o recipiente.
3. Leve um galão à frente da bomba ou procure a conexão de latão na traseira da sucata no pátio. A sucata funciona mesmo com a bomba desligada. Cada fonte atende uma pessoa por vez. Use as duas em paralelo.
4. Aproxime-se da tampa dourada pela traseira do carro parado. O motorista pode aguardar no banco. Soltar o comando, perder alcance ou passagem, defender-se ou iniciar um resgate interrompe o fluxo. Se o carro partir, o bocal fecha. Só a parcela já transferida muda de lugar.
5. Guarde o recipiente em um dos dois encaixes à esquerda do tanque ou deixe-o em piso livre para um aliado. Aproxime-se do encaixe desejado e confira o número. A série de marcas na lata indica o nível. A interface mostra a quantidade e a capacidade livre.

Fontes, galões e encaixes persistem entre aberturas. O pátio, o carro e as interações não protegem da exposição. Só o reinício da viagem recompõe as reservas.

### Primeiro abrigo

Passe pelo posto da saída, pelo povoado e pelo corte de rocha. No pé do viaduto, entre na loja pela frente ou pela lateral. A HUD indica **Em abrigo** quando o centro do personagem cruza a soleira. A rua, a marquise, as paradas anteriores e o telhado ficam expostos. O fechamento interrompe a exposição. Depois da abertura, volte ao carro e passe sob o viaduto. O asfalto continua por 96 studs a partir do marco do posto.

### Chegar atrasado de carro

- **Aproximação.** Na primeira abertura com ocupantes, a Escultura procura espaço cerca de 50 studs atrás do carro, com variação de 3 studs e alternativas na via. Depois permanece onde congelou. A câmera continua livre. Observe a distância e a direção no painel, o ruído dos passos e o aviso do bote.
- **Fuga solo.** No bote de 0,85 s, desvie se houver pista livre. Se ela se apoiar, uma frenagem firme ou uma curva que desloque a traseira pode soltá-la. Retome a aceleração quando perder o contato. Pequenas oscilações se compensam. A Escultura precisa de 2,35 s para se recompor após errar ou soltar.
- **Agarrão.** Cada mão reduz o limite à frente em 19%. Com duas mãos o carro ainda chega a 19,84 studs/s e com uma chega a 25,92. Após 0,85 s de apoio, ela pode levantar a mão do lado do alvo. A outra precisa continuar firme. O aviso lateral precede 1,15 s de preparação e 0,46 s de avanço. Sair do banco interrompe o ataque e deixa o jogador exposto a pé.
- **Passageiro.** Pressione duas vezes por mão, com ao menos 0,2 s entre comandos. Use **G / RB** para a direita ou a única mão restante, **H / Y** para a esquerda quando houver duas. No toque ou mouse, use o botão do lado desejado. O número indica quantas pressões faltam. Durante o ataque, solte a mão que sustenta o peso.
- **Captura.** A vítima cai fora do carro. Se era o piloto, o carro para e o aliado pode assumir. Se era o passageiro, a direção continua livre. O resgate e a recuperação solo aguardam o fechamento. A Escultura fica imóvel enquanto o veículo segue viagem.

### Enfrentar a Escultura a pé

- **Aproximação.** Sem ocupantes, a primeira abertura procura um ponto livre da estrada a cerca de 126 studs, preferindo o trecho atrás do grupo. O ruído precede a aparição gradual. Depois, a Escultura conserva a posição entre ciclos. A visão alcança 230 studs e a busca próxima usa 44. O interior pode atrair a investigação a até 170. A preferência pelo alvo atual equivale a 18 studs. Perder contato por 2,8 s encerra a reserva e após 5 s a busca volta à estrada.
- **Movimento.** Busca a 8 studs/s e perseguição a 17. Entre 45 e 94 studs, se houver corredor livre, ela trava a direção e se comprime por 0,94 s. A arrancada chega a 34,56 studs/s por até 0,98 s. Há 1,22 s de recuperação e ao menos 4,6 s até preparar nova arrancada. Desvie de lado. O contato com o corpo durante a corrida não captura.
- **Golpe.** Na rua ela prepara a mão a até 14 studs. Na fachada, observa o vão, apoia-se na borda ou procura outra abertura. Afaste-se durante os 1,05 s de preparação. O braço avança em 0,32 s para o ponto escolhido. O alvo precisa continuar ao alcance dos dedos (2,65 studs), com passagem livre. Uma abertura permite tentativas até 4,6 studs para dentro, conforme a geometria.
- **Captura.** Interrompe o resgate, solta o galão perto da vítima e incapacita no local. Vítimas de agarrão e jogadores sob proteção de recuperação ou soltura ficam fora da seleção. Só após o fechamento um aliado pode iniciar os 5 s de socorro. Em solo, a segunda chance exige os 5 s e o fim do bloqueio. Uma queda por exposição continua permitindo socorro durante a abertura.

### Defesa no posto

- **Despertar.** Entre seis habitantes em pé, sentados, ajoelhados ou agachados, desperta um em solo ou dois em grupo. O sorteio ocorre a cada abertura. Cada um reserva um alvo a pé a até 42 studs do centro do posto. O fechamento solta todos e congela os corpos no lugar. Só o reinício recompõe a cena inicial.
- **Investida.** Após 1,3 s para despertar, caminham a 4,6 studs/s. Com passagem livre a até 12 studs, travam a direção por 1,05 s. Observe o ombro recuar, as fendas clarearem e o estalo. Desvie de lado. A arrancada chega a 32 studs/s por 0,44 s. Ao errar, param por 1,55 s.
- **Defesa.** Use **G**, **RB** ou o botão na tela a até 6 studs. O comando prioriza soltar um aliado imediatamente, inclusive durante a recarga. Empurrar interrompe por 2,4 s e exige 3,5 s entre usos. A defesa não mata.
- **Agarrão.** A investida captura a até 2,7 studs. O galão fica no chão perto da vítima e o resgate em curso é cancelado. Pressione a defesa seis vezes para escapar. O servidor aceita uma pressão a cada 0,14 s. O arrasto anda a 6 studs/s e busca uma saída livre. A exposição começa ao cruzar a soleira. A vítima é solta no exterior, ao perder a rota sem alternativa ou após 9 s no máximo. A soltura impede nova captura por 3 s e mantém a exposição normal. Chegar a 100% encerra o agarrão e aplica as regras de queda.

### Decisões de sobrevivência da etapa 2

- **Queda.** A 100%, a pedra deixa o personagem imóvel até a recuperação. Fechar o Olho ou estar na loja só desfaz pedra parcial. A câmera acompanha um aliado disponível. O ocupante cai fora do carro e libera o assento. Se era o piloto, o carro para. Ao cair ou sair, o jogador deixa o galão no piso livre próximo, com o saldo preservado.
- **Resgate.** A pedra permite socorro ainda durante a abertura. Só um aliado por vez pode ajudar a mesma vítima. Soltar o comando, perder o foco, afastar-se, perder a passagem ou perder um dos participantes cancela o progresso. Ao recuperar-se, o jogador volta a 0% com mobilidade normal e 6 s de proteção contra exposição.
- **Solo.** Quem parte sozinho tem uma recuperação automática após 5 s. A entrada de outro jogador encerra a elegibilidade pelo resto da viagem, mesmo que ele saia. Uma recuperação já iniciada termina normalmente. Se todos caírem sem recuperação pendente, ou o último aliado capaz de ajudar sair, a viagem termina.
- **Reentrada.** Durante a viagem, reiniciar manualmente o personagem conta como queda. Se já estiver caído, o jogador volta na mesma condição e posição. A reconexão na mesma viagem preserva pedra e incapacitação. Novos participantes entram pela oficina. O reinício coletivo repõe o carro e os personagens na oficina, restaura os galões e as fontes nas posições iniciais e desliga a bomba, sem repetir a introdução. Acelerar inicia o novo ciclo.

### Ritmo provisório do trecho

| Medida | Valor da etapa 6 |
| --- | --- |
| Oficina até a altura da loja | Cerca de 2.014 studs. Com arrancada progressiva e máxima de 32 studs/s, são cerca de 64 s em linha reta. A máxima em ré é 14 studs/s. A frenagem a partir de 32 ocupa cerca de 14,6 studs em piso plano. Durante o agarrão, o freio mantém a desaceleração de 32 studs/s² até parar. |
| Até a porta | Estimativa de 67–70 s com frenagem e desembarque. Uma parada de 10 s e nova aceleração levam a cerca de 79–82 s. Confirmar em Play. |
| Ciclo desde a partida | 58 s adormecido, 14 s de aviso e 28 s acordado. Exposição dos 72 aos 100 s. |
| Combustível | 66,56 de 110 unidades na saída. A 0,032 por stud, são 2.080 studs iniciais e 3.437,5 por tanque cheio. Após 2.014,4 sobram 2,10 unidades, cerca de 66 studs para manobrar diante de uma saída asfaltada de 96. Cada unidade recuperada dá 31,25 studs. Os 15 km continuam como referência da viagem futura. |
| Transferências | Galão de 16 unidades, equivalente a 500 studs. A bomba fornece 112 a 3,2/s. A sucata fornece 12 a 1,5/s. O bocal recebe 4/s. Cada transferência leva 0,45 s de preparo. |
| Janela após o fechamento | Resgate de 5 s, alavanca de 2,4 s, enchimento de 5,45 s e despejo de 4,45 s somam 17,3 s. Um segundo enchimento eleva o total a 22,75 s. Sobram cerca de 35 s até o aviso para deslocamentos, busca e organização. |
| Petrificação | +6 pontos percentuais/s sob exposição, queda em 16,67 s partindo de zero. Recuperação parcial de 6 pontos/s na loja ou com o Olho adormecido. A velocidade a pé tende a 65% antes da imobilização. |

Em linha reta, sem limites de mapa ou combustível, o carro faria cerca de 2.284 studs até a abertura e mais 896 nos 28 s seguintes. Com frenagem firme, 18 s parado e retomada, chega à abertura com cerca de 1.676 studs percorridos. Faltam 338 até a loja, cerca de 10,6 s a plena velocidade. A exposição de 6 pontos/s deixa cerca de 6 s adicionais para manobrar, parar e entrar. Sem abrigo nem captura, a queda ocorre aos 88,67 s e a recuperação solo aos 93,67 s, com proteção até 99,67 s.

A arrancada de 38 studs/s recupera 6 studs/s contra o carro a 32. Com aceleração de 82 studs/s² e cerca de 9 s de arrancada, o ganho teórico é de 45 studs, suficiente para fechar os cerca de 35 até o apoio. Se não alcançar, a Escultura reduz o ritmo por 1,2 s. Os valores são provisórios.

## Roteiro de playtest

Use o ciclo real. O botão de teste visual do Studio muda somente a apresentação do Olho. No celular, confira os comandos de toque e a leitura com a tela na horizontal.

**Solo**

1. Vá direto à loja, freie, desembarque e entre antes dos 72 s. Sobreviva aos Petrificados. Compare com a chegada atrasada abaixo.
2. Após o fechamento, pegue o vazio, deixe-o junto ao mobiliário e recupere-o. Religue a bomba. Solte no meio do enchimento, retome e faça o mesmo na tampa. Verifique o excedente ao completar o tanque em várias viagens.
3. Esgote a sucata com um recipiente vazio, guarde dois galões e dirija em curva e ré. Retire um e siga sob o viaduto. Em outra partida, gaste a margem com desvios, volte a pé à fonte e recupere o carro vazio.

- Pare por 18 s antes do aviso. Compare acelerar em linha reta, desviar no bote e frear após o contato. Teste também ré, tanque vazio, desembarque e entrada na loja. Confira se o carro segue livre ao fechar e se a criatura desperta na posição anterior.

- Escute a aproximação na estrada, desvie da arrancada e mude de direção depois que a mão subir. Compare uma janela com o fundo da loja. Confira os apoios na curva e o congelamento durante o golpe. Teste captura, recuperação, nova queda e reinício.

- Teste a esquiva lateral, o empurrão e a fuga. Deixe o arrasto terminar pelas duas portas. Observe a exposição e o congelamento no fechamento. Repita com o carro bloqueando uma saída.

1. Compare a chegada direta com uma parada de 10 s. Cruze as duas portas e confira a recuperação parcial e a velocidade.
2. Fique ao volante durante a abertura inteira. Confira parada, saída, segunda chance e proteção. Volte a dirigir. Na próxima abertura, caia com um galão e confira a derrota.
3. Recomece. Confira câmera, tanque, galões, distância e ciclo parado até acelerar. Reinicie o personagem durante a viagem para testar o consumo da chance.

**Cooperativo**

1. Repitam as duas chegadas. Na direta, dividam a busca e a alavanca. Disputem o mesmo galão, fonte e encaixe. Verifiquem que só um assume cada um. Usem a bomba e o bocal em paralelo.
2. Mantenham o piloto sentado e arranquem durante a transferência. Confiram o saldo nos dois clientes. Desconectem o portador durante o fluxo e recuperem a lata. Confiram as reservas ao reconectar.
3. Na atrasada, defendam a traseira com carga. Recuperem o galão da vítima, façam o resgate após o fechamento e partam. Provoquem derrota e confiram bomba desligada, fontes completas, seis galões, suportes livres e tanque inicial.

- Soltem cada mão separadamente e interrompam o golpe lateral. Repitam sem defesa, alternando a vítima. Confiram a direção, a troca de piloto, a saída ou desconexão durante o ataque e o resgate após fechar.

- Atraiam a Escultura por lados diferentes. Comparem a captura de quem leva um galão com a queda por exposição. Tentem socorrer antes e depois do fechamento. Reconectem a vítima após o fechamento e verifiquem a pose vista pelos dois clientes.

- Separem os alvos. Libertem um aliado durante a recarga. Tentem ajudar ao mesmo tempo e testem desconexão e reinicialização durante o arrasto.

1. Deixe um aliado na loja e o outro no carro. Alterne os assentos entre tentativas. Assuma a direção, confira a câmera do incapacitado e resgate antes ou depois do fechamento.
2. Solte no quarto segundo, afaste-se, cruze uma parede e reinicie o personagem durante a ajuda. Cada nova tentativa exige os 5 s completos. Teste a queda de quem leva combustível.
3. Entre e saia de uma partida solo antes da queda. Reconecte um incapacitado, desconecte o último aliado saudável e teste também a queda simultânea. Confira o retorno de todos à oficina por um único comando.
