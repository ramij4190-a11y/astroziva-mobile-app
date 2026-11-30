import os
import re

def main():
    print("=== [1/4] Configuring android/app/build.gradle ===")
    gradle_path = os.path.join('android', 'app', 'build.gradle')
    if os.path.exists(gradle_path):
        with open(gradle_path, 'r', encoding='utf-8') as f:
            c = f.read()

        # Update SDK versions to Android 14 (API 34)
        c = re.sub(r'compileSdk(Version)?\s*=?\s*flutter\.compileSdkVersion', 'compileSdkVersion 34', c)
        c = re.sub(r'minSdk(Version)?\s*=?\s*flutter\.minSdkVersion', 'minSdkVersion 21', c)
        c = re.sub(r'targetSdk(Version)?\s*=?\s*flutter\.targetSdkVersion', 'targetSdkVersion 34', c)

        if 'targetSdkVersion 34' not in c:
            c = c.replace('targetSdkVersion flutter.targetSdkVersion', 'targetSdkVersion 34')
        if 'compileSdkVersion 34' not in c:
            c = c.replace('compileSdkVersion flutter.compileSdkVersion', 'compileSdkVersion 34')

        # Update Java to 17
        c = c.replace('JavaVersion.VERSION_1_8', 'JavaVersion.VERSION_17')
        c = c.replace("jvmTarget = '1.8'", "jvmTarget = '17'")

        # Add signingConfigs if not present
        signing_block = """    signingConfigs {
        release {
            storeFile file('astroziva-release.jks')
            storePassword 'astroziva2026'
            keyAlias 'astroziva'
            keyPassword 'astroziva2026'
        }
    }
"""
        if 'signingConfigs {' not in c:
            c = c.replace('buildTypes {', signing_block + '    buildTypes {')

        c = c.replace('signingConfig signingConfigs.debug', 'signingConfig signingConfigs.release')

        with open(gradle_path, 'w', encoding='utf-8') as f:
            f.write(c)
        print("Successfully updated android/app/build.gradle for Release with TargetSdk 34.")

    print("\n=== [2/4] Configuring AndroidManifest.xml & App Name ===")
    manifest_path = os.path.join('android', 'app', 'src', 'main', 'AndroidManifest.xml')
    if os.path.exists(manifest_path):
        manifest_content = """<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.astroziva.app">

    <!-- Permissions for Network, Media & Notifications -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32"/>
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>
    <uses-permission android:name="android.permission.VIBRATE"/>

    <!-- Android 11+ Package Visibility Queries for UPI Apps & Deep-Linking -->
    <queries>
        <intent>
            <action android:name="android.intent.action.VIEW" />
            <data android:scheme="upi" />
        </intent>
        <package android:name="com.google.android.apps.nbu.paisa.user" />
        <package android:name="com.phonepe.app" />
        <package android:name="net.one97.paytm" />
        <package android:name="in.org.npci.upiapp" />
        <package android:name="com.whatsapp" />
        <package android:name="com.whatsapp.w4b" />
        <intent>
            <action android:name="android.intent.action.VIEW" />
            <data android:scheme="https" />
        </intent>
        <intent>
            <action android:name="android.intent.action.DIAL" />
            <data android:scheme="tel" />
        </intent>
    </queries>

    <application
        android:label="AstroZiva"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:usesCleartextTraffic="true"
        android:hardwareAccelerated="true">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">

            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>

            <!-- Deep linking intent filter for astroziva.com -->
            <intent-filter android:autoVerify="true">
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="https" android:host="www.astroziva.com" />
                <data android:scheme="https" android:host="astroziva.com" />
            </intent-filter>
        </activity>

        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>
</manifest>"""
        with open(manifest_path, 'w', encoding='utf-8') as f:
            f.write(manifest_content)
        print("Successfully updated AndroidManifest.xml with AstroZiva brand and UPI queries.")

    # Configure strings.xml
    values_dir = os.path.join('android', 'app', 'src', 'main', 'res', 'values')
    os.makedirs(values_dir, exist_ok=True)
    strings_path = os.path.join(values_dir, 'strings.xml')
    with open(strings_path, 'w', encoding='utf-8') as f:
        f.write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <string name="app_name">AstroZiva</string>\n</resources>\n')
    print("Successfully created strings.xml.")

    print("\n=== [3/4] Generating App Launcher Icons ===")
    try:
        from PIL import Image

        candidates = [
            os.path.join('assets', 'images', 'favicon.ico'),
            os.path.join('assets', 'images', 'app_logo.png'),
            os.path.join('assets', 'images', 'logo.png')
        ]
        source_img = None
        for c in candidates:
            if os.path.exists(c):
                try:
                    im = Image.open(c)
                    im.verify()
                    source_img = c
                    print(f"Selected valid image candidate: {c}")
                    break
                except Exception as e:
                    print(f"Candidate {c} verify error: {e}")

        if not source_img and os.path.exists(os.path.join('assets', 'images', 'app_logo.png')):
            source_img = os.path.join('assets', 'images', 'app_logo.png')

        if source_img:
            print(f"Generating mipmap icons from: {source_img}")
            im = Image.open(source_img)
            if im.mode != 'RGBA':
                im = im.convert('RGBA')

            w, h = im.size
            max_dim = max(w, h)
            square_im = Image.new('RGBA', (max_dim, max_dim), (255, 255, 255, 0))
            offset = ((max_dim - w) // 2, (max_dim - h) // 2)
            square_im.paste(im, offset)

            mipmap_sizes = {
                'mipmap-mdpi': 48,
                'mipmap-hdpi': 72,
                'mipmap-xhdpi': 96,
                'mipmap-xxhdpi': 144,
                'mipmap-xxxhdpi': 192,
            }

            for folder, size in mipmap_sizes.items():
                res_dir = os.path.join('android', 'app', 'src', 'main', 'res', folder)
                os.makedirs(res_dir, exist_ok=True)
                icon = square_im.resize((size, size), Image.Resampling.LANCZOS)
                target_path = os.path.join(res_dir, 'ic_launcher.png')
                icon.save(target_path, 'PNG')
                print(f"Saved {target_path} ({size}x{size})")
            print("All app launcher icons generated successfully!")
        else:
            print("No source image found; skipping icon generation.")
    except ImportError:
        print("Pillow not installed; skipping icon generation.")
    except Exception as e:
        print(f"Icon generation exception: {e}")

    print("\n=== [4/4] Setup complete! ===")

if __name__ == '__main__':
    main()
