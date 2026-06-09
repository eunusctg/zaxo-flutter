# 🖥️ Build ZAXO Android APK with VS Code (No Android Studio)

Complete guide to build the ZAXO Flutter app from Windows using **VS Code only** — no Android Studio needed!

---

## 📦 Step 1: Install VS Code Extensions

Open VS Code and install these extensions (`Ctrl+Shift+X`):

1. **Flutter** (by Dart Code) — adds Flutter support, debugging, hot reload
2. **Dart** (by Dart Code) — Dart language support (auto-installed with Flutter ext)

> That's it! Just 2 extensions. The Flutter extension handles everything.

---

## 🔧 Step 2: One-Time Setup (Open PowerShell as Admin)

### 2a. Install Flutter SDK

```powershell
# Download Flutter
cd C:\
Invoke-WebRequest -Uri "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.27.1-stable.zip" -OutFile "flutter.zip"
Expand-Archive -Path "flutter.zip" -DestinationPath "C:\"

# Add to PATH permanently
[System.Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\flutter\bin", "User")
```

**Close and reopen VS Code** after this step.

### 2b. Install Android SDK Command-Line Tools (No Android Studio!)

```powershell
# Create SDK directory
mkdir C:\Android\Sdk -Force

# Set environment variables
[System.Environment]::SetEnvironmentVariable("ANDROID_HOME", "C:\Android\Sdk", "User")
[System.Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", "C:\Android\Sdk", "User")

# Download command-line tools
cd C:\Android\Sdk
Invoke-WebRequest -Uri "https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip" -OutFile "cmdline-tools.zip"
Expand-Archive -Path "cmdline-tools.zip" -DestinationPath "C:\Android\Sdk\cmdline-tools"
Rename-Item "C:\Android\Sdk\cmdline-tools\cmdline-tools" "latest"

# Add to PATH
[System.Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\Android\Sdk\cmdline-tools\latest\bin;C:\Android\Sdk\platform-tools", "User")
```

**Close and reopen VS Code** again.

### 2c. Install Required SDK Packages

```powershell
# Open a NEW PowerShell terminal in VS Code (Ctrl+` to open terminal)

# Accept licenses (press 'y' for each)
sdkmanager --licenses

# Install required packages
sdkmanager "platform-tools"
sdkmanager "platforms;android-35"
sdkmanager "build-tools;35.0.0"

# Tell Flutter where Android SDK is
flutter config --android-sdk C:\Android\Sdk
```

### 2d. Install Java JDK 17

```powershell
# Install via winget (easiest)
winget install Microsoft.OpenJDK.17

# Or download manually from:
# https://learn.microsoft.com/en-us/java/openjdk/download
```

### 2e. Verify Setup

```powershell
flutter doctor
```

Expected output:
```
[✓] Flutter
[✓] Android toolchain
[!] Android Studio (not installed) ← THIS IS FINE! Ignore it.
[✓] VS Code
[✓] Connected device
```

The Android Studio warning is **100% normal** — you don't need it!

---

## 🚀 Step 3: Open & Build the Project

### Open Project in VS Code

1. **File → Open Folder** → Select the `zaxo-flutter` folder you cloned/downloaded
2. VS Code will automatically detect it's a Flutter project

### Clone the project (if you haven't)

```powershell
cd C:\Projects
git clone https://github.com/eunusctg/zaxo-flutter.git
```

Then in VS Code: **File → Open Folder → zaxo-flutter**

### Build APK

Open VS Code terminal (`Ctrl+`` `) and run:

```powershell
# Install dependencies
flutter pub get

