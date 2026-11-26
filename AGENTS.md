# THE EYE

- Use [o roadmap](docs/ROADMAP.md) para escolher a próxima entrega, [o design](docs/GAME_DESIGN.md) para conferir as regras e [a arquitetura](docs/ARCHITECTURE.md) para conferir a divisão entre Studio e Rojo.
- Implemente uma entrega jogável por vez. Defina o comportamento esperado e como observá-lo no Studio. Reaproveite os sistemas existentes e introduza abstrações conforme o código precisar delas.
- Edite o Luau em `src/`. Use Studio e MCP para cena, inspeção e testes. Confirme o place pela sessão MCP antes de sincronizar ou alterar a cena.
- Teste o comportamento no Studio. Quando houver estado compartilhado ou transporte de jogadores, valide também com servidor e dois clientes. Registre o resultado observado, limitações e próximo passo no roadmap.
- O M4 está encerrado com o ensaio solo já registrado. Os testes adicionais do M4 foram dispensados e a próxima entrega é o M5.
- Preserve alterações do usuário e confira `git status` e o diff. Registre mudanças validadas em commits locais quando o ambiente permitir. Publicação, uploads, remotos e operações destrutivas exigem autorização explícita.
