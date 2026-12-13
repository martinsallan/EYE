# THE EYE

Aventura de sobrevivência solo e cooperativa em Roblox e Luau. O M5.1 cobre o acabamento do primeiro capítulo, da oficina ao viaduto. O place aparece como **OLHO** ou **EYE**. Confirme pelo ID `76527856800261`.

[Design](docs/GAME_DESIGN.md) · [Direção de arte](docs/ART_DIRECTION.md) · [Arquitetura](docs/ARCHITECTURE.md) · [Roadmap](docs/ROADMAP.md) · [Histórico do Studio](docs/STUDIO_HISTORY.md)

## Estado do projeto

O [remaster do primeiro capítulo](docs/REMASTER.md) foi concluído. As cinco entregas estão integradas. O [roteiro de playtest](docs/REMASTER_5.md#roteiro-de-playtest) está disponível para o usuário.

## Fluxo de desenvolvimento

1. Confira o Git e as decisões recentes. Escolha uma entrega jogável e defina como observá-la.
2. Para mudanças estruturais ou visuais, siga a [skill local](.agents/skills/the-eye-art-direction/SKILL.md) conforme [AGENTS.md](AGENTS.md). Use a prancha adequada e compare com o que já existe no capítulo.
3. Edite Luau em `src/`. O Rojo sincroniza apenas `client`, `server` e `shared`. Os roteiros de autoria em `src/studio/` são manuais. Preserve as fontes e exportações externas em `assets/`. Confirme o place pelo MCP antes de sincronizar ou alterar a cena.
4. Siga a [validação econômica](AGENTS.md#validação-econômica). Revise a mudança uma vez ao final. O usuário faz a avaliação visual e de jogabilidade. Registre entregas e limitações no roadmap e guarde uma cópia quando mudar a cena.
5. Revise o diff, separe alterações preexistentes e faça commit local. Publicação, uploads, remotos e ações destrutivas dependem de autorização explícita. O usuário fará o playtest completo antes do balanceamento e da passagem ao M6.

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

Use este procedimento quando precisar sincronizar o código, trabalhar na cena ou testar no Studio. Para edições locais, siga o [fluxo de desenvolvimento](#fluxo-de-desenvolvimento).

1. Abra o EYE no Studio e confirme o `PlaceId` via MCP. Use o ID para identificar o place se o nome exibido pelo MCP diferir do título da janela.
2. No terminal, a partir da raiz do projeto, execute `rojo serve default.project.json --address 127.0.0.1 --port 34872`. Se a sandbox impedir o Studio de alcançar o servidor, execute o mesmo comando em um terminal do Windows fora dela. Use uma instância do servidor por porta.
3. No plugin Rojo, conecte a `localhost:34872`. Confira se o projeto é `EYE` e revise a prévia antes de aceitar. A configuração autoriza esse `PlaceId` e cópias locais com `PlaceId` zero.
4. Edite Luau em `src/` e mantenha cenário e iluminação nas áreas do Studio descritas na [arquitetura](docs/ARCHITECTURE.md).
5. Se precisar diagnosticar um problema, confira apenas o comportamento e as mensagens do console relacionados a ele.

No capítulo, embarque no assento do piloto com **E** e dirija com **WASD** ou as setas. Solte o acelerador para frear, use **S** para dar ré e **Espaço** para desembarcar. O direcional do controle e os botões na tela também aceitam comandos de direção. Para abastecer, leve o galão até a tampa dourada na traseira.

## Backup e restauração

A [cópia da entrega 3](assets/places/eye-m5.1-remaster-3.rbxl) inclui a estrada, o povoado e o viaduto com o código do commit que adicionou o arquivo. Para recuperar o remaster completo, abra uma cópia e sincronize o Rojo desta revisão. Veículo e apresentação são montados em execução. [Ensaio até a vitória](docs/REMASTER_3.md) e [biblioteca](assets/CATALOG.md). A montagem já está integrada.

A [cópia da entrega 2](assets/places/eye-m5.1-remaster-2.rbxl) contém a oficina, a cidade inicial e o código do commit que adicionou o arquivo. A [comparação no Studio](docs/REMASTER_2.md) mostra a introdução e o percurso. O [modelo da cidade](assets/city/cidade-inicial.rbxm) já está integrado.

Abra uma cópia de [eye-m5.1-remaster-1.rbxl](assets/places/eye-m5.1-remaster-1.rbxl) para recuperar a cena da entrega 1, com a oficina, a avenida, a luz autoral e o código do mesmo commit que adicionou o arquivo. Confira o [catálogo](assets/CATALOG.md) e as [capturas de referência](docs/REMASTER_1.md). O modelo já está instalado. Não repita a montagem nessa cópia.

A [cópia da estrada](assets/places/eye-m5.1-estrada.rbxl) preserva o cenário anterior ao remaster com o código de `ed06b7e`. Sincronize o código para obter a velocidade de `e946184`. A [primeira oficina](assets/places/eye-m5.1-oficina.rbxl) antecede a retificação. A [pista técnica](docs/STUDIO_HISTORY.md#reproduzir-o-teste-de-transporte) e os roteiros antigos ficam documentados para reprodução histórica.

Capture uma cópia `.rbxl` em `assets/places/` sempre que uma mudança relevante depender de cenário, terreno, iluminação ou outros dados do Studio. Para o place na Roblox, use **Arquivo → Baixar uma cópia**. Para uma sessão local, use o comando de salvar em arquivo. Referencie o nome da cópia e o commit de código correspondente ao registrar o marco. Exporte separadamente modelos próprios reutilizáveis em `.rbxm` ou `.rbxmx` sob `assets/` e preserve seus arquivos-fonte de modelagem. Ao incorporar um asset externo, registre ID, origem, versão ou data, licença e dependências junto ao asset. Guarde uma cópia recuperável da geometria quando ela estiver disponível.

Para restaurar, abra uma cópia do `.rbxl` pelo Studio e valide o cenário antes de iniciar o Rojo na revisão correspondente. Conecte a cópia local, revise a prévia e confirme a presença das três pastas de código e do cenário. Faça um playtest nessa cópia. O build em `build/EYE-code.rbxlx` contém apenas a árvore declarada pelo Rojo. Para recompor o place inteiro, use o snapshot ou uma versão do EYE no Studio com o código do Git.

[Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp) · [Instalação do Rojo](https://rojo.space/docs/v7/getting-started/installation/) · [Formato do projeto](https://rojo.space/docs/v7/project-format/)
