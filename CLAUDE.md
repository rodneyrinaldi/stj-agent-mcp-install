# CLAUDE.md

Repositório **público** que só distribui, pelo GitHub Releases, o instalador do
stj-mcp. O projeto de origem é **privado**.

- Nunca traga para cá código, scripts, documentação interna, dados ou detalhes
  de funcionamento do projeto de origem. Isso inclui commits, issues, notas de
  versão e mensagens de commit. Falha achada no produto não se descreve aqui.
- Binário nunca entra no git: vai como arquivo da versão no Releases.
- Não contorne os hooks (`--no-verify`). Arquivo novo legítimo entra em
  `$permitidos`, em `scripts/verificar.ps1`.
- Siga `PUBLICAR.md`. Publicar uma versão é irreversível: só com pedido
  explícito do titular para aquela versão.
- Versão publicada não é alterada nem substituída; corrija com número novo.
- Texto para o usuário em português simples; arquivos em UTF-8 sem BOM.
