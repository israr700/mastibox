# Masti Box – user app (UI preview)
Developed by Israr

Demo content only (no Firebase yet). Videos are short public sample clips until the admin panel uploads real memes.

## Termux
    cd ~ && rm -rf mastibox && mkdir mastibox && cd mastibox
    unzip -o /sdcard/Download/MastiBox_UI.zip
    cd mastibox
    git init && git add . && git commit -m "Masti Box UI"
    git branch -M main
    gh repo create mastibox --public --source=. --push
    sleep 20; gh run watch
    gh run download -n MastiBox -D /sdcard/Download/MastiBox
