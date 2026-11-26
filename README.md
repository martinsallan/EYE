# THE EYE

Protótipo de sobrevivência em Roblox e Luau. O projeto usa o place **EYE** que já existe no Roblox Studio, identificado no MCP pelo `PlaceId` `76527856800261`.

A prioridade é concluir a experiência da oficina ao viaduto. O M5.1 começa medindo o capítulo atual com os controles normais e usa uma parada do povoado para validar direção, modelos e áudio antes de aplicar o acabamento ao percurso inteiro. As novas regiões vêm depois dos critérios de conclusão do primeiro capítulo. [Roadmap](docs/ROADMAP.md#m51--acabamento-do-primeiro-capítulo)

## Preparar a máquina

Na raiz do repositório, use Git e Rokit. `rokit.toml` fixa o Rojo na versão 7.6.1, a mesma do plugin instalada neste Studio. Instale a ferramenta com `rokit install` se ainda precisar obtê-la. Quando o Studio ainda não tiver o plugin, rode `rojo plugin install` e reabra o Studio.

```powershell
git --version
rokit --version
rojo --version
New-Item -ItemType Directory -Path build -Force | Out-Null
rojo build --output build/EYE-code.rbxlx
```

## Editar e testar

1. Abra o EYE no Studio e confirme o `PlaceId` via MCP. Use o ID para identificar o place se o nome exibido pelo MCP diferir do título da janela.
2. No terminal, a partir da raiz do projeto, execute `rojo serve default.project.json --address 127.0.0.1 --port 34872`. Se a sandbox impedir o Studio de alcançar o servidor, execute o mesmo comando em um terminal do Windows fora dela. Use uma instância do servidor por porta.
3. No plugin Rojo, conecte a `localhost:34872`. Confira se o projeto é `EYE` e revise a prévia antes de aceitar. A configuração autoriza esse `PlaceId` e cópias locais com `PlaceId` zero.
4. Edite Luau em `src/` e mantenha cenário e iluminação nas áreas do Studio descritas na [arquitetura](docs/ARCHITECTURE.md). Confira a árvore via MCP e faça o playtest. Quando houver lógica compartilhada, teste com **Servidor e clientes** e dois clientes no Studio.
5. Encerre o playtest e revise o console, `git status --short` e `git diff`. Registre decisões relevantes e a próxima entrega no [roadmap](docs/ROADMAP.md).

## Reproduzir o teste de transporte

O primeiro capítulo é a cena padrão. Use a pista técnica para isolar mudanças de transporte e repita os testes nas curvas e subidas do capítulo. Para selecionar a pista durante um playtest, defina o atributo booleano `UseTransportTest` como `true` no Workspace antes de iniciar. Remova o atributo ou defina-o como `false` para voltar ao capítulo.

No EYE, procure `Workspace.TheEyeTransportTest` antes de montar a cena. Se o modelo estiver ausente, crie-o no Studio com um `Model` chamado `Vehicle` e um `Folder` chamado `Route`. Use as dimensões e posições abaixo sobre a Baseplate inicial, em studs.

| Instância | Tipo | Tamanho (X, Y, Z) | Posição (X, Y, Z) | Cor RGB |
| --- | --- | --- | --- | --- |
| `Vehicle.Chassis` | Part | (7, 1, 8) | (0, 1, -15) | (48, 56, 64) |
| `Vehicle.DriverSeat` | Seat | (2, 0.65, 2) | (-1.65, 1.825, -15) | (255, 176, 56) |
| `Vehicle.PassengerSeat` | Seat | (2, 0.65, 2) | (1.65, 1.825, -15) | (82, 172, 235) |
| `Route.Lane` | Part | (10, 0.04, 126) | (0, 0.03, -75) | (78, 84, 90) |
| `Route.Start` | Part | (10, 0.08, 0.8) | (0, 0.06, -15) | (82, 172, 235) |
| `Route.Finish` | Part | (10, 0.08, 0.8) | (0, 0.06, -135) | (255, 176, 56) |

- Mantenha a rotação padrão das peças. Defina `Vehicle.PrimaryPart` como `Chassis` e ancore o chassi e as três peças da rota. Desative `CanCollide`, `CanTouch` e `CanQuery` nas peças da rota.
- Nos assentos, mantenha `Anchored` desativado. Adicione um `WeldConstraint` a cada assento com `Part0` no chassi e `Part1` no respectivo assento.
- Sincronize pelo Rojo e inicie o teste. Se a porta 34872 estiver ocupada, use outra porta livre no comando e no plugin. Este ensaio usou 34873.
- Aproxime-se do assento amarelo ou azul pelo lado correspondente e pressione **E** no prompt. No assento amarelo, pressione **F** para avançar, parar e retomar. Pressione **Espaço** para desembarcar. Para repetir desde o início, reinicie o playtest.
- Use **Servidor e clientes** com dois clientes para repetir a sequência com ambos os assentos ocupados. Compare o pivô e o atributo `Motion` do veículo nas três janelas e confira o `SeatWeld` de cada assento durante o movimento.

## Backup e restauração

O M4 registra a autoria da cena no Git em [BuildChapter01.luau](src/studio/BuildChapter01.luau), fora das pastas sincronizadas pelo Rojo. Para reconstruí-la, confirme o EYE pelo MCP e execute o arquivo no modo Edit do Studio com `TheEyeTransportTest` presente. O roteiro clona o veículo da pista técnica e cria `TheEyeChapter01` uma vez.

Capture uma cópia `.rbxl` em `assets/places/` sempre que uma mudança relevante depender de cenário, terreno, iluminação ou outros dados do Studio. Para o place na Roblox, use **Arquivo → Baixar uma cópia**. Para uma sessão local, use o comando de salvar em arquivo. Referencie o nome da cópia e o commit de código correspondente ao registrar o marco. Exporte separadamente modelos próprios reutilizáveis em `.rbxm` ou `.rbxmx` sob `assets/` e preserve seus arquivos-fonte de modelagem. Ao incorporar um asset externo, registre ID, origem, versão ou data, licença e dependências junto ao asset. Guarde uma cópia recuperável da geometria quando ela estiver disponível.

Para restaurar, abra uma cópia do `.rbxl` pelo Studio e valide o cenário antes de iniciar o Rojo na revisão correspondente. Conecte a cópia local, revise a prévia e confirme a presença das três pastas de código e do cenário. Faça um playtest nessa cópia. O build em `build/EYE-code.rbxlx` contém apenas a árvore declarada pelo Rojo. Para recompor o place inteiro, use o snapshot ou uma versão do EYE no Studio com o código do Git.

## Validação inicial

Em 26/11/2026, Git 2.49.0, Rokit 1.2.0 e Rojo 7.6.1 responderam no terminal. O build gerou as três pastas mapeadas. Um módulo Luau temporário foi criado e editado localmente durante o sync. O MCP observou o novo texto em modo Edit e confirmou que o servidor e um cliente executaram a versão atualizada em Play. Após a remoção dos arquivos, as três pastas ficaram vazias. Baseplate, spawn, terreno, iluminação e `StarterCharacterScripts` continuaram presentes. O console registrou antes e durante o ensaio um aviso de tipo incompatível para `rbxassetid://203785492`, sem impedir o teste.

O [roadmap](docs/ROADMAP.md) registra a validação do transporte em M1, incluindo o teste com dois clientes.

[Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp) · [Instalação do Rojo](https://rojo.space/docs/v7/getting-started/installation/) · [Formato do projeto](https://rojo.space/docs/v7/project-format/)
