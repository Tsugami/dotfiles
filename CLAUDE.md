# dotfiles

Dotfiles clonados em `~/.dotfiles` e pensados para qualquer pessoa usar. **Tudo o que estiver aqui precisa funcionar em macOS, em Linux (qualquer distro: Debian/Ubuntu, Fedora, Arch, Alpine, openSUSE) e em Windows.** Uma mudança que só funciona na sua máquina não está pronta.

| Sistema | Como instala | O que recebe |
|---|---|---|
| macOS e Linux | `install.sh`, ou `make setup` dentro do repo | fish, tmux, Ghostty, git, starship |
| Windows nativo | `windows/install.ps1` e `windows/bootstrap.ps1` | PowerShell, Windows Terminal, git, starship |
| Windows com WSL | o caminho do Linux, dentro do WSL | o mesmo do Linux |

fish, tmux e Ghostty não rodam nativamente no Windows. Lá, o equivalente é o setup de `windows/`.

O `make link` (que chama `scripts/link.sh`) cria links simbólicos de `~/.config/fish`, `~/.config/git`, `~/.config/ghostty`, `~/.config/starship.toml` e `~/.tmux.conf` para este repo. Se já existir uma pasta ou arquivo de verdade no lugar, ele move para `<nome>.backup.<data>` antes. **Editar aqui é editar a configuração em uso**: um erro num arquivo do fish aparece no próximo shell aberto.

## Portabilidade

- **Nunca exija root.** Ferramenta instalada a partir de tarball é procurada nesta ordem: a variável que o usuário configurou, depois `~/.local/<ferramenta>`, depois o caminho do sistema. Exemplo: o `go.fish` usa `$GOROOT/bin`, `~/.local/go/bin` e `/usr/local/go/bin`. O `scripts/install-packages.sh` só usa `sudo` quando não está rodando como root e, sem `sudo`, para com uma mensagem clara.
- **Respeite o que o usuário já configurou.** Variável com valor padrão é escrita como `set -q VAR; or set -gx VAR <padrão>`, nunca sobrescrita. Vale para `EDITOR`, `GOROOT`, `CARGO_HOME`, `BUN_INSTALL`, `ASDF_DIR`, `ASDF_DATA_DIR`, `DEV_HOME`, `DOTFILES`, `ANDROID_HOME` e `JAVA_HOME`. O `~/.env.fish` é carregado primeiro (`conf.d/00-env.fish`), então quem quiser outro valor define lá.
- **Não fixe o caminho de instalação de uma ferramenta** em função ou completion. Chame pelo PATH: `command -q <cmd>; or return` e depois `command <cmd>`. A completion do Terragrunt chamava `$HOME/.terragrunt/bin/terragrunt` e quebrava para quem instalou em outro lugar.
- **Nomes de pacotes mudam por distro:** `bat` é `batcat` no Debian/Ubuntu, `exa` foi substituído por `eza`, `gh` é `github-cli` no Arch e no Alpine, e `git-delta` é `delta` no Alpine. O `cli.fish` e o `scripts/install-packages.sh` já tratam esses casos.
- **Ferramenta opcional nunca é obrigatória.** O git usa o `delta` só se ele existir, senão `less`, senão `cat`. Sem esse cuidado, o `git log` dava `fatal: unable to execute pager`.
- **Scripts de instalação** (`install.sh`, `scripts/*.sh`) são POSIX `sh`: nada de bash, e nada de `sed -i`, que tem sintaxe diferente no GNU e no BSD do macOS. Use `ln -sfn`, que funciona no GNU, no BSD e no BusyBox. Sem o `-n`, quando o destino já é um link para uma pasta, o `ln` cria o link novo **dentro** dela: foi assim que um `.config/git/git` quebrado, apontando para `/home/tsugami/...`, entrou no repo.
- **URLs do GitHub em HTTPS** no clone. Por SSH, só funciona para quem tem chave cadastrada.
- **Área de transferência no tmux:** `pbcopy` no macOS, `wl-copy` no Wayland, `xclip` no X11 e `clip.exe` no WSL. O `tmux.conf` escolhe com `if` síncrono, em que o último que casar vence.
- **A config do tmux em uso é o `tmux.conf` da raiz,** ligado em `~/.tmux.conf`. O `.config/tmux/` é a cópia do Oh my tmux! que veio do repo `Tsugami/.tmux`, hoje arquivado. Antes era um submódulo, e virou arquivos comuns em dezembro de 2026. Nada carrega essa pasta, então editar lá não muda o tmux.
- **Opção que só existe em tmux novo** vai com `set -q`, que ignora opção desconhecida em vez de dar erro ao carregar a config. O `allow-passthrough` só existe a partir do tmux 3.3, e o Ubuntu 22.04 traz o 3.2a. As linhas `allow-passthrough`, `focus-events`, `extended-keys` e `terminal-features 'xterm*:extkeys'` são o que o Claude Code pede para o Shift+Enter e as notificações funcionarem dentro do tmux.
- **Versão mínima do fish: 4.10.0.** A checagem fica em `functions/__dotfiles_check_fish_version.fish`. O shell interativo avisa no startup, pelo `conf.d/dotfiles.fish`, e o `make test` para com erro. O fish das distros costuma ser mais antigo: Debian 12 traz 3.6, Ubuntu 22.04 traz 3.3, Fedora traz 4.9 e Alpine traz 4.8. Para esses casos, o `scripts/install-fish.sh`, chamado pelo `install-packages`, instala o build estático oficial em `~/.local/bin`, sem root. Ele não baixa nada quando já existe um fish suportado.
- **Para subir o mínimo do fish,** mude a versão em `__dotfiles_check_fish_version.fish` e em `install-fish.sh`, e troque as duas somas sha256 do instalador pelas que o GitHub publica: `gh api repos/fish-shell/fish-shell/releases/tags/<versão> --jq '.assets[] | .name + " " + .digest'`. O teste "a versão que o install-fish.sh instala é suportada" falha se o instalador ficar abaixo do mínimo. Se o projeto do fish reenviar um asset, a soma muda e o instalador para com erro, o que é de propósito: o asset x86_64 do 4.10.0 já foi reenviado uma vez, dois dias depois do release, e o binário novo se identifica como 4.10.1, versão que não tem tag. Por isso o instalador roda o binário depois de instalar e mostra a versão que ele informa, não a do nome do arquivo.

