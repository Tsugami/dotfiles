source (status dirname)/support/setup.fish

mkdir -p ~/fakebin ~/custom-bun/bin ~/custom-cargo ~/custom-dev ~/.terragrunt-elsewhere/bin
printf '#!/bin/sh\n' >~/fakebin/nano
chmod +x ~/fakebin/nano
echo 'set -gx CARGO_ENV_LOADED yes' >~/custom-cargo/env.fish

@test "EDITOR já definido não é sobrescrito" (eval_after_conf_d editor 'echo $EDITOR' EDITOR=helix) = helix
@test "sem EDITOR, usa o primeiro editor instalado" (eval_after_conf_d editor 'echo $EDITOR') = nano
@test "BUN_INSTALL configurado entra no PATH" (eval_after_conf_d bun 'contains -- $BUN_INSTALL/bin $PATH; and echo $BUN_INSTALL' BUN_INSTALL=$HOME/custom-bun) = $HOME/custom-bun
@test "CARGO_HOME configurado carrega o env.fish de lá" (eval_after_conf_d rust 'echo $CARGO_ENV_LOADED' CARGO_HOME=$HOME/custom-cargo) = yes
@test "ASDF_DIR já definido não é sobrescrito" (eval_after_conf_d asdf 'echo $ASDF_DIR' ASDF_DIR=$HOME/custom-asdf) = $HOME/custom-asdf
@test "DEV_HOME já definido não é sobrescrito" (eval_after_conf_d dotfiles 'echo $DEV_HOME' DEV_HOME=$HOME/custom-dev) = $HOME/custom-dev
@test "pasta do Terragrunt que não existe não entra no PATH" (eval_after_conf_d terraform 'contains -- ~/.terragrunt/bin $PATH; and echo presente; or echo ausente') = ausente

mkdir -p ~/.terragrunt/bin
@test "pasta do Terragrunt que existe entra no PATH" (eval_after_conf_d terraform 'contains -- ~/.terragrunt/bin $PATH; and echo presente; or echo ausente') = presente

@test "opencode sem a pasta de instalação não muda o PATH" (eval_after_conf_d opencode 'string join : -- $PATH') = $HOME/fakebin
mkdir -p ~/.opencode/bin
@test "opencode instalado na home entra no PATH" (eval_after_conf_d opencode 'contains -- ~/.opencode/bin $PATH; and echo presente; or echo ausente') = presente

mkdir -p ~/custom-jdk/bin ~/custom-android/platform-tools
@test "JAVA_HOME configurado entra no PATH" (eval_after_conf_d java 'contains -- $JAVA_HOME/bin $PATH; and echo presente; or echo ausente' JAVA_HOME=$HOME/custom-jdk) = presente
@test "ANDROID_HOME configurado entra no PATH" (eval_after_conf_d android 'contains -- $ANDROID_HOME/platform-tools $PATH; and echo presente; or echo ausente' ANDROID_HOME=$HOME/custom-android) = presente
@test "temas sem a ferramenta instalada não mudam o PATH" (eval_after_conf_d java 'string join : -- $PATH') = $HOME/fakebin
