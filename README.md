# stj-mcp

**Consulte julgados do Superior Tribunal de Justiça direto na conversa com o Claude.**

O stj-mcp conecta o Claude Desktop e o Claude Code a uma base local de julgados
do STJ, instalada no seu computador. Você pergunta em português comum, e o Claude
busca os julgados e responde com a citação de cada um.

**[Baixar para Windows](https://rodneyrinaldi.github.io/stj-agent-mcp-install/)** ·
[Instalar](#instalação) ·
[Guia de instalação](GUIA-DE-INSTALACAO.md) ·
[Como usar](#como-usar) ·
[Problemas comuns](#problemas-comuns) ·
[Ajuda](#ajuda)

> [!IMPORTANT]
> Projeto independente, **sem vínculo com o Superior Tribunal de Justiça**. A base
> é um recorte da jurisprudência, não o acervo completo: um resultado vazio não
> significa que não existam julgados sobre o assunto. Confira sempre o texto
> oficial antes de citar uma decisão.

## O que ele faz

- **Busca por significado:** encontra julgados pelo sentido da pergunta, mesmo que
  a ementa use outras palavras.
- **Contraste:** traz um precedente favorável e um desfavorável sobre o mesmo tema.
- **Filtros exatos:** órgão julgador, classe, tema, ano, relator, resultado ou
  trecho da ementa.
- **Texto da decisão:** abre um julgado pelo número do processo.
- **Citação pronta:** acompanha todo julgado devolvido.

O instalador inclui uma base reduzida, para experimentar.

## Requisitos

| Item | Necessário |
|---|---|
| Sistema | Windows 10 ou 11, 64 bits (x64) |
| Claude | Claude Desktop ou Claude Code |
| Espaço em disco | Cerca de 1,5 GB |
| Memória | Cerca de 1,2 GB livres durante o uso |
| Internet | Na instalação, para baixar o modelo de busca (cerca de 1,2 GB, uma vez) |

## Instalação

1. Na [página de download](https://rodneyrinaldi.github.io/stj-agent-mcp-install/), baixe o instalador. Todas as versões ficam
   na página de [versões](https://github.com/rodneyrinaldi/stj-agent-mcp-install/releases).
2. [Confira o arquivo](#conferir-o-arquivo).
3. Dê dois cliques nele e siga o assistente. Não é preciso ser administrador.
4. Feche o Claude por completo, inclusive pelo ícone perto do relógio, e abra de novo.

Para confirmar que deu certo, pergunte ao Claude: *"Qual o status do stj-mcp?"*

Para atualizar o programa, instale a versão nova por cima. A base já instalada é
mantida.

### Conferir o arquivo

Baixe o instalador somente da página de download ou deste repositório. No PowerShell, na pasta do download:

```powershell
Get-FileHash .\stj-mcp-setup-<versão>.exe
```

O resultado deve ser igual ao SHA-256 das notas da versão; maiúsculas e minúsculas
não importam. **Se for diferente, não execute o arquivo.**

Se o navegador avisar que o arquivo não é baixado com frequência, o download fica
pausado: no Chrome ou no Edge, abra os downloads com **Ctrl+J** e escolha
**Manter** (no Edge, pelo menu de três pontos ao lado do arquivo). O passo a passo
está no [guia de instalação](GUIA-DE-INSTALACAO.md#baixar-o-instalador-e-conferir-o-arquivo).

Se a versão não tiver assinatura digital, o que as notas informam, o Windows pode
mostrar "O Windows protegeu o computador". Com o SHA-256 conferido, clique em
**Mais informações** e em **Executar assim mesmo**.

<details>
<summary>Conferir também a origem, com o GitHub CLI</summary>

O [GitHub CLI](https://cli.github.com) confirma que o arquivo é o mesmo que foi
publicado neste repositório:

```powershell
gh release verify-asset v<versão> .\stj-mcp-setup-<versão>.exe --repo rodneyrinaldi/stj-agent-mcp-install
```

</details>

## Como usar

Converse normalmente e mencione **"stj-mcp"**, para o Claude saber que deve
consultar esta base.

| Para | Pergunte, por exemplo |
|---|---|
| Pesquisar um assunto | *"Busque no stj-mcp julgados sobre dano moral por atraso de voo."* |
| Ver os dois lados | *"No stj-mcp, traga um julgado favorável e um desfavorável sobre negativa de cobertura por plano de saúde."* |
| Filtrar | *"Liste no stj-mcp os julgados da Terceira Turma de 2023 cuja ementa menciona plano de saúde."* |
| Ler a decisão | *"Mostre a decisão completa do segundo julgado da lista."* |
| Conhecer a base | *"Qual o período e a quantidade de julgados do stj-mcp?"* |

A base liga sozinha na primeira pergunta e desliga após 10 minutos sem uso,
liberando a memória. A primeira busca pode demorar alguns segundos.

"Favorável" e "desfavorável" referem-se a **quem recorreu** e vêm de uma
classificação automática, não oficial. Leia a decisão antes de usá-la.

O guia completo fica no menu Iniciar, em **stj-mcp → Guia do usuário**.

## Privacidade

- **No seu computador:** a base e a busca. O programa só usa a internet para
  baixar o modelo de busca.
- **Na conversa com o Claude:** a sua pergunta e os julgados devolvidos são
  processados pela Anthropic, como em qualquer conversa. Não inclua dados
  sigilosos que você não enviaria ao Claude.

## Problemas comuns

| Situação | O que fazer |
|---|---|
| O Claude não encontra o stj-mcp | Feche o Claude por completo e abra de novo. Se continuar, use o atalho **Conectar ao Claude**, no menu Iniciar. |
| O modelo de busca não foi baixado | Use o atalho **Baixar o modelo de busca**, no menu Iniciar. |
| A base está desligada | Peça ao Claude: *"Ligue o stj-mcp."* |
| Nenhum julgado encontrado | Use outras palavras ou menos filtros e confira o período da base. |
| Outro erro | Abra o atalho **Verificar a instalação**, no menu Iniciar, e veja o que ele indica. |

## Desinstalação

Em **Configurações → Aplicativos → Aplicativos instalados**, escolha **stj-mcp** e
**Desinstalar**. O assistente pergunta se deve apagar também a base e o modelo de
busca.

## Ajuda

- **Dúvida ou erro:** [abra um relato](https://github.com/rodneyrinaldi/stj-agent-mcp-install/issues/new/choose).
  A página é pública: não inclua dados de clientes nem de processos sigilosos.
- **Falha de segurança:** siga a [política de segurança](SECURITY.md), que usa um
  canal privado.

## Licença

Copyright © 2026 Rodney Rinaldi. Todos os direitos reservados.

O uso é gratuito e pessoal, nos termos da [licença](LICENSE), que não permite
redistribuir nem modificar o programa. Este repositório distribui apenas o
instalador; o código-fonte não é público. Os componentes de terceiros e suas
licenças estão em `THIRD-PARTY-NOTICES.md`, instalado com o programa.

"Claude" é marca da Anthropic, citada apenas para indicar compatibilidade.
