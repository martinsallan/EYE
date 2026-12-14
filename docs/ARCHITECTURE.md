# Arquitetura e Studio

[Início](../README.md) · [Sincronização](#sincronização) · [Backup e restauração](#backup-e-restauração) · [Sistemas](#mapa-dos-sistemas) · [Cena](#contratos-da-cena)

O projeto usa o place **EYE / OLHO** de ID `76527856800261`. A cena persistente fica no Studio. A [configuração do Rojo](../default.project.json) define três pastas de código e preserva as demais instâncias dos serviços pais.

| Fonte | Destino | Responsabilidade |
| --- | --- | --- |
| [`src/shared`](../src/shared/) | `ReplicatedStorage.TheEyeShared` | Configuração e módulos acessíveis ao cliente. |
| [`src/server`](../src/server/) | `ServerScriptService.TheEyeServer` | Regras e estado da partida. |
| [`src/client`](../src/client/) | `StarterPlayer.StarterPlayerScripts.TheEyeClient` | Controles, câmera, interface, som e apresentação. |
| [`src/studio`](../src/studio/) | Execução manual no modo Edit | Autoria e montagem da cena. Os scripts podem substituir estruturas existentes. |

O EYE usa **Somente R6** nas configurações de avatar da experiência. O Studio confirmou `Humanoid.RigType` como `R6` no nascimento do personagem. Para reproduzir a configuração em outra experiência, use **Arquivo → Configurações de avatar → ⋯ → Somente R6**.

## Sincronização

Para editar Luau localmente, trabalhe em `src/`. Use estes passos quando precisar aplicar o código à cena.

1. Na raiz, use Git e Rokit. O [rokit.toml](../rokit.toml) fixa o Rojo em 7.6.1. Se precisar instalar, use `rokit install` e `rojo plugin install`. Reabra o Studio após instalar o plugin.
2. Abra o EYE ou uma cópia de trabalho. Confirme o place pelo MCP antes de sincronizar ou editar a cena. A configuração também aceita o ID zero para cópias locais. Nesse caso, confira o arquivo aberto.
3. Execute `rojo serve default.project.json --address 127.0.0.1 --port 34872`. Use um servidor por porta. Se o Studio não alcançar o servidor da sandbox, use um terminal local do Windows.
4. No plugin Rojo, conecte a `localhost:34872`, confira o projeto EYE e revise a prévia. O Rojo gerencia todos os filhos das três pastas mapeadas. Preserve qualquer edição local antes de aceitar.

### Conferência obrigatória após cada implementação

1. Depois da última alteração, confirme pelo MCP o place e o modo **Edit**. Uma sessão de Play já iniciada pode conter cópias antigas. Não encerre uma partida do usuário sem autorização.
2. Use o mapeamento de [default.project.json](../default.project.json) para localizar cada script criado ou alterado. Releia pelo MCP o código completo no Studio e compare com o arquivo local final, normalizando as quebras de linha. Se houver edições abertas no editor, confira também esse conteúdo. Para remoções e renomeações, confirme a ausência do caminho antigo e confira o novo quando aplicável.
3. Para mudanças na cena, confira as instâncias e propriedades afetadas. Os roteiros de `src/studio/` são manuais. Verifique o resultado esperado na cena sem reexecutar automaticamente um roteiro de montagem.
4. Se houver diferença, verifique a raiz do projeto, o servidor Rojo e a conexão do plugin. Preserve edições exclusivas do Studio, sincronize os itens afetados e repita a leitura. Se o Rojo estiver indisponível, aplique pelo MCP apenas as alterações autorizadas e confira novamente. Se a conferência continuar bloqueada, informe o motivo e quais itens faltam verificar, conforme o [AGENTS.md](../AGENTS.md).

Para uma checagem de empacotamento, crie a pasta `build/` se necessário e rode `rojo build --output build/EYE-code.rbxlx`. Esse arquivo contém só a árvore do Rojo.

## Backup e restauração

**Cena de referência** · [Capítulo 1 completo](../assets/places/capitulo-01.rbxl) · código incorporado de `ec3a6f8`.

1. Abra uma **cópia** do RBXL. Ela já inclui oficina, cidade, estrada, povoado, viaduto, terreno e iluminação. Evite repetir as montagens de `src/studio/` ou sobrepor os modelos do catálogo.
2. Siga a [sincronização](#sincronização) com o código da revisão desejada. Para obter o jogo atual, use o código atual do Git. O acabamento do veículo, os efeitos, a interface e o áudio são montados em execução.
3. Ao recuperar uma cena, confira a presença de `Workspace.TheEyeChapter01`, do terreno e das três pastas de código. Uma versão salva do EYE no Studio também serve como base se contiver as montagens.

Antes de mudar dados exclusivos do Studio, garanta uma cópia recuperável. Depois de uma mudança relevante, salve a nova cena em `assets/places/` e atualize o link e a revisão do código acima. Para o place remoto, use **Arquivo → Baixar uma cópia**. Em uma sessão local, salve em arquivo. Preserve as fontes e exporte modelos reutilizáveis separadamente. Registre as dependências no [catálogo](../assets/CATALOG.md).

## Mapa dos sistemas

| Assunto | Onde começar | Regra a preservar |
| --- | --- | --- |
| Partida | [Transport](../src/server/Transport.server.luau) e [CycleConfig](../src/shared/CycleConfig.luau) | O servidor coordena ciclo, combustível, coleta, melhoria, petrificação, resultado e reinício. Valida estado, proximidade e frequência. Cada coleta tem efeito uma única vez. |
| Direção | [ChapterDrive](../src/client/ChapterDrive.client.luau) e [FreeDrive](../src/server/FreeDrive.luau) | O cliente envia comandos. O servidor valida o piloto, controla aceleração, frenagem e ré, ajusta o chassi com quatro sondas e cobra pela distância real. |
| Veículo e recursos | [ChapterIdentity](../src/server/ChapterIdentity.luau), [RouteProps](../src/server/RouteProps.luau) e [VehicleEffects](../src/client/VehicleEffects.luau) | Separe a malha visual dos assentos, colisões, volumes e pontos de interação. |
| Abertura e leitura | [CityOpening](../src/client/CityOpening.luau) e [CityRecords](../src/client/CityRecords.client.luau) | Preserve o trajeto da câmera, a visão do Olho e os recados do bairro. |
| Alertas e interface | [CycleHud](../src/client/CycleHud.client.luau), [Instruments](../src/client/Instruments.luau) e [RoadAudio](../src/client/RoadAudio.luau) | Use o estado replicado, emita um sinal por evento e limpe sons e efeitos no reinício. |
| Proteção e pedra | [ChapterSignals](../src/client/ChapterSignals.luau) e [Petrification](../src/client/Petrification.client.luau) | A apresentação acompanha os limites e valores calculados pelo servidor. |
| Olho | [ColossalEye](../src/client/ColossalEye.luau) e [SkyEyeModel](../src/client/SkyEyeModel.luau) | A direção aponta para além do viaduto. `EyeState` e `PhaseEnd` sincronizam pálpebras, olhar e pupila. O cliente compõe a fenda, o branco, a tempestade e os veios nos módulos `SkyEye*`. |

## Contratos da cena

Em `Workspace.TheEyeChapter01`, preserve as seguintes referências.

- **Início e chegada** — `WorkshopSpawn` marca o nascimento. `Route.Waypoints` define o traçado. Entrar de carro em `Route.Arrival` na altura do posto conclui o capítulo. O atributo `Label` completa a mensagem.
- **Recursos** — `Route.Resources` contém `GeneratorUpgrade`, `PartialShelterVolume` e `Fuel`. Os galões têm `FuelAmount` e `Label`. Posição e tamanho do volume determinam o abrigo parcial. O reinício restaura recursos, reserva e interações.
- **Veículo** — mantenha o pivô do chassi, os dois assentos e os eixos das rodas. `Vehicle.Bodywork` contém a carroceria. O servidor usa `FuelFiller`, alinhado à tampa dourada, para o prompt e a validação de distância.
- **Iluminação** — o atributo `Lighting.ChapterDuskAuthored` preserva a luz autoral durante a partida.

### Pista técnica opcional

Para isolar o transporte com `Workspace.TheEyeTransportTest` presente, defina o atributo booleano `Workspace.UseTransportTest` como verdadeiro antes de iniciar. Use **E** para embarcar, **F** para alternar movimento e parada e **Espaço** para sair. Remova o atributo ou defina-o como falso para voltar ao capítulo. A pista usa os valores `Reference` de `CycleConfig`. O capítulo usa `Chapter`.
