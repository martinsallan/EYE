# Design de THE EYE

## Decisões de projeto

THE EYE é uma aventura de sobrevivência solo e cooperativa no Roblox. Um Olho colossal alterna entre dormir e petrificar o mundo. O jogador usa um veículo improvisado para avançar em direção à Torre do Eclipse. Exploração, som, cenário e HUD comunicam as regras. A estética é estilizada e adequada ao público jovem.

- O Olho tem três estados compartilhados. Adormecido permite avançar, despertando sinaliza o risco com som e imagem, e acordado petrifica quem estiver exposto. O Olho permanece visível e a ameaça aumenta ao longo da jornada.
- O mesmo tanque alimenta a viagem e o campo protetor, inclusive com o veículo parado. Ao zerar, o veículo perde movimento e proteção. O HUD mostra combustível e autonomia aproximada do campo.
- O campo ativo protege totalmente. Abrigos comuns reduzem a taxa de petrificação. Abrigos subterrâneos especiais podem proteger os jogadores por completo sem proteger o veículo do lado de fora. A proteção usa volumes explícitos.
- Petrificação se acumula. Avatares expostos ficam cinzentos e podem ficar incapacitados. O veículo pode recuperar petrificação parcial após restaurar proteção. Petrificação total do veículo derrota o grupo.
- O jogador avança, encontra recursos, para, avalia quanto tempo tem durante o aviso, decide se retorna ou continua e usa o que coletou para seguir viagem. A rota precisa admitir uma vitória consistente com boas decisões.
- Na visão completa, a rota tem cerca de 100 km, passa por regiões abandonadas e termina com três geradores na Torre do Eclipse. O eclipse artificial bloqueia o olhar e devolve as cores ao mundo.

## Hipóteses do protótipo

- Começar com proteção automática ao abrir o Olho, se houver combustível, e imobilizar o veículo enquanto o campo estiver ativo. Conferir no primeiro ciclo jogável se sobra uma decisão interessante durante o aviso. O briefing alterna usos de “despertar”, então esta hipótese usa `Despertando` como aviso e `Acordado` como início da exposição.
- Usar rota fixa e curta, com pelo menos dois pontos de coleta e combustível suficiente para um caminho vitorioso. Ajustar duração dos estados, velocidade, consumo, taxas de petrificação e distribuição de recursos após os testes.
- Usar eficiência do gerador como a primeira melhoria. Alarme antecipado, blindagem, tanque, motor, bateria e resgates cooperativos ficam para avaliação posterior. Definir limite de jogadores depois dos testes com dois clientes.

## Critérios do MVP

- Iniciar uma partida, avançar, parar e explorar. Observar os três estados do Olho e entender o aviso antes da primeira petrificação.
- Coletar combustível e transferi-lo ao veículo. Observar consumo distinto em viagem e com campo ativo. Recuperar uma reserva crítica ao decidir explorar.
- Comparar exposição, abrigo parcial e campo ativo. Observar recuperação parcial e provocar derrota ao deixar o veículo petrificar por completo.
- Instalar uma melhoria que aumente a autonomia de proteção. Chegar ao destino para vencer. Após vitória ou derrota, reiniciar e verificar que os estados da partida foram restaurados.
- Verificar primeiro solo e depois com dois clientes. Cada cliente deve observar o mesmo estado compartilhado do veículo, do Olho e da partida.

O teste de design é observar se vale a pena sair para buscar combustível, se o aviso ajuda a decidir quando voltar e se a derrota é compreensível e evitável. Ajuste o ciclo e a oferta de combustível antes de ampliar conteúdo. O MVP usa modelos estáticos simples, cenário curto e chegada funcional. Combate, NPCs hostis, fome, sede, crafting, inventário complexo, persistência, matchmaking, geração infinita, monetização e final cinematográfico ficam fora deste escopo.