## Fish

### Onde cada coisa fica

O layout segue os diretórios nativos do fish, e o nome do arquivo é o tema:

| Caminho | Quando o fish carrega | O que vai nele |
|---|---|---|
| `conf.d/<tema>.fish` | ao abrir o shell, em ordem alfabética | PATH, variáveis e abreviações de um tema |
| `functions/<nome>.fish` | na primeira chamada | uma função por arquivo, com o nome do arquivo igual ao da função |
| `completions/<cmd>.fish` | no primeiro `<Tab>` depois de `<cmd>` | a completion de um comando |
| `config.fish` | depois de todo o `conf.d/` | só o prompt (starship) e atalhos de teclado |

Regras:

- **Um arquivo por tema, nunca por tipo.** Nada de `aliases.fish`, `paths.fish` ou `completions.fish`: era assim antes, e mexer em Go exigia ler três arquivos. Algo novo de AWS vai num `aws.fish`, de Kubernetes em `kubernetes.fish`. Se o tema não existe, crie o arquivo.
- As únicas exceções com prefixo são `conf.d/00-env.fish` (carrega `~/.env.fish`) e `conf.d/00-path.fish` (PATH base). O `00-` faz os dois rodarem antes dos temas, o que mantém os diretórios dos temas na frente do PATH base.
- **Função nunca vai em `conf.d/`.** Vai em `functions/<nome>.fish`, carregada sob demanda.
- **Completion nunca é carregada no startup.** Completion gerada pela ferramenta vai em `completions/<cmd>.fish` com o conteúdo `command -q <cmd>; and <cmd> completion fish | source`. Veja `asdf.fish`, `helmfile.fish` e `k6.fish`.
- Os temas não devem depender uns dos outros. A exceção é `go.fish` e `java.fish`, que leem o `$ASDF_DIR` de `asdf.fish`; funciona porque `a` vem antes de `g` e `j`.

