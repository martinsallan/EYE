# THE EYE

- Consulte o histórico das entregas no [roadmap](docs/ROADMAP.md), as regras no [design](docs/GAME_DESIGN.md) e a divisão entre Studio e Rojo na [arquitetura](docs/ARCHITECTURE.md).
- Antes de criar, modificar ou revisar estruturas, rotas ou qualquer elemento visual, use a skill local [the-eye-art-direction](.agents/skills/the-eye-art-direction/SKILL.md) e consulte [Ferrugem e Eclipse](docs/ART_DIRECTION.md). Abra a prancha pertinente. A regra inclui Studio, modelagem externa, animações, efeitos, interface e código com impacto visual. Se a skill não aparecer no catálogo, leia o arquivo diretamente. A HUD atual é provisória e a prancha de interface orienta apenas a aparência.
- Implemente uma entrega jogável por vez. Defina o comportamento esperado e como observá-lo no Studio. Reaproveite os sistemas existentes e introduza abstrações conforme o código precisar delas.
- Edite o Luau em `src/`. Use Studio e MCP para cena, inspeção e testes. Confirme o place pela sessão MCP antes de sincronizar ou alterar a cena.
- M4 e M5 estão encerrados. No **M5.1 · Acabamento do primeiro capítulo**, produza e integre cenário, modelos 3D, animações, efeitos, áudio, interface e mecânicas da oficina ao viaduto. Use essa produção como referência antes de iniciar o M6.
- Durante o M5.1, confira o build e a integração técnica no Studio. Registre no roadmap as entregas concluídas, seus resultados e limitações. O usuário fará o playtest do capítulo completo e o retorno dele orientará o balanceamento posterior.
- Preserve alterações do usuário, confira `git status` e o diff e sempre faça um commit local ao concluir uma entrega com mudanças no projeto. Publicação, uploads, remotos e operações destrutivas exigem autorização explícita.
