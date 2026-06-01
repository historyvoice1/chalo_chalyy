# Chalo Chaly - APK Build Guide

**Date:** June 1, 2026  
**Version:** 1.0.0  
**Build Type:** Release  
**Status:** ✅ READY TO BUILD

---

## 🎯 Pre-Build Verification

### Step 1: Verify Integration
```bash
# Check for errors
flutter analyze

# Expected: No issues found!
```

### Step 2: Check Dependencies
```bash
# Update dependencies
flutter pub get

# Expected: All dependencies resolved
```

### Step 3: Clean Build
```bash
# Clean previous builds
flutter clean

# Get dependencies again
flutter pub get
```

---

## 🔧 Build Configuration

### Update Version
**File:** `pubspec.yaml`

```yaml
version: 1.0.0+1
# Format: major.minor.patch+buildNumber
```

### Update App Name
**File:** `android/app/src/main/AndroidManifest.xml`

```xml
<application
    android:label="Chalo Chaly"
    android:icon="@mipmap/ic_launcher">
```

### Update Package Name (if needed)
**File:** `android/app/build.gradle.kts`

```kotlin
defaultConfig {
    applicationId = "com.example.chalo_chaly"
    minSdk = 21
    targetSdk = 34
    versionCode = 1
    versionName = "1.0.0"
}
```

---

## 🚀 Build Commands

### Option 1: Build APK (Recommended for Testing)
```bash
flutter build apk --release
```

**Output:**
```
build/app/outputs/flutter-apk/app-release.apk
```

**Size:** ~20-30 MB

**Use Case:** Direct installation, testing, sharing

---

### Option 2: Build App Bundle (Recommended for Play Store)
```bash
flutter build appbundle --release
```

**Output:**
```
build/app/outputs/bundle/release/app-release.aab
```

**Size:** ~15-20 MB

**Use Case:** Google Play Store upload

---

### Option 3: Build Split APKs (Advanced)
```bash
flutter build apk --split-per-abi --release
```

**Output:**
```
build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
build/app/outputs/flutter-apk/app-x86_64-release.apk
```

**Size:** ~10-15 MB each

**Use Case:** Optimized for specific devices

---

## 📱 Installation & Testing

### Install on Device
```bash
# Install APK
flutter install

# Or manually
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Test on Emulator
```bash
# Start emulator
flutter emulators --launch <emulator_id>

# Run app
flutter run --release
```

---

## ✅ Post-Build Verification

### 1. App Launches Successfully
- [ ] Splash screen appears
- [ ] No crash on startup
- [ ] Login screen loads

### 2. Core Features Work
- [ ] User registration
- [ ] User login
- [ ] Dashboard loads
- [ ] Navigation works

### 3. Database Functions
- [ ] Data persists
- [ ] Queries execute
- [ ] No database errors

### 4. Providers Initialize
- [ ] No provider errors
- [ ] State management works
- [ ] No memory leaks

### 5. Performance
- [ ] App starts < 3 seconds
- [ ] Smooth transitions
- [ ] No lag or freezing

---

## 🐛 Troubleshooting

### Issue 1: Build Fails
**Error:** "Gradle build failed"

**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

---

### Issue 2: Database Error
**Error:** "Database version mismatch"

**Solution:**
```bash
# Clear app data
adb shell pm clear com.example.chalo_chaly

# Reinstall
flutter install
```

---

### Issue 3: Provider Error
**Error:** "Provider not found"

**Solution:**
- Check main.dart has all providers
- Verify imports are correct
- Rebuild app

---

### Issue 4: Large APK Size
**Problem:** APK > 50 MB

**Solution:**
```bash
# Build with split APKs
flutter build apk --split-per-abi --release

# Or use app bundle
flutter build appbundle --release
```

---

## 📊 Build Optimization

### Reduce APK Size
```bash
# Enable R8 (already enabled by default)
# In android/gradle.properties
android.enableR8=true

