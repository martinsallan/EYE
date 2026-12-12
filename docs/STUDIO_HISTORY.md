# Studio · ensaios e autoria histórica

## Reproduzir o teste de transporte

O primeiro capítulo é a cena padrão. A pista técnica permite isolar o transporte em um ensaio específico. Para selecioná-la, defina o atributo booleano `UseTransportTest` como `true` no Workspace antes de iniciar. Remova o atributo ou defina-o como `false` para voltar ao capítulo.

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

## Autoria histórica da cena

Estes procedimentos documentam versões anteriores. Use a [restauração atual](../README.md#backup-e-restauração) para trabalhar no capítulo. Confira as pré-condições de cada roteiro de autoria. Reexecutar etapas na cena pronta pode substituir trabalho existente. Importações com upload e operações destrutivas exigem autorização explícita.

O M4 registra a autoria da cena no Git em [BuildChapter01.luau](../src/studio/BuildChapter01.luau), fora das pastas sincronizadas pelo Rojo. Para reconstruí-la, confirme o EYE pelo MCP e execute o arquivo no modo Edit do Studio com `TheEyeTransportTest` presente. O roteiro clona o veículo da pista técnica e cria `TheEyeChapter01` uma vez.

Para montar a carroceria do M5.1 no EYE, importe [eye-salvage-car.glb](../assets/vehicles/eye-salvage-car.glb) como um modelo em escala Stud, com o pivô na origem da cena. Execute [MountChapterVehicle.luau](../src/studio/MountChapterVehicle.luau) em Edit após confirmar o place via MCP. O modelo montado fica em `TheEyeChapter01.Vehicle.Bodywork`.

Para ver o Olho no céu do capítulo, aplique o código do Rojo e inicie Play. A câmera da introdução revela a fenda depois do beiral. Dirija para iniciar o ciclo e procure uma vista livre na direção da estrada. Após 60 s, o despertar dura 16 s, com a pupila dilatada e o olhar agitado. Ao abrir por completo, o olhar se fixa no centro e a pupila contrai. Os veios ondulam com as pálpebras, e novos ramos crescem no começo da abertura final. [ColossalEye.luau](../src/client/ColossalEye.luau) coordena a animação, [SkyEyeModel.luau](../src/client/SkyEyeModel.luau) monta o olho e [SkyEyeVeins.luau](../src/client/SkyEyeVeins.luau) anima os veios da tempestade. O [GLB editável](../assets/eye/colossal-eye.glb) preserva a versão 3D anterior.

Para montar a saída da cidade, confirme o EYE pelo MCP e execute [BuildCityOpening.luau](../src/studio/BuildCityOpening.luau) em Edit com o capítulo já montado. O roteiro posiciona o bairro em `TheEyeChapter01.Workshop.CityOpening`, move o `WorkshopSpawn` para dentro da casa e alinha a câmera da janela ao Olho. Ao substituir o quarteirão original, guarda a versão anterior em `ServerStorage.CityOpening_Previous`. Depois de aplicar o código do Rojo, use Play para ver a abertura no primeiro nascimento da sessão.

Com o bairro montado, execute [BuildCityInteriors.luau](../src/studio/BuildCityInteriors.luau) em Edit para instalar a praça, os interiores e os recados dos moradores. As peças substituídas ficam em `ServerStorage.CityOpening_BeforeInteriors`. Encontre um recado em Play e use o prompt **Ler** para abrir seu texto.

Execute [OrganizeCityAssets.luau](../src/studio/OrganizeCityAssets.luau) em Edit depois dos interiores para agrupar as peças em modelos. As luminárias individuais ficam em `CityOpening.Ruas e calçadas.Luminárias`. Para reposicionar um objeto composto, selecione o modelo correspondente no Explorer.

Execute [FixCitySurfaceOverlaps.luau](../src/studio/FixCitySurfaceOverlaps.luau) em Edit para acertar as junções das peças do bairro e as emendas da pista na saída. Depois execute [ScaleOpeningCity.luau](../src/studio/ScaleOpeningCity.luau) para aplicar a escala de 130%, alargar a avenida e alinhar o spawn e a câmera à casa ampliada.

Execute [BuildChapterTerrain.luau](../src/studio/BuildChapterTerrain.luau) em Edit para gerar os morros atrás da cidade, o vale e os cortes de rocha até o viaduto. O roteiro preenche o Terrain em blocos e protege a vista pela janela e as áreas de parada. A paisagem provisória fica em `ServerStorage.Chapter01_LegacyLandscape`. A cidade e as encostas próximas usam terra seca, arenito e rocha, com árvores sem folhas.

Depois do terreno, execute [BuildChapterAtmosphere.luau](../src/studio/BuildChapterAtmosphere.luau) em Edit para aplicar a luz de entardecer e a bruma do capítulo. As luzes de serviço ficam em `TheEyeChapter01.Landscape.Atmosfera do capítulo`, junto aos valores anteriores da iluminação. Em cenas antigas, o roteiro move as zonas de vento para `ServerStorage.Chapter01_LegacyWindZones`.

Execute [FinishOpeningWorkshop.luau](../src/studio/FinishOpeningWorkshop.luau) em Edit após a atmosfera para instalar a fachada, os equipamentos e a iluminação da oficina. O roteiro acende os postes existentes da avenida e da rua transversal e monta os balizadores da sinalização da cidade.

Para reproduzir a amostra de acabamento do terreno, execute [DressOpeningTerrain.luau](../src/studio/DressOpeningTerrain.luau) em Edit sobre o terreno pronto do EYE. Os afloramentos, o cascalho e as muretas ficam em `TheEyeChapter01.Landscape.Afloramentos da cidade`. As três áreas de comparação são o fundo da oficina, a borda da praça e a saída da avenida.

A última migração, [StraightenChapterRoad](../src/studio/StraightenChapterRoad.luau), depende do terreno pronto e da rota antiga com subida. A cópia da estrada já contém a migração. [BuildColossalEye](../src/studio/BuildColossalEye.luau) corresponde à autoria anterior do Olho. A versão atual é montada pelo cliente.

## Validação inicial

Em 26/11/2026, Git 2.49.0, Rokit 1.2.0 e Rojo 7.6.1 responderam no terminal. O build gerou as três pastas mapeadas. Um módulo Luau temporário foi criado e editado localmente durante o sync. O MCP observou o novo texto em modo Edit e confirmou que o servidor e um cliente executaram a versão atualizada em Play. Após a remoção dos arquivos, as três pastas ficaram vazias. Baseplate, spawn, terreno, iluminação e `StarterCharacterScripts` continuaram presentes. O console registrou antes e durante o ensaio um aviso de tipo incompatível para `rbxassetid://203785492`, sem impedir o teste.

O [roadmap](ROADMAP.md) registra a validação do transporte em M1, incluindo o teste com dois clientes.
