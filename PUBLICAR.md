# Publicar uma versão

Para quem mantém este repositório. **Tudo aqui é público**, inclusive o histórico.

## Preparar o clone (uma vez)

```powershell
git config core.hooksPath .githooks
```

Requer PowerShell 7 e [GitHub CLI](https://cli.github.com) autenticado. Sem esse
comando, os hooks não rodam e só o GitHub Actions confere, depois do envio.

## Antes de publicar

- [ ] O instalador foi gerado de um commit já enviado ao projeto de origem.
- [ ] O que vai **dentro** do instalador foi revisado: qualquer pessoa pode
      extraí-lo. Sem segredos, documentação interna ou dados restritos.
- [ ] Instalação, atualização e desinstalação testadas em um Windows limpo.
- [ ] Notas escritas em `notas/v<versão>.md`, dizendo se há assinatura digital.

## Publicar

1. Copie `stj-mcp-setup-<versão>.exe` e o `.sha256` para a raiz (o git os ignora).
2. Faça commit e push das notas.
3. Confira e crie o rascunho:

   ```powershell
   .\scripts\publicar.ps1 -Versao <versão> -SoConferir
   .\scripts\publicar.ps1 -Versao <versão>
   ```

   Sem assinatura digital, o script para; use `-PermitirSemAssinatura` se for
   uma decisão consciente.
4. Revise o rascunho no GitHub e publique com o comando que o script mostra.

Publicar é definitivo: os arquivos e a tag não podem mais ser trocados.

## Página de download

A página fica em `site/` e é publicada pelo workflow `pagina` a cada push que a
altere. Ela consulta a versão mais recente no GitHub e mostra o link e o SHA-256
dela; se a consulta falhar, mostra os dados fixos do `site/index.html`. Ao publicar
uma versão nova, atualize esses dados fixos (versão, tamanho, SHA-256, link e comando `Get-FileHash`).
A logo e as fontes vêm da identidade do stj-mcp; as licenças das fontes estão em
`site/fontes/LICENCAS.txt`.

A imagem de prévia (`site/thumbnail.jpg`, usada ao compartilhar o link) vem de
`scripts/thumbnail.html`. Depois de alterá-la, gere de novo com
`.\scripts\gerar-thumbnail.ps1`.

## Se algo sair errado

- **Versão com defeito:** publique outra, com número novo, e avise nas notas da
  antiga. Nunca reaproveite um número.
- **Segredo ou arquivo privado publicado:** considere-o vazado. Troque o segredo
  primeiro; depois apague a versão ou limpe o histórico. Apagar não desfaz cópias.

## Proteções no GitHub

| Proteção | Efeito |
|---|---|
| Versões imutáveis | Arquivos e tag de versão publicada não mudam |
| Regra `proteger-main` | `main` não aceita force push nem exclusão |
| Regra `proteger-tags` | Tags `v*` não podem ser movidas nem apagadas |
| Secret scanning e push protection | Recusa segredos conhecidos no push |
| Relato privado de vulnerabilidade | Canal usado pelo `SECURITY.md` |
| Actions | Só ações do GitHub, fixadas por SHA, com token de leitura |
| GitHub Pages | Publicado só pelo workflow `pagina`, a partir do `main` |
