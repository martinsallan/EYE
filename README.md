# THE EYE

Protótipo de sobrevivência em Roblox e Luau. O projeto usa o place **EYE** que já existe no Roblox Studio, identificado no MCP pelo `PlaceId` `76527856800261`.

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

## Backup e restauração

Capture uma cópia `.rbxl` em `assets/places/` sempre que uma mudança relevante depender de cenário, terreno, iluminação ou outros dados do Studio. Para o place na Roblox, use **Arquivo → Baixar uma cópia**. Para uma sessão local, use o comando de salvar em arquivo. Referencie o nome da cópia e o commit de código correspondente ao registrar o marco. Exporte separadamente modelos próprios reutilizáveis em `.rbxm` ou `.rbxmx` sob `assets/` e preserve seus arquivos-fonte de modelagem. Ao incorporar um asset externo, registre ID, origem, versão ou data, licença e dependências junto ao asset. Guarde uma cópia recuperável da geometria quando ela estiver disponível.

Para restaurar, abra uma cópia do `.rbxl` pelo Studio e valide o cenário antes de iniciar o Rojo na revisão correspondente. Conecte a cópia local, revise a prévia e confirme a presença das três pastas de código e do cenário. Faça um playtest nessa cópia. O build em `build/EYE-code.rbxlx` contém apenas a árvore declarada pelo Rojo. Para recompor o place inteiro, use o snapshot ou uma versão do EYE no Studio com o código do Git.

## Validação inicial

Em 26/11/2026, Git 2.49.0, Rokit 1.2.0 e Rojo 7.6.1 responderam no terminal. O build gerou as três pastas mapeadas. Um módulo Luau temporário foi criado e editado localmente durante o sync. O MCP observou o novo texto em modo Edit e confirmou que o servidor e um cliente executaram a versão atualizada em Play. Após a remoção dos arquivos, as três pastas ficaram vazias. Baseplate, spawn, terreno, iluminação e `StarterCharacterScripts` continuaram presentes. O console registrou antes e durante o ensaio um aviso de tipo incompatível para `rbxassetid://203785492`, sem impedir o teste.

O teste de dois clientes entra com o veículo em M1. O EYE está no cenário inicial do Studio, então o snapshot local foi adiado. Capture e teste a restauração da primeira cópia quando houver conteúdo autoral de cena.

[Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp) · [Instalação do Rojo](https://rojo.space/docs/v7/getting-started/installation/) · [Formato do projeto](https://rojo.space/docs/v7/project-format/)
