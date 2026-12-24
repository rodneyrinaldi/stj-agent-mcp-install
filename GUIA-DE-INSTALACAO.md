# Guia de instalação do stj-mcp

Atualizado em 24/12/2026.

O stj-mcp liga o Claude a uma base de julgados do Superior Tribunal de Justiça instalada no seu computador. Você pergunta em português comum e o Claude responde com os julgados e a citação de cada um. A instalação leva cerca de 15 minutos, quase todos no download do modelo de busca.

## Antes de começar

Confira se o seu computador atende a estes requisitos:

| Item | Necessário |
| --- | --- |
| Sistema | Windows 10 ou 11, 64 bits |
| Claude | Claude Desktop ou Claude Code, já instalado e com login feito |
| Espaço em disco | Cerca de 1,5 GB, mais o tamanho da base completa, se você tiver uma |
| Memória livre | Cerca de 1,2 GB durante o uso |
| Internet | Só na instalação, para baixar o modelo de busca (cerca de 1,2 GB, uma vez) |
| Permissão | Não precisa ser administrador do computador |

O instalador já traz uma base reduzida, para você experimentar. Uma base completa, com o seu nome e a sua OAB, é entregue à parte e instalada depois (veja [Instalar uma base completa e atualizar](#instalar-uma-base-completa-e-atualizar)).

## Baixar o instalador e conferir o arquivo

Baixe o instalador somente da [página de download do stj-mcp](https://rodneyrinaldi.github.io/stj-agent-mcp-install/) ou da página de [versões](https://github.com/rodneyrinaldi/stj-agent-mcp-install/releases). Qualquer outro endereço não é oficial.

1. Na página, abra a versão mais recente e baixe o arquivo `stj-mcp-setup-<versão>.exe`.
2. Se o navegador avisar que o arquivo não é baixado com frequência ou pode ser perigoso, o download fica pausado até você confirmar:
   - **Chrome:** abra os downloads com **Ctrl+J** e, no stj-mcp, clique em **Manter**. Se aparecer, clique também em **Manter assim mesmo**.
   - **Edge:** abra os downloads com **Ctrl+J**, clique nos três pontos ao lado do stj-mcp e escolha **Manter**. Se aparecer, clique em **Mostrar mais** e em **Manter assim mesmo**.

   Enquanto você não confirma, o arquivo fica na pasta Downloads com um nome provisório, como `Não confirmado 123456.crdownload`, e não pode ser usado.
3. Anote o código SHA-256 que aparece nas notas da mesma versão.
4. Abra o PowerShell: menu Iniciar, digite PowerShell e tecle Enter.
5. Vá até a pasta do download e calcule o código do arquivo:

```powershell
cd "$env:USERPROFILE\Downloads"
Get-FileHash .\stj-mcp-setup-<versão>.exe
```

O código mostrado deve ser igual ao das notas da versão; maiúsculas e minúsculas não importam. **Se for diferente, não execute o arquivo**: apague-o e baixe de novo.

## Instalar

1. Dê dois cliques no `stj-mcp-setup-<versão>.exe`.
2. Se o Windows mostrar "O Windows protegeu o computador", clique em **Mais informações** e depois em **Executar assim mesmo**. Faça isso só depois de conferir o código SHA-256.
3. Siga o assistente. Ele instala o programa, a base de experimentação e o modelo de busca, e conecta o stj-mcp ao Claude Desktop e ao Claude Code.
4. Espere o download do modelo de busca terminar (cerca de 1,2 GB). Não desligue a internet nesse momento.
5. Feche o Claude por completo, inclusive pelo ícone perto do relógio, e abra de novo.

Para confirmar que deu certo, pergunte ao Claude: *"Qual o status do stj-mcp?"* A resposta mostra a base instalada, o período e a quantidade de julgados.

A instalação cria atalhos no menu Iniciar, na pasta **stj-mcp**: Guia do usuário, Conectar ao Claude, Baixar o modelo de busca e Verificar a instalação.

## Primeiro uso no Claude

Converse normalmente e mencione **stj-mcp** na pergunta, para o Claude saber que deve consultar esta base. A base liga sozinha na primeira pergunta, que pode levar alguns segundos, e desliga após 10 minutos sem uso.

| Para | Pergunte, por exemplo |
| --- | --- |
| Pesquisar um assunto | *"Busque no stj-mcp julgados sobre dano moral por atraso de voo."* |
| Ver os dois lados | *"No stj-mcp, traga um julgado favorável e um desfavorável sobre negativa de cobertura por plano de saúde."* |
| Filtrar | *"Liste no stj-mcp os julgados da Terceira Turma de 2023 cuja ementa menciona plano de saúde."* |
| Ler a decisão | *"Mostre a decisão completa do segundo julgado da lista."* |
| Conhecer a base | *"Qual o período e a quantidade de julgados do stj-mcp?"* |

Todo julgado devolvido vem com a citação pronta. "Favorável" e "desfavorável" referem-se a quem recorreu e vêm de uma classificação automática, não oficial: leia a decisão antes de usá-la.

## Instalar uma base completa e atualizar

A base completa (últimos 5 anos ou total) e as atualizações mensais ou semestrais chegam como um arquivo `.zip` identificado com o seu nome e a sua OAB, acompanhado de um código SHA-256. Antes de instalar, confira o arquivo como no instalador:

```powershell
Get-FileHash "C:\Downloads\<arquivo recebido>.zip"
```

Depois, use o comando do tipo do arquivo, no PowerShell:

| Arquivo recebido | Comando | O que faz |
| --- | --- | --- |
| Base inicial: últimos 5 anos ou total | `stj-mcp importar --zip "C:\Downloads\<arquivo>.zip"` | Substitui a base instalada, inclusive a de experimentação |
| Atualização mensal ou semestral | `stj-mcp atualizar --zip "C:\Downloads\<arquivo>.zip"` | Soma os julgados novos à sua base, sem apagar nada |

- Comece sempre pela base inicial: a atualização só soma à base da sua própria OAB.
- O programa confere se o arquivo é original, se está inteiro, se é seu e se o comando é o certo. Se algo não bater, ele explica o motivo e a base anterior continua intacta.
- Um arquivo de 2 GB leva alguns minutos. Pode interromper com Ctrl+C ou fechar a janela: nada se estraga, basta rodar de novo.
- Os dois comandos podem rodar com o Claude aberto. No fim, pergunte *"Qual o status do stj-mcp?"* para ver o titular, o período e a quantidade de julgados.

Para atualizar o programa, baixe o instalador da versão nova e instale por cima. A base instalada é mantida.

## Problemas comuns

Primeiro, abra o atalho **Verificar a instalação** no menu Iniciar, ou rode `stj-mcp status` no PowerShell: ele aponta a maioria dos problemas e diz o que fazer.

| O que acontece | O que fazer |
| --- | --- |
| O Claude não encontra o stj-mcp | Feche o Claude por completo, inclusive pelo ícone perto do relógio, e abra de novo. Se continuar, use o atalho **Conectar ao Claude** |
| O modelo de busca não foi baixado | Use o atalho **Baixar o modelo de busca** |
| A base está desligada | Peça ao Claude: *"Ligue o stj-mcp."* |
| A primeira pergunta demora | É normal: a base está sendo ligada. As seguintes são rápidas |
| Nenhum julgado encontrado | Use outras palavras ou menos filtros, e confira o período da base no status |
| "stj-mcp não é reconhecido como comando" | Feche e abra o PowerShell. Se continuar, use o caminho completo: `& "$env:LOCALAPPDATA\Programs\stj-mcp\stj-mcp.exe" status` |
| "Arquivo recusado: … incompleto ou corrompido" | O download foi interrompido. Baixe de novo e confira o SHA-256 |
| "Arquivo recusado: … use stj-mcp importar" ou "… use stj-mcp atualizar" | Rode o comando que a mensagem indica |
| "Arquivo recusado: … a base instalada é a degustação" ou "… de outro titular" | Importe primeiro a sua base inicial e depois as atualizações |
| Outro "Arquivo recusado" | Peça o arquivo de novo a quem fornece a base. A sua base não mudou |

Persistindo o problema, [abra um relato](https://github.com/rodneyrinaldi/stj-agent-mcp-install/issues/new/choose). A página é pública: não inclua dados de clientes nem de processos sigilosos.

## Desinstalar

Em **Configurações do Windows → Aplicativos → Aplicativos instalados**, escolha **stj-mcp** e **Desinstalar**. O assistente pergunta se deve apagar também a base e o modelo de busca. Se você tiver uma base completa, guarde o arquivo `.zip` recebido antes de apagá-la: sem ele, será preciso pedir o arquivo de novo.

## Privacidade e avisos

- **No seu computador:** a base, que é criptografada, e a busca. O programa só usa a internet para baixar o modelo de busca.
- **Na conversa com o Claude:** a sua pergunta e os julgados devolvidos são processados pela Anthropic, como em qualquer conversa. Não inclua dados sigilosos que você não enviaria ao Claude.
- **Base identificada:** a base completa traz o seu nome e a sua OAB, que podem aparecer nas respostas. Ela é de uso pessoal: não a repasse a terceiros.
- **A base é um recorte da jurisprudência do STJ**, não o acervo completo. Um resultado vazio não significa que não existam julgados sobre o assunto. Confira sempre o texto oficial antes de citar uma decisão.
- O stj-mcp é um projeto independente, **sem vínculo com o Superior Tribunal de Justiça**. O uso segue a [licença](LICENSE) que acompanha o programa.
