set -g next_version (path resolve (status dirname)/../scripts/next-version.sh)

@test "sem versão anterior, a primeira é v1.0.0" ($next_version </dev/null) = v1.0.0
@test "fix sobe o patch" (printf 'fix: corrige\n' | $next_version v1.2.3) = v1.2.4
@test "docs e chore também sobem o patch, porque toda mudança gera versão" (printf 'docs: x\nchore: y\n' | $next_version v1.2.3) = v1.2.4
@test "commit sem prefixo sobe o patch" (printf 'update readme\n' | $next_version v1.2.3) = v1.2.4
@test "feat sobe o minor e zera o patch" (printf 'feat: nova\n' | $next_version v1.2.3) = v1.3.0
@test "feat com escopo sobe o minor" (printf 'feat(fish): nova\n' | $next_version v1.2.3) = v1.3.0
@test "! no tipo sobe o major" (printf 'refactor(git)!: muda\n' | $next_version v1.2.3) = v2.0.0
@test "BREAKING CHANGE no rodapé sobe o major" (printf 'fix: x\n\nBREAKING CHANGE: muda tudo\n' | $next_version v1.2.3) = v2.0.0
@test "o maior bump entre os commits vence" (printf 'fix: a\nfeat: b\ndocs: c\n' | $next_version v1.2.3) = v1.3.0
@test "feature no meio da palavra não conta como feat" (printf 'featured: x\n' | $next_version v1.2.3) = v1.2.4
@test "versão inválida falha e mostra o valor" ($next_version 1.2 </dev/null 2>&1) = "next-version: invalid version '1.2' (expected vMAJOR.MINOR.PATCH without leading zeros, like v1.2.3)"
@test "zero à esquerda é inválido" ($next_version v1.08.0 </dev/null >/dev/null 2>&1; echo $status) = 1