### Armadilha de ordem de carga

O `conf.d/` roda **antes** do `config.fish`. Uma variável definida no `config.fish` está vazia para tudo em `conf.d/`. Foi assim que o antigo `alias dotfiles="cd $DOTFILES"` virou `cd ` sem ninguém perceber. Variável usada por um tema é definida no próprio tema ou num arquivo que venha antes na ordem alfabética.

### PATH com `fish_add_path`

Sempre `fish_add_path --path <dir>`, e `--path --append` para prioridade baixa. Sem `--path`, ele grava na variável universal `fish_user_paths`, que persiste em `fish_variables` mesmo depois que a linha sai do repo. Nunca use `set -gx PATH "$PATH:..."`.

Como ele se comporta, testado no fish 4.10:

| O que recebe | Resultado |
|---|---|
| pasta que não existe | não adiciona nada |
| zero argumentos, por exemplo `$JAVA_HOME/bin` com `JAVA_HOME` não definida | não adiciona nada |
| **string vazia (`""`)** | **adiciona `.`, o diretório atual** |

Consequências:

- **Não coloque `test -d` nem `set -q` antes do `fish_add_path`** só para proteger o PATH. É redundante. Escreva direto `fish_add_path --path --append $JAVA_HOME/bin`.
- **Nunca passe um valor que pode ser string vazia.** O `go env GOBIN` devolve linha vazia quando o `GOBIN` não está definido, por isso o `go.fish` tem `test -n "$go_env[1]"`. O teste "GOBIN vazio não coloca o diretório atual no PATH" impede essa condicional de sumir.
- `test -d` continua valendo quando a escolha é do **valor de uma variável**, não do PATH. Exemplo: o `android.fish` escolhe entre `~/Android/Sdk` e `~/Library/Android/sdk` para definir o `ANDROID_HOME`.

### Convenções

- **Atalhos:** `abbr -a <nome> <expansão>` dentro de `if status is-interactive`. `alias` só para substituir um comando do sistema (`ls`, `cat`, `ps` e `top` em `cli.fish`). Abreviação que usa variável vai entre aspas simples, `abbr -a dev 'cd $DEV_HOME'`, para a variável ser lida na hora de executar.
- **Startup silencioso:** nada de `echo` ou `printf` em `conf.d/`. Saída no startup quebra uso não interativo, como `scp`. A única saída permitida é o aviso de fish abaixo do mínimo, e só no modo interativo. O sistema antigo de log (`log_debug`, `DF_LOG_LEVEL`) foi removido por isso. Para investigar a inicialização, use `fish --profile-startup /tmp/fish.prof`.
- **Variáveis:** `set -gx` para exportar e `set -l` para local. `set` sem escopo no topo de um arquivo do `conf.d/` cria variável global sem querer.
- **Comentários:** seguem a seção "Code Comments" abaixo, ou seja, nenhum por padrão. A documentação do layout fica na seção "Fish layout" do `README.md`.
- Sem shebang em `conf.d/`, porque esses arquivos são carregados com `source` e não executados.
- **Sintaxe:** a configuração pode usar tudo o que o fish 4.10 tem. A exceção é o código que roda justamente em fish antigo para avisar que ele é antigo: `__dotfiles_check_fish_version.fish`, o `conf.d/dotfiles.fish` e as duas primeiras linhas de `tests/support/run.fish`. Ali, só sintaxe que o fish 3.0 entende: nada de `path`, `$(...)` ou grupos nomeados no `string match`.
- **Recarregar** é `exec fish`. `source config.fish` não recarrega nada do `conf.d/`. A função `reload` faz `git pull`, `make setup` e `exec fish`. Use `make setup` e não `make`, porque o alvo padrão abre um fish dentro do fish.

### Não editar à mão

