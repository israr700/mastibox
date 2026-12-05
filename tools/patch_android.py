import re, os, shutil, glob
A = 'android/app/src/main/AndroidManifest.xml'
m = open(A).read()
m = re.sub(r'android:label="[^"]*"', 'android:label="Masti Box"', m)
perms = ['INTERNET']
add = ''.join(f'    <uses-permission android:name="android.permission.{p}"/>\n' for p in perms if p not in m)
m = m.replace('<application', add + '    <application', 1)
# apps Masti Box opens: WhatsApp / browser, SMS, phone
q = ('        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>\n'
     '        <intent><action android:name="android.intent.action.SENDTO"/><data android:scheme="sms"/></intent>\n'
     '        <intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>\n'
     '        <package android:name="com.whatsapp"/>\n        <package android:name="com.whatsapp.w4b"/>\n')
if '<queries>' in m:
    m = m.replace('<queries>', '<queries>\n' + q, 1)
else:
    m = m.replace('</manifest>', '    <queries>\n' + q + '    </queries>\n</manifest>', 1)
open(A, 'w').write(m)

for g in glob.glob('android/app/build.gradle*'):
    s = open(g).read()
    s = re.sub(r'minSdk\s*=\s*[^\n]+', 'minSdk = 23', s)
    s = re.sub(r'minSdkVersion\s+[^\n]+', 'minSdkVersion 23', s)
    if 'lint' not in s:
        s = s.replace('android {', 'android {\n    lint { checkReleaseBuilds = false; abortOnError = false }', 1) if g.endswith('.kts') \
            else s.replace('android {', 'android {\n    lintOptions { checkReleaseBuilds false; abortOnError false }', 1)
    open(g, 'w').write(s)

for d in glob.glob('tools/icon/mipmap-*'):
    dst = 'android/app/src/main/res/' + os.path.basename(d)
    os.makedirs(dst, exist_ok=True)
    for f in os.listdir(d):
        shutil.copy(d + '/' + f, dst + '/' + f)
os.makedirs('android/app/src/main/res/mipmap-anydpi-v26', exist_ok=True)
open('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml', 'w').write(
    '<?xml version="1.0" encoding="utf-8"?>\n<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '  <background android:drawable="@mipmap/ic_launcher_background"/>\n  <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n</adaptive-icon>\n')

os.makedirs('android/app/src/main/res/values', exist_ok=True)
open('android/app/src/main/res/values/colors.xml', 'w').write(
    '<?xml version="1.0" encoding="utf-8"?>\n<resources><color name="mb_bg">#0D0E12</color></resources>\n')
for f in glob.glob('android/app/src/main/res/drawable*/launch_background.xml'):
    open(f, 'w').write('<?xml version="1.0" encoding="utf-8"?>\n<layer-list xmlns:android="http://schemas.android.com/apk/res/android">\n'
                       '  <item android:drawable="@color/mb_bg"/>\n</layer-list>\n')
print('patched')
