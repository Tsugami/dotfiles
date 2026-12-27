if not set -q ANDROID_HOME
    for sdk in ~/Android/Sdk ~/Library/Android/sdk
        test -d $sdk; and set -gx ANDROID_HOME $sdk; and break
    end
end

fish_add_path --path --append $ANDROID_HOME/cmdline-tools/latest/bin $ANDROID_HOME/platform-tools $ANDROID_HOME/emulator $ANDROID_HOME/tools $ANDROID_HOME/tools/bin