# Build release APK
flutter build apk --release
```

📱 APK location: `build\app\outputs\flutter-apk\app-release.apk`

---

## ⚡ VS Code Shortcuts for Flutter

| Action | Shortcut |
|--------|----------|
| Run App (Debug) | `F5` |
| Hot Reload | `Ctrl+S` (while running) |
| Hot Restart | `Ctrl+Shift+F5` |
| Stop Debug | `Shift+F5` |
| Open Terminal | `Ctrl+`` ` |
| Command Palette | `Ctrl+Shift+P` |
| Go to File | `Ctrl+P` |

---

## 📱 Running on a Physical Android Phone

### Option A: USB Debugging (Recommended)

1. On your phone: **Settings → About Phone → Tap "Build Number" 7 times**
2. **Settings → Developer Options → Enable USB Debugging**
3. Connect phone via USB cable
4. In VS Code terminal:
   ```powershell
   # Check if phone is detected
   flutter devices

   # Run directly on your phone
   flutter run

   # Or build and install APK
   flutter build apk --release
   flutter install
   ```

### Option B: Transfer APK Manually

1. Build the APK:
   ```powershell
   flutter build apk --release
   ```
2. Find it at: `build\app\outputs\flutter-apk\app-release.apk`
3. Copy to your phone (USB, Google Drive, email, etc.)
4. Open the APK on your phone and tap **Install**

---

## 🎯 VS Code Debug Workflow

1. Connect your Android phone via USB
2. Press `F5` in VS Code — the app builds and installs on your phone
3. Make code changes → Save → App hot-reloads instantly!
4. Set breakpoints by clicking left of line numbers
5. Debug console shows logs in real-time

---

## 🔄 Day-to-Day Development

### Quick build after making changes:

```powershell
# In VS Code terminal (Ctrl+`):
flutter build apk --release
```

### Debug mode with hot reload:

```powershell
# Press F5 or run in terminal:
flutter run
```

### Clean and rebuild (if something breaks):

```powershell
flutter clean
flutter pub get
flutter build apk --release
```

---

## 🐛 Common Issues & Fixes

### "Android SDK not found"
```powershell
flutter config --android-sdk C:\Android\Sdk
flutter doctor
```

### "Java version error"
```powershell
# Check Java version
java -version
# Must be 17.x. If not:
winget install Microsoft.OpenJDK.17
```

### "Gradle build failed"
```powershell
flutter clean
flutter pub get
flutter build apk --release
```

### "No devices found" (phone not detected)
```powershell
# Install platform tools if not already
sdkmanager "platform-tools"

# Check ADB
adb devices

# Restart ADB server
adb kill-server
adb start-server
```

### VS Code Flutter extension not detecting SDK
1. `Ctrl+Shift+P` → Type "Flutter: Select SDK"
2. Choose `C:\flutter`

---

## 📁 VS Code Project Structure

```
zaxo-flutter/
├── lib/
│   ├── main.dart              ← App entry point
│   ├── app.dart               ← Root widget
│   ├── firebase_options.dart  ← Firebase config
│   ├── core/                  ← Theme, colors, utils
│   ├── data/                  ← Services & models
│   │   └── services/
│   │       ├── firebase_auth_service.dart
│   │       ├── firebase_database_service.dart
│   │       ├── fcm_service.dart
│   │       ├── r2_storage_service.dart
│   │       └── ai_chat_service.dart
│   ├── domain/                ← Entities
│   ├── di/                    ← Dependency injection
│   ├── presentation/          ← All UI
│   │   ├── blocs/             ← State management
│   │   ├── screens/           ← App screens
│   │   └── widgets/           ← Reusable components
│   └── routes/                ← Navigation
├── android/                   ← Android config
│   └── app/
│       └── google-services.json
└── pubspec.yaml               ← Dependencies
```

---

## ✅ Quick Checklist

- [ ] VS Code installed
- [ ] Flutter + Dart extensions installed
- [ ] Flutter SDK installed (`C:\flutter`)
- [ ] Android SDK installed (`C:\Android\Sdk`)
- [ ] `sdkmanager` packages installed (platform-tools, platforms;android-35, build-tools;35.0.0)
- [ ] Java JDK 17 installed
- [ ] `flutter doctor` shows ✓ for Flutter, Android toolchain, VS Code
- [ ] Project cloned and opened in VS Code
- [ ] `flutter pub get` runs successfully
- [ ] `flutter build apk --release` produces APK
- [ ] APK installed on phone 🎉
