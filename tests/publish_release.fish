set -g publish_release (path resolve (status dirname)/../scripts/publish-release.sh)

mkdir -p ~/fakebin ~/repo
cp (status dirname)/support/fake_gh ~/fakebin/gh
set -gx PATH ~/fakebin $PATH
set -gx PUBLISH_RETRY_DELAY 0
set -gx FAKE_GH_LOG $TMPDIR/gh.log
set -gx FAKE_GH_RELEASES $TMPDIR/gh.releases
set -gx FAKE_GH_NOTES $TMPDIR/gh.notes
set -gx FAKE_GH_FAILURES $TMPDIR/gh.failures
set -gx GIT_AUTHOR_NAME test
set -gx GIT_AUTHOR_EMAIL test@example.com
set -gx GIT_COMMITTER_NAME test
set -gx GIT_COMMITTER_EMAIL test@example.com

cd ~/repo
git init -q -b main
git commit -q --allow-empty -m "chore: init"

$publish_release >/dev/null
@test "sem tag nenhuma, publica v1.0.0 no commit atual" (tail -n 1 $FAKE_GH_LOG | string match -r '^release create \S+ --target \S+') = "release create v1.0.0 --target "(git rev-parse HEAD)

git tag v1.0.0
git commit -q --allow-empty -m "feat: nova função"
$publish_release >/dev/null
@test "feat depois da v1.0.0 publica v1.1.0" (tail -n 1 $FAKE_GH_LOG | string split ' ')[3] = v1.1.0
@test "notas listam só os commits desde a versão anterior" (string join '|' -- (string replace -r ' \(\w+\)$' '' <$FAKE_GH_NOTES)) = "- feat: nova função"

git tag v1.1.0
set -l calls_before (count (cat $FAKE_GH_LOG))
@test "rodar de novo no mesmo commit não cria nada" ($publish_release) = "Release v1.1.0 already exists, nothing to do"
@test "a segunda execução só consulta o release" (count (cat $FAKE_GH_LOG)) -eq (math $calls_before + 1)

git commit -q --allow-empty -m "fix: corrige"
git tag v1.1.1
$publish_release >/dev/null
@test "tag no commit atual sem release cria o release com essa tag" (tail -n 1 $FAKE_GH_LOG | string split ' ')[3] = v1.1.1
@test "notas da recuperação vêm da versão anterior à tag" (string join '|' -- (string replace -r ' \(\w+\)$' '' <$FAKE_GH_NOTES)) = "- fix: corrige"

git branch -q outro
git checkout -q outro
git commit -q --allow-empty -m "feat: em outra branch"
git tag v1.2.0
git checkout -q main
git commit -q --allow-empty -m "feat: na main"
$publish_release >/dev/null
@test "versão já usada por tag em outro commit pula para a próxima livre" (tail -n 1 $FAKE_GH_LOG | string split ' ')[3] = v1.2.1

git tag v1.2.1
git commit -q --allow-empty -m "docs: texto"
echo 2 >$FAKE_GH_FAILURES
@test "erro passageiro da API é tentado de novo" ($publish_release 2>/dev/null) = "Released v1.2.2"

git tag v1.2.2
git commit -q --allow-empty -m "docs: mais texto"
echo 3 >$FAKE_GH_FAILURES
@test "depois de 3 falhas, para com erro e mostra a versão" ($publish_release 2>&1 >/dev/null | string match -e publish-release) = "publish-release: could not create release 'v1.2.3' after 3 attempts (expected gh release create to succeed; check that the job has contents: write)"

git tag v9.0.0-rc.1
git commit -q --allow-empty -m "fix: depois de uma tag fora do padrão"
git tag vnext
$publish_release >/dev/null
@test "tags fora do padrão vX.Y.Z são ignoradas" (tail -n 1 $FAKE_GH_LOG | string split ' ')[3] = v1.2.3
