import re, os, shutil, glob
A = 'android/app/src/main/AndroidManifest.xml'
m = open(A).read()
m = re.sub(r'android:label="[^"]*"', 'android:label="Memzy"', m)
perms = ['INTERNET', 'POST_NOTIFICATIONS']
add = ''.join(f'    <uses-permission android:name="android.permission.{p}"/>\n' for p in perms if p not in m)
add += '    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="29"/>\n'
m = m.replace('<application', add + '    <application android:requestLegacyExternalStorage="true"', 1)
# WhatsApp sticker provider + file sharing provider
prov = ('        <provider android:name=".StickerContentProvider" android:authorities="${applicationId}.stickercontentprovider"\n'
        '            android:enabled="true" android:exported="true" android:readPermission="com.whatsapp.sticker.READ"/>\n'
        '        <provider android:name="androidx.core.content.FileProvider" android:authorities="${applicationId}.memzy.files"\n'
        '            android:exported="false" android:grantUriPermissions="true">\n'
        '            <meta-data android:name="android.support.FILE_PROVIDER_PATHS" android:resource="@xml/memzy_paths"/>\n'
        '        </provider>\n')
m = m.replace('</application>', prov + '    </application>', 1)
# apps Memzy opens: WhatsApp / browser, SMS, phone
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
    if 'androidx.core:core' not in s:
        s += '\ndependencies {\n    implementation("androidx.core:core:1.13.1")\n}\n' if g.endswith('.kts') \
            else '\ndependencies {\n    implementation "androidx.core:core:1.13.1"\n}\n'
    if 'lint' not in s:
        s = s.replace('android {', 'android {\n    lint { checkReleaseBuilds = false; abortOnError = false }', 1) if g.endswith('.kts') \
            else s.replace('android {', 'android {\n    lintOptions { checkReleaseBuilds false; abortOnError false }', 1)
    open(g, 'w').write(s)

# native code (WhatsApp share, sticker packs, notifications)
kdir = 'android/app/src/main/kotlin/com/israr/memzy'
os.makedirs(kdir, exist_ok=True)
for f in glob.glob('android/app/src/main/kotlin/**/MainActivity.*', recursive=True) + glob.glob('android/app/src/main/java/**/MainActivity.*', recursive=True):
    os.remove(f)
shutil.copy('tools/android/MainActivity.kt', kdir + '/MainActivity.kt')
shutil.copy('tools/android/StickerContentProvider.kt', kdir + '/StickerContentProvider.kt')
os.makedirs('android/app/src/main/res/xml', exist_ok=True)
shutil.copy('tools/android/memzy_paths.xml', 'android/app/src/main/res/xml/memzy_paths.xml')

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


# compile every plugin against Android 36 (avoids "compileSdk 36 required" errors)
FIX_KTS = """

// Memzy: compile every plugin against Android 36
subprojects {
    val memzyFix: Project.() -> Unit = {
        val ext = extensions.findByName("android")
        if (ext != null) {
            try {
                ext.javaClass.getMethod("compileSdkVersion", Int::class.javaPrimitiveType).invoke(ext, 36)
            } catch (e: Exception) {
                println("compileSdk fix skipped for " + name + ": " + e)
            }
        }
    }
    if (state.executed) memzyFix() else afterEvaluate { memzyFix() }
}
"""
FIX_GROOVY = """

// Memzy: compile every plugin against Android 36
subprojects {
    def memzyFix = { p -> if (p.extensions.findByName("android") != null) { p.android.compileSdkVersion 36 } }
    if (project.state.executed) { memzyFix(project) } else { project.afterEvaluate { memzyFix(it) } }
}
"""
for g in ['android/build.gradle.kts', 'android/build.gradle']:
    if os.path.exists(g):
        s2 = open(g).read()
        if 'Memzy: compile every plugin' not in s2:
            s2 += FIX_KTS if g.endswith('.kts') else FIX_GROOVY
            open(g, 'w').write(s2)
print('patched')
