# Masti Box – user app (UI v2, "Neon Pop")
Developed by Israr

Demo content only (no Firebase yet).

## Update (Termux)
    cd ~/mastibox
    rm -rf mb_new && mkdir mb_new
    unzip -o /sdcard/Download/MastiBox_UI_v2.zip -d mb_new
    rm -rf mastibox/lib mastibox/assets/images
    cp -r mb_new/mastibox/. mastibox/
    cd mastibox
    git add -A && git commit -m "Masti Box UI v2"
    git push
    sleep 20; gh run watch
    gh run download -n MastiBox -D /sdcard/Download/MastiBox
