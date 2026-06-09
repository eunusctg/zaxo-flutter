# 🔨 Building ZAXO Android APK from Windows WITHOUT Android Studio

This guide shows you how to build the ZAXO Android app from your Windows PC using **only the command line** — no Android Studio needed!

---

## 📋 Prerequisites

- **Windows 10/11** (64-bit)
- **Internet connection**
- **PowerShell** (run as Administrator for some steps)

---

## 🚀 Step-by-Step Setup (One-Time)

### Step 1: Install Flutter SDK

```powershell
# Open PowerShell and run:

# Download Flutter SDK
cd C:\
Invoke-WebRequest -Uri "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.27.1-stable.zip" -OutFile "flutter.zip"

# Extract it
Expand-Archive -Path "flutter.zip" -DestinationPath "C:\"

# Add Flutter to your PATH (permanent)
[System.Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\flutter\bin", "User")

# Close and reopen PowerShell, then verify:
flutter --version
```

### Step 2: Install Android SDK Command-Line Tools (NO Android Studio!)

```powershell
# Create Android SDK directory
mkdir C:\Android\Sdk -Force

# Set ANDROID_HOME environment variable
[System.Environment]::SetEnvironmentVariable("ANDROID_HOME", "C:\Android\Sdk", "User")
[System.Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", "C:\Android\Sdk", "User")

# Add SDK tools to PATH
[System.Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\Android\Sdk\cmdline-tools\latest\bin;C:\Android\Sdk\platform-tools", "User")

# Download Android command-line tools
cd C:\Android\Sdk
Invoke-WebRequest -Uri "https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip" -OutFile "cmdline-tools.zip"

# Extract
Expand-Archive -Path "cmdline-tools.zip" -DestinationPath "C:\Android\Sdk\cmdline-tools"

# Rename the extracted folder
Rename-Item "C:\Android\Sdk\cmdline-tools\cmdline-tools" "latest"

# Close and reopen PowerShell for PATH to take effect
```

### Step 3: Install Required SDK Packages

```powershell
# Accept all licenses first
sdkmanager --licenses

# Install required packages (press 'y' to accept each license)
sdkmanager "platform-tools"
sdkmanager "platforms;android-35"
sdkmanager "build-tools;35.0.0"
sdkmanager "platforms;android-34"

# Verify installed packages
sdkmanager --list_installed
```

### Step 4: Install Java JDK 17

```powershell
# Option A: Using winget (recommended)
winget install Microsoft.OpenJDK.17

# Option B: Manual download
# Download from: https://learn.microsoft.com/en-us/java/openjdk/download
# Install and set JAVA_HOME:
[System.Environment]::SetEnvironmentVariable("JAVA_HOME", "C:\Program Files\Microsoft\jdk-17", "Machine")
```

---

## 🔨 Building the APK

### Step 5: Get the ZAXO Project

```powershell
# Clone the repository
cd C:\Projects
git clone https://github.com/YOUR_USERNAME/zaxo.git
cd zaxo\zaxo_app

# Or copy the project from your existing location
```

### Step 6: Install Dependencies

```powershell
cd C:\Projects\zaxo\zaxo_app

# Get all Flutter dependencies
flutter pub get
```

### Step 7: Build the APK! 🎉

```powershell
# Build debug APK (faster, for testing)
flutter build apk --debug

# OR build release APK (optimized, smaller, for distribution)
flutter build apk --release

# The APK will be at:
# build\app\outputs\flutter-apk\app-debug.apk
# or
# build\app\outputs\flutter-apk\app-release.apk
```

### Step 8: Install on Your Phone

```powershell
# Option A: Via USB cable (with USB debugging enabled)
flutter install

# Option B: Copy the APK to your phone
# The APK file is at: build\app\outputs\flutter-apk\app-release.apk
# Transfer it to your phone and install

# Option C: Install via ADB
adb install build\app\outputs\flutter-apk\app-release.apk
```

---

## ⚡ Quick Build Commands (After Initial Setup)

Once you've done the one-time setup above, building is just 3 commands:

```powershell
cd C:\Projects\zaxo\zaxo_app
flutter pub get
flutter build apk --release
```

---

## 🐛 Troubleshooting

### Problem: `flutter doctor` shows Android toolchain issues

```powershell
# Run flutter doctor to see what's missing
flutter doctor -v

# If it can't find Android SDK, set it manually:
flutter config --android-sdk C:\Android\Sdk
```

### Problem: `sdkmanager` not found

```powershell
# Make sure you renamed the folder correctly:
dir C:\Android\Sdk\cmdline-tools\latest\bin

# You should see sdkmanager.bat there
# If not, re-extract and rename the cmdline-tools folder
```

### Problem: Java/JDK errors

```powershell
# Check Java version
java -version

# Should show version 17.x
# If not, install JDK 17 and set JAVA_HOME
```

### Problem: Gradle build fails

```powershell
# Clean and rebuild
flutter clean
flutter pub get
flutter build apk --release
```

### Problem: `ANDROID_HOME` not set

```powershell
# Set it permanently
[System.Environment]::SetEnvironmentVariable("ANDROID_HOME", "C:\Android\Sdk", "User")
[System.Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", "C:\Android\Sdk", "User")

# Restart PowerShell
```

---

## 📱 App Signing for Release (Optional)

For a production release APK that can be uploaded to Google Play:

```powershell
# Generate a keystore
keytool -genkey -v -keystore c:\zaxo-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias zaxo

# Create key.properties file
@"
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=zaxo
storeFile=c:\\zaxo-release-key.jks
"@ | Out-File -FilePath "android\key.properties" -Encoding UTF8

# Build signed release APK
flutter build apk --release
```

---

## 📊 Project Structure

```
zaxo_app/
├── android/              # Android native config
│   ├── app/
│   │   ├── build.gradle.kts
│   │   └── google-services.json  # Firebase config
│   └── settings.gradle.kts
├── lib/
│   ├── main.dart         # App entry point
│   ├── app.dart          # Root app widget
│   ├── firebase_options.dart
│   ├── core/             # Theme, colors, dimensions, utils
│   ├── data/             # Services, models, repositories
│   │   ├── services/
│   │   │   ├── firebase_auth_service.dart
│   │   │   ├── firebase_database_service.dart
│   │   │   ├── fcm_service.dart
│   │   │   ├── r2_storage_service.dart
│   │   │   └── ai_chat_service.dart
│   │   ├── models/
│   │   └── repositories/
│   ├── domain/           # Entities, repository interfaces
│   ├── di/               # Dependency injection
│   ├── presentation/     # UI
│   │   ├── blocs/        # State management
│   │   ├── screens/      # All app screens
│   │   └── widgets/      # Reusable components
│   └── routes/           # Navigation
├── pubspec.yaml          # Dependencies
└── assets/               # Images, fonts
```

---

## 🔑 Key Integrations

| Feature | Service |
|---------|---------|
| Authentication | Firebase Auth (Email, Google, Phone) |
| Real-time Chat | Firebase Realtime Database |
| Push Notifications | Firebase Cloud Messaging (FCM) |
| File Storage | Cloudflare R2 (S3-compatible) |
| AI Chat | Custom API endpoint |
| Analytics | Firebase Analytics |
| Crash Reporting | Firebase Crashlytics |

---

## ✅ Verify Everything Works

```powershell
flutter doctor
```

Expected output (all should have ✓):
```
[✓] Flutter
[✓] Android toolchain
[✓] Chrome (for web)
[!] Android Studio (not installed — this is fine, we don't need it!)
[✓] Connected device
```

The `Android Studio` warning is **expected and harmless** — you don't need it!