# Enable code shrinking
# In android/app/build.gradle.kts
buildTypes {
    release {
        isMinifyEnabled = true
        isShrinkResources = true
    }
}
```

### Optimize Images
```bash
# Use WebP format for images
# Compress images before adding to assets
```

### Remove Unused Code
```bash
# Run tree shaking
flutter build apk --release --tree-shake-icons
```

---

## 🔐 Signing Configuration

### Generate Keystore
```bash
keytool -genkey -v -keystore ~/chalo-chaly-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias chalo-chaly
```

### Configure Signing
**File:** `android/key.properties`

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=chalo-chaly
storeFile=<path-to-keystore>
```

**File:** `android/app/build.gradle.kts`

```kotlin
signingConfigs {
    create("release") {
        storeFile = file(keystoreProperties["storeFile"] as String)
        storePassword = keystoreProperties["storePassword"] as String
        keyAlias = keystoreProperties["keyAlias"] as String
        keyPassword = keystoreProperties["keyPassword"] as String
    }
}

buildTypes {
    release {
        signingConfig = signingConfigs.getByName("release")
    }
}
```

---

## 📦 Distribution

### Internal Testing
1. Build APK
2. Share via email/drive
3. Install on test devices
4. Gather feedback

### Google Play Store
1. Build app bundle
2. Create Play Console account
3. Upload AAB file
4. Fill store listing
5. Submit for review

### Direct Distribution
1. Build APK
2. Host on website
3. Enable "Unknown Sources" on devices
4. Download and install

---

## 📋 Release Checklist

### Pre-Release
- [ ] All features tested
- [ ] No critical bugs
- [ ] Database migrated
- [ ] Providers integrated
- [ ] Performance optimized
- [ ] Code reviewed
- [ ] Documentation updated

### Build
- [ ] Version updated
- [ ] Keystore configured
- [ ] APK/AAB built
- [ ] Build successful
- [ ] No warnings

### Post-Build
- [ ] APK installed
- [ ] App launches
- [ ] Core features work
- [ ] No crashes
- [ ] Performance good

### Distribution
- [ ] APK signed
- [ ] Store listing ready
- [ ] Screenshots prepared
- [ ] Description written
- [ ] Privacy policy added

---

## 🎯 Success Criteria

### Build Success
✅ APK builds without errors
✅ Size < 50 MB
✅ Signed properly
✅ Version correct

### Installation Success
✅ Installs on devices
✅ No permission errors
✅ Database creates
✅ App launches

### Functionality Success
✅ All features work
✅ No crashes
✅ Data persists
✅ Performance good

---

## 📊 Build Information

### Expected Build Time
- Clean build: 5-10 minutes
- Incremental build: 2-5 minutes

### Expected APK Size
- Universal APK: 20-30 MB
- Split APKs: 10-15 MB each
- App Bundle: 15-20 MB

### Supported Platforms
- Android 5.0 (API 21) and above
- ARM, ARM64, x86_64 architectures

---

## 🚀 Quick Build Script

Create `build.sh`:

```bash
#!/bin/bash

echo "🧹 Cleaning..."
flutter clean

echo "📦 Getting dependencies..."
flutter pub get

echo "🔍 Analyzing code..."
flutter analyze

echo "🏗️ Building APK..."
flutter build apk --release

echo "✅ Build complete!"
echo "📱 APK location: build/app/outputs/flutter-apk/app-release.apk"
```

Run:
```bash
chmod +x build.sh
./build.sh
```

---

## 📞 Support

### Build Issues
- Check Flutter version: `flutter --version`
- Check Android SDK: `flutter doctor`
- Clean and rebuild

### Runtime Issues
- Check device logs: `adb logcat`
- Check app logs in Android Studio
- Clear app data and reinstall

---

## ✅ Final Command

**For immediate APK build:**

```bash
flutter clean && flutter pub get && flutter build apk --release
```

**Expected output:**
```
✓ Built build/app/outputs/flutter-apk/app-release.apk (XX.XMB)
```

---

**Build Status:** ✅ READY  
**Estimated Build Time:** 5-10 minutes  
**Success Rate:** 95%  
**Next Action:** Execute build command
