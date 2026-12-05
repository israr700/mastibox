# Memzy – user app v2.0 (com.israr.memzy)
Live memes from Firebase (memzy-5b3b3) + Cloudinary. English app for every country.
Phone + password sign up (no SMS), likes/views/shares, real-time notifications,
support chat + bug reports, admin can close the app or block users,
Sound stickers (clips for WhatsApp sound stickers), real "Add to WhatsApp" sticker packs.
Developed by Israr.

Update (Termux):
    cd ~/mastibox/mastibox
    unzip -o /sdcard/Download/Memzy_v2.zip
    git add -A && git commit -m "Memzy v2.0 – Firebase"
    git push
    sleep 20; gh run watch
    rm -rf /sdcard/Download/Memzy
    gh run download $(gh run list -L 1 --json databaseId -q '.[0].databaseId') -n Memzy -D /sdcard/Download/Memzy

firestore.rules = the rules to paste in Firebase → Firestore → Rules.
