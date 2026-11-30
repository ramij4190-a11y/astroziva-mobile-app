# 🕉️ AstroZiva™ Official Mobile App (Flutter WebView)

This is the production-ready **Flutter Web Wrapper Mobile App** for **AstroZiva™** (Android & iOS).

It wraps your live website (`https://www.astroziva.com`) inside a high-performance native container with full hardware integration.

---

## 🌟 Key Features Included

1. **💳 UPI Payment Deep-Linking**:
   - Seamlessly opens **PhonePe**, **Google Pay**, **Paytm**, and **BHIM** via native `upi://` and `intent://` scheme handlers.
   - Fully compliant with **Android 11+ Package Visibility Queries** (declared in `AndroidManifest.xml`).
2. **✨ Sacred Vedic Splash Screen**:
   - Golden Om emblem, brand typography, and spiritual loading indicator.
3. **🔄 Native Pull-To-Refresh**:
   - Swipe down from top to refresh any page effortlessly.
4. **📶 Intelligent Offline Handling**:
   - Detects internet loss instantly and presents an elegant *"No Internet Connection - Retry"* screen instead of crashing or showing a blank error.
5. **🔙 Hardware Back-Button History**:
   - Pressing back on Android navigates previous web pages instead of accidentally closing the app. Double-tap back required to exit.
6. **💬 WhatsApp & Call Integration**:
   - Tapping Mandir Seva WhatsApp or phone support opens WhatsApp or dialer directly.
7. **📸 Camera & File Uploads**:
   - Pre-configured camera & storage permissions for devotee photo and sankalp uploads.

---

## ⚙️ Configuration File

To customize the app (e.g. change the site URL, brand colors, or WhatsApp number), open:
📁 `lib/config/app_config.dart`

```dart
class AppConfig {
  static const String initialUrl = 'https://www.astroziva.com';
  static const String appName = 'AstroZiva™';
  static const String supportWhatsApp = '+919830777277';
  static const Color primaryColor = Color(0xFFEA580C);
}
```

---

## 🚀 How to Build the App (2 Easy Methods)

### Method 1: Free Automated Cloud Build via GitHub Actions (Recommended - No Setup Needed!)
A pre-configured GitHub Actions workflow is included at `.github/workflows/build-apk.yml`.

1. Push your repository to **GitHub**.
2. Go to your repository on GitHub and click on the **Actions** tab.
3. Select **"Build AstroZiva Release APK"** and click **Run workflow**.
4. Within 3-4 minutes, download the ready-to-install **`app-release.apk`** and **`app-release.aab`** (for Google Play Store) directly from the Artifacts section!

---

### Method 2: Local Build (Using Flutter on your PC / Mac)

If you have Flutter installed on your computer:

```bash
# 1. Navigate into the app folder
cd astroziva_mobile_app

# 2. Fetch all dependencies
flutter pub get

# 3. Test on connected phone or emulator
flutter run

# 4. Build Release APK (for direct phone installation)
flutter build apk --release

# The APK will be saved at:
# build/app/outputs/flutter-apk/app-release.apk

# 5. Build Release App Bundle (for Google Play Store upload)
flutter build appbundle --release

# The AAB will be saved at:
# build/app/outputs/bundle/release/app-release.aab
```

---

## 📦 Directory Structure

```text
astroziva_mobile_app/
├── lib/
│   ├── config/
│   │   └── app_config.dart        <-- Website URL, colors, brand settings
│   ├── screens/
│   │   ├── splash_screen.dart     <-- Sacred Vedic splash screen
│   │   ├── webview_screen.dart    <-- Main webview with UPI deep linking
│   │   └── offline_screen.dart    <-- Offline "No Internet" screen
│   └── main.dart                  <-- App entry point & theme
├── android/                       <-- Native Android project & permissions
├── ios/                           <-- Native iOS project & deep linking schemes
└── pubspec.yaml                   <-- Flutter package dependencies
```
