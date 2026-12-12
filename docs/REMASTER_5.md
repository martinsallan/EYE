# Remaster 5 · Instrumentos e som da viagem

12/12/2026 · OLHO 76527856800261 · [Biblioteca](../assets/CATALOG.md)

## O que mudou

A comparação usa as capturas anteriores e a disposição definida no código. A validação em jogo ficou com o usuário.

| Antes | Nesta revisão |
| --- | --- |
| [Direção](art/remaster-4/direcao.jpg) com painel de 344 × 184 e prévia à esquerda | No desktop, relógio de 222 × 58 no alto, carro de 202 × 94 na base esquerda e estado pessoal de 186 × 72 à direita. O objetivo ocupa a base central. A prévia exclusiva do Studio fica no alto à direita. |
| [Recado da oficina](art/remaster-1/leitura.jpg) sobre a HUD | Cartão central com área de leitura rolável. O objetivo e as ações se recolhem. Uma mudança de fase fecha a leitura. |
| [Aviso](art/remaster-4/aviso.jpg) e [falha](art/remaster-4/falha.jpg) em linhas de texto | Contagem segmentada até o próximo evento, aviso de reserva curta e autonomia em segundos. A pedra do carro e a proteção de quem joga ficam em instrumentos separados. |
| [Chegada](art/remaster-3/vitoria.jpg) dentro do painel | Placa central para o desfecho do grupo, indicação do motivo, sinal ascendente ou descendente e reinício pela rodada atual. |

Em telas compactas ou com entrada por toque os instrumentos sobem para liberar a direção. Em paisagem baixa a segunda linha do objetivo dá lugar à instrução principal, salvo durante o transporte do galão. A localização dos avisos de viagem segue o Z das âncoras replicado pelo servidor. É uma indicação de trecho, inclusive em ré. O prompt de coleta continua dependendo do recurso disponível.

## Integração e recuperação

O MCP mostrou em Edit a Oficina e avenida, o Bairro dos Ipês e a Estrada do viaduto, com ChapterDuskAuthored ativo e relógio 17,81. As âncoras de saída, armazém, Casa Seca e corte guardam respectivamente 58, 67, 28 e 36 unidades. O build Rojo gerou `build/EYE-remaster-5.rbxlx` com o código. As três pastas no Studio continham 26 scripts e módulos, com os tamanhos das fontes alteradas correspondentes aos arquivos locais.

Para recuperar, abra uma cópia do [place 3](../assets/places/eye-m5.1-remaster-3.rbxl) e sincronize as três pastas desta revisão pelo [Rojo](../README.md#editar-e-testar). A cena já contém as montagens. O veículo da entrega 4 e a apresentação da entrega 5 são criados em execução.

Sem Play, testes automatizados, reabertura da cópia, novas capturas, avaliação auditiva ou medição de desempenho nesta entrega, a pedido do usuário. As [vistas e medições iniciais](REMASTER_1.md) continuam sendo a referência para comparação a 1625 × 764 e FOV 70°. O enquadramento parcial da íris na chegada e a grama na Casa Seca registrados na [entrega 3](REMASTER_3.md) permanecem. Cenário, Olho, economia e condução preservados.

## Roteiro de playtest

1. Veja ou pule a abertura. Leia um recado, atravesse a praça e embarque na oficina. Observe quando os instrumentos do carro aparecem.
2. Siga pela avenida. Pare na saída, colete o galão e abasteça na tampa traseira. Ouça se o aviso se destaca da rodagem. Deixe o ciclo avançar naturalmente.
3. No povoado, compare a soleira do abrigo, a rua e o campo ativo. Instale a bobina e acompanhe a autonomia. Visite o armazém e a Casa Seca.
4. Passe pelo último galão e chegue de carro ao posto do viaduto. Reinicie. Em outra viagem, esgote o tanque e observe a derrota e o reinício.
5. Em dupla, compare fase e tanque comuns com a exposição individual e a ação de quem leva o galão. Em tela pequena, observe a leitura dos recados, a visão da pista e o espaço para dirigir.
