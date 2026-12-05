# Memzy – user app (UI v1.3, "Neon Pop")
Funny video memes + WhatsApp stickers. Developed by Israr.
Package: com.israr.memzy  (admin app later: com.israr.memzy.admin)

Update (Termux):
    cd ~/mastibox/mastibox
    unzip -o /sdcard/Download/Memzy_UI_v1_3.zip
    git add -A && git commit -m "Rename to Memzy"
    git push
    sleep 20; gh run watch
    rm -rf /sdcard/Download/Memzy
    gh run download $(gh run list -L 1 --json databaseId -q '.[0].databaseId') -n Memzy -D /sdcard/Download/Memzy