- **Arquivos do fisher:** `fish_plugins`, `conf.d/nvm.fish`, `functions/fisher.fish`, `functions/nvm.fish`, `completions/fisher.fish` e `completions/nvm.fish`. O fisher rastreia esses arquivos pelas variáveis universais `_fisher_*_files`. Altere com `fisher install` ou `fisher remove`, e não renomeie nem mescle com um tema. Rode o fisher com `</dev/null`: quando a entrada padrão não é um terminal, ele espera ler nomes de plugins dela e trava.
- **Completions geradas por ferramenta:** `stern.fish`, `nova.fish`, `openspec.fish` e `bun.fish`. Regenere com a própria ferramenta em vez de editar.
- **`fish_variables`:** tem variáveis universais e está no `.gitignore`.
- **`~/.env.fish`:** segredos locais, fora do repo. Nunca leia nem imprima os valores.
- Se o instalador do rustup recriar `conf.d/rustup.fish`, apague o arquivo. O `rust.fish` já faz `source $CARGO_HOME/env.fish`.

### O que vem de fora do repo no Mac principal

- **Homebrew** (`/opt/homebrew/bin`): vem do ambiente do zsh, o shell de login, via `brew shellenv` no `~/.zprofile`. O fish não define isso.
- **mise:** é ativado pelo `vendor_conf.d/mise-activate.fish` do Homebrew. Não duplique a ativação aqui.

### Validar antes de dizer que terminou

1. Sintaxe e formato de cada arquivo alterado: `fish --no-execute <arquivo>` e `fish_indent < <arquivo> | diff - <arquivo>`. Para `sh`: `sh -n <arquivo>`.
2. `make test`.
3. Startup num ambiente limpo, sem herdar o PATH do shell atual. Não pode haver nenhuma linha antes do PATH:
   ```bash
   fish_bin=$(command -v fish)
   env -i HOME="$HOME" USER="$USER" TERM=xterm-256color PATH="$(dirname "$fish_bin"):/usr/bin:/bin" \
     "$fish_bin" -i -c 'printf "%s\n" $PATH'
   ```
   Para refatorações, salve essa saída (e também `abbr --show`, `functions -n` e as variáveis do tema) antes de mexer, e compare com `diff` depois. A refatoração por temas manteve o PATH idêntico linha por linha, e esse é o critério.
4. Modo não interativo, que tem de sair vazio: `fish -c true`.
5. **Em Linux de verdade**, quando a mudança toca startup, scripts ou pacotes. No Mac, use o Podman: `podman machine start`, rode o repo copiado em `debian:12`, `ubuntu:22.04`, `fedora:latest` e `alpine:latest` (o Alpine usa BusyBox, não GNU) e depois `podman machine stop`. Passe `-e TERM=xterm-256color`, senão o fish reclama do terminal. Copie o repo para dentro do container em vez de montar com escrita, e apague o `fish_variables` da cópia. Como o fish dessas distros é mais antigo que o 4.10, rode `scripts/install-packages.sh` antes e ponha `~/.local/bin` na frente do PATH do container.

Se rodar esses comandos a partir do zsh, não guarde `env -i ...` numa variável `$E` para reaproveitar: o zsh não separa palavras e tenta executar a string inteira. Use uma função.

### Funções e testes

