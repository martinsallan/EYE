# Design de THE EYE

## Decisões de projeto

THE EYE é uma aventura de sobrevivência solo e cooperativa no Roblox. Um Olho colossal alterna entre dormir e petrificar o mundo. O jogador usa um veículo improvisado para avançar em direção à Torre do Eclipse. Exploração, som, cenário e HUD comunicam as regras. A estética é estilizada e adequada ao público jovem.

- O Olho tem três estados compartilhados. Adormecido permite avançar, despertando sinaliza o risco com som e imagem, e acordado petrifica quem estiver exposto. O Olho permanece visível e a ameaça aumenta ao longo da jornada.
- O mesmo tanque alimenta a viagem e o campo protetor, inclusive com o veículo parado. Ao zerar, o veículo perde movimento e proteção. O HUD mostra combustível e autonomia aproximada do campo.
- O campo ativo protege totalmente. Abrigos comuns reduzem a taxa de petrificação. Abrigos subterrâneos especiais podem proteger os jogadores por completo sem proteger o veículo do lado de fora. A proteção usa volumes explícitos.
- Petrificação se acumula. Avatares expostos ficam cinzentos e podem ficar incapacitados. O veículo pode recuperar petrificação parcial após restaurar proteção. Petrificação total do veículo derrota o grupo.
- O jogador avança, encontra recursos, para, avalia quanto tempo tem durante o aviso, decide se retorna ou continua e usa o que coletou para seguir viagem. A rota precisa admitir uma vitória consistente com boas decisões.
- Na visão completa, a rota tem cerca de 100 km, passa por regiões abandonadas e termina com três geradores na Torre do Eclipse. O eclipse artificial bloqueia o olhar e devolve as cores ao mundo.

## Hipóteses do protótipo original

Esta seção e os critérios seguintes preservam o escopo de teste inicial. Para o M5.1, use as decisões do primeiro capítulo abaixo.

- Começar com proteção automática ao abrir o Olho, se houver combustível, e imobilizar o veículo enquanto o campo estiver ativo. Conferir no primeiro ciclo jogável se sobra uma decisão interessante durante o aviso. O briefing alterna usos de “despertar”, então esta hipótese usa `Despertando` como aviso e `Acordado` como início da exposição.
- Usar rota fixa e curta, com pelo menos dois pontos de coleta e combustível suficiente para um caminho vitorioso. Ajustar duração dos estados, velocidade, consumo, taxas de petrificação e distribuição de recursos após os testes.
- Usar eficiência do gerador como a primeira melhoria. Alarme antecipado, blindagem, tanque, motor, bateria e resgates cooperativos ficam para avaliação posterior. Definir limite de jogadores depois dos testes com dois clientes.

## Critérios do protótipo

- Iniciar uma partida, avançar, parar e explorar. Observar os três estados do Olho e entender o aviso antes da primeira petrificação.
- Coletar combustível e transferi-lo ao veículo. Observar consumo distinto em viagem e com campo ativo. Recuperar uma reserva crítica ao decidir explorar.
- Comparar exposição, abrigo parcial e campo ativo. Observar recuperação parcial e provocar derrota ao deixar o veículo petrificar por completo.
- Instalar uma melhoria que aumente a autonomia de proteção. Chegar ao destino para vencer. Após vitória ou derrota, reiniciar e verificar que os estados da partida foram restaurados.
- Verificar primeiro solo e depois com dois clientes. Cada cliente deve observar o mesmo estado compartilhado do veículo, do Olho e da partida.

O protótipo estabeleceu uma chegada funcional e uma apresentação inicial. Combate, NPCs hostis, fome, sede, crafting, inventário complexo, persistência, matchmaking, geração infinita, monetização e final cinematográfico ficam fora do escopo do primeiro capítulo.

## Primeiro capítulo completo

A estrada segue a avenida na cota da oficina. O corte de rocha marca o trecho da antiga subida. A [direção de arte](ART_DIRECTION.md) orienta a produção visual. A composição da HUD permanece provisória.

A abertura começa na casa do bairro. A viagem começa com a partida da oficina e termina no posto ao pé do viaduto, seguida da opção de reiniciar. Ele apresenta o ciclo do Olho, o custo de manter o campo, a coleta de combustível a pé, o abrigo parcial e a melhoria do gerador. O jogador aprende a decidir quanto pode gastar explorando durante a mesma viagem em que aprende os controles.

| Área | Decisão do jogador | O que o jogo precisa comunicar |
| --- | --- | --- |
| Oficina e saída | Embarcar, avançar e escolher onde parar para o primeiro abastecimento. | A estrada e o posto orientam a chegada. O galão e a boca do tanque são reconhecíveis à distância de uso. A parada deixa o caminho de ida e volta claro. |
| Povoado petrificado | Voltar com o necessário, instalar a melhoria ou gastar mais tempo buscando o galão da casa seca. | A duração do aviso e o caminho de retorno permitem avaliar o desvio. O abrigo reduz a exposição e o campo ativo a bloqueia. O HUD mostra a diferença de autonomia depois da melhoria. |
| Corte de rocha e viaduto | Parar para o último galão ou seguir com reserva para deslocamento e abertura. | O jogador distingue o combustível necessário para percorrer a estrada da autonomia do campo. O posto deixa clara a chegada e o que acontece depois dela. |

- **Condução.** O piloto acelera, freia ao soltar o acelerador, dá ré e escolhe a direção da viagem. O carro pode sair da estrada por terreno transitável. A inclinação acompanha o chão e as rodas respondem ao movimento. A abertura do Olho e o esgotamento do tanque imobilizam o carro.
- **Interações.** O tanque abastece a viagem e o campo. Dar feedback visual e sonoro ao coletar, carregar e transferir combustível, instalar o gerador e receber proteção ou exposição. Fazer os efeitos acompanhar o resultado real de cada ação.
- **Modelos e efeitos.** O Olho tem uma silhueta estilizada e legível em cada fase. Ele se revela perto do horizonte nos trechos abertos, dentro do enquadramento de quem olha para a estrada. As bordas das pálpebras se dissolvem no céu, e a íris percorre a fenda de um lado a outro durante o despertar. O veículo deve parecer montado na oficina, com tanque, motor e pontos de embarque reconhecíveis. Usar materiais, iluminação e animação para reforçar o estado do Olho, do campo e da petrificação. A entrada do abrigo e as marcas do campo devem corresponder ao espaço que oferece proteção.
- **Som e interface.** Dar assinaturas distintas ao aviso, à abertura e à falha ou restauração do campo. Motor, rodagem e ambiência devem deixar espaço para esses sinais. Repetir a informação essencial com forma, movimento ou texto. Verificar o HUD durante direção e exploração em tela pequena.
- **Desfechos.** Comunicar vitória na chegada, derrota por petrificação do veículo e reinício na oficina. A incapacidade do avatar e o resgate ficam previstos para o M8. A partida solo e a dupla precisam admitir a mesma sequência de ações básicas.

Usar os valores atuais de ciclo, consumo e recursos como base de produção. O ajuste de ritmo, dificuldade e reserva vem depois que o usuário jogar o capítulo completo.