- **Funções auxiliares** ficam em `functions/__<função pública>_<papel>.fish`, por exemplo `__dot_install_tmux_fetch` e `__switch_kubeconfig_check_choice`. O `__` esconde a função do `<Tab>`, e o prefixo deixa o nome único no grep.
- **`--description`** só em funções públicas, porque aparece no `<Tab>`. As auxiliares não levam.
- **Testes:** `make test`. Na primeira execução, ele baixa o [fishtape](https://github.com/jorgebucaran/fishtape) 4.1.1 para `.cache/`, que está no `.gitignore`. O fishtape **não** fica no `fish_plugins`, para não instalar um executor de testes no shell de quem usa os dotfiles. Cada arquivo de teste roda num processo próprio, com HOME e TMPDIR temporários.
- **Local dos testes:** a raiz do repo, em `tests/`, e não `.config/fish/tests/`. O fishtape carrega o `conf.d/` da pasta acima da de testes, e o `conf.d/nvm.fish` chama `exit`, o que derruba o teste no meio. O runner fica em `tests/support/run.fish`, fora do glob `tests/*.fish`.
- **Testes de tema (`conf.d/`):** use `eval_after_conf_d <tema> '<expressão>' VAR=valor...`, de `tests/support/setup.fish`. Ele carrega só aquele tema num fish com ambiente vazio (`env -i`), que recebe só o `HOME`, `PATH=~/fakebin` e as variáveis passadas, e imprime o resultado da expressão. O ambiente vazio é necessário porque o runner do GitHub define `JAVA_HOME` e `ANDROID_HOME`: um teste que herdava o ambiente passava no Mac e falhou no primeiro run do CI.
- **Fakes de I/O externo** ficam em `tests/support/`. `fake_<comando>.fish` define uma função com o nome do comando e é configurada por variáveis globais `fake_<comando>_*`. Quando o código testa com `command -q`, que ignora funções, o fake é um executável `fake_<comando>` copiado para uma pasta do PATH do teste. Teste nenhum pode acessar a rede: o `curl` é sempre o fake.
- **Regressão:** depois de corrigir um bug, reintroduza o bug numa cópia do código e confirme que algum teste falha. Foi assim que os testes atuais foram validados.
- **Cores nos testes:** filtre com `$terminal_codes_pattern`, de `tests/support/setup.fish`. Ele cobre `\e[...m`, o único formato que o fish 4.10 emite, em qualquer `TERM`.
- **Testes de script `sh`:** o fake é um executável copiado para `~/fakebin`, na frente do PATH. Exemplos: `fake_gh`, `fake_curl`, `fake_uname` e `fake_fish`. O `fake_fish` lê a versão do arquivo `fish-version` da própria pasta, o que permite ter dois fish com versões diferentes no mesmo teste.
- **`dot_install_tmux`:** o nome dos arquivos de release do `tmux-builds` é `tmux-<versão>-<macos|linux>-<arm64|x86_64>.tar.gz`, e não o `Darwin`/`aarch64` que o `uname` devolve. Por isso existe o `__dot_install_tmux_platform`. Antes de mudar a URL, confira com `gh api repos/tmux/tmux-builds/releases/latest --jq '.assets[].name'`.

## Ghostty

Roda em macOS e Linux; não existe para Windows. O arquivo é o mesmo nos dois, em `~/.config/ghostty/config`.

- **Validar depois de editar:** no Linux, `ghostty +validate-config`. No macOS, `/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config`, porque o `ghostty` do PATH pode ser o binário embutido de outro app (no Mac principal, o do cmux, mais antigo).
- **Caracteres invisíveis:** um caractere colado antes da chave invalida a linha sem nenhum sinal visual. Um `∑` (Option+W no macOS) já desligou o `font-size` assim. Confira os bytes com `xxd` quando o validador disser `unknown field`.
- **Arquivo do app no macOS:** o Ghostty também lê `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`, depois do repo e com prioridade. Qualquer coisa escrita nele sobrescreve os dotfiles.
- **Recarregar no app:** `Cmd+Shift+,` no macOS, `Ctrl+Shift+,` no Linux.

## Git

- **Identidade fica fora do repo,** em `~/.gitconfig`, que o git lê depois de `~/.config/git/config`. O `scripts/link.sh` cria o arquivo vazio e avisa quando falta nome e e-mail. Com o `~/.gitconfig` existindo, `git config --global` grava nele e não no repo. Nunca coloque `[user]` em `.config/git/config`.
- Alias de git sem `!` não repete o `git`: é `psh = push -u origin HEAD`, não `git push ...`.
- Commits direto na `main`, como no resto do histórico. Mensagem curta em inglês, em minúsculas, no formato Conventional Commits, porque o prefixo define a versão do release (veja "Releases").
- **Nunca** adicione `Co-Authored-By` de IA nem assinatura de ferramenta em commit ou PR.
- Commit e push só quando pedido. Outras máquinas também fazem push neste repo: se o push for rejeitado, não use force-push; mostre os commits remotos e pergunte como integrar.

## Releases

Todo push na `main` gera um GitHub Release, pelo `.github/workflows/release.yml`:

1. O job `test` instala o fish com `scripts/install-fish.sh`, roda o `shellcheck` em `install.sh` e `scripts/*.sh`, e roda o `make test`. Release só sai com os testes passando.
2. O job `release` roda o `scripts/publish-release.sh`, que calcula a versão com o `scripts/next-version.sh` a partir das mensagens desde o último release:

| Mensagem | Versão |
|---|---|
| `tipo!:` ou rodapé `BREAKING CHANGE:` | major |
| `feat:` ou `feat(escopo):` | minor |
| qualquer outra, com ou sem prefixo | patch |

O primeiro release é `v1.0.0`. O que impede a pipeline de falhar por motivo alheio ao código:

- **Pode rodar de novo:** se o commit já tem release, ela termina com sucesso sem criar nada. Se o commit tem a tag mas não o release, ela cria o release com essa tag.
- **Tags fora do padrão `vX.Y.Z`** (como `v2.0.0-rc.1`) são ignoradas, e versão já usada por outra tag pula para a próxima livre.
- **Erro passageiro da API do GitHub:** o `gh release create` é tentado três vezes.
- **Pushes seguidos** entram na fila do grupo `release`, sem cancelar o que já está rodando. Um push que fica para trás não perde nada, porque as notas do próximo release listam todos os commits desde o anterior.
- **Sem `apt-get` no CI:** o runner `ubuntu-latest` já traz `shellcheck`, `make`, `curl` e `gh`, e o fish vem do build oficial com sha256 fixado.

O `actions/checkout` está fixado pelo SHA do commit. Para atualizar, pegue o SHA da nova tag com `gh api repos/actions/checkout/git/ref/tags/<tag>` e valide o workflow com `actionlint` (no Mac, a imagem `docker.io/rhysd/actionlint` no Podman).

## Code style
- Functions: 4-20 lines. Split if longer.
- Files: under 500 lines. Split by responsibility.
- One thing per function, one responsibility per module (SRP).
- Names: specific and unique. Avoid `data`, `handler`, `Manager`.
  Prefer names that return <5 grep hits in the codebase.
- Types: explicit. No `any`, no `Dict`, no untyped functions.
- No code duplication. Extract shared logic into a function/module.
- Early returns over nested ifs. Max 2 levels of indentation.
- Exception messages must include the offending value and expected shape.

## Code Comments
- Do NOT add code comments (`//`, `/* */`, `#`, docstrings) by default.
- Write self-explanatory code through clear naming, small functions, and strict types instead of explaining logic with prose.
- Never leave TODOs, commented-out code, or comments apologizing for workarounds—fix the root cause instead.
- Only add a comment if strictly required by tooling (e.g., directive pragmas) or to document a non-obvious external/runtime quirk that cannot be expressed in code or types.

## Tests
- Tests run with a single command: `make test`. For startup config in `conf.d/`, also run the checks in "Validar antes de dizer que terminou".
- Every new function gets a test. Bug fixes get a regression test.
- Mock external I/O (API, DB, filesystem) with named fake classes,
  not inline stubs.
- Tests must be F.I.R.S.T: fast, independent, repeatable,
  self-validating, timely.

## Dependencies
- Inject dependencies through constructor/parameter, not global/import.
- Wrap third-party libs behind a thin interface owned by this project.

## Structure
- Follow the framework's convention (Rails, Django, Next.js, etc.).
- Prefer small focused modules over god files.
- Predictable paths: controller/model/view, src/lib/test, etc.

## Formatting
- Use the language default formatter (`fish_indent --write` for `.fish`, `cargo fmt`, `gofmt`, `prettier`,
  `black`, `rubocop -A`). Don't discuss style beyond that.

## Logging
- Structured JSON when logging for debugging / observability.
- Plain text only for user-facing CLI output.
