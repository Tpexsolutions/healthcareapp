# Tpex Healthcare - Play Store Release Guide

## Quick Start

Run the helper script to build and release:
```bash
release_playstore.bat
```

## Manual Steps (if needed)

### 1. Generate Upload Keystore (One-time)

If you don't have a keystore, generate one:

```bash
cd android
keytool -genkey -v -keystore %USERPROFILE%\upload-keystore.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
```

You will be prompted for:
- Keystore password
- Key password
- Organization details

**⚠️ CRITICAL: Back up your keystore!** If you lose it, you cannot update your app on Play Store.

### 2. Create key.properties

Create `android/key.properties` (already .gitignored):

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=C:/Users/YOUR_USERNAME/upload-keystore.jks
```

Replace with your actual values.

### 3. Build Release AAB

```bash
flutter clean
flutter pub get
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### 4. Upload to Play Store

1. Go to [Google Play Console](https://play.google.com/console)
2. Create a new app or select existing
3. Navigate to **Production** → **Create new release**
4. Upload the `.aab` file
5. Fill in release notes
6. Submit for review

## App Configuration Summary

| Setting | Value |
|---------|-------|
| Application ID | `com.tpex.healthcare` |
| Version | `1.0.0+2` |
| Min SDK | Flutter default (21) |
| Target SDK | Flutter default |
| Compile SDK | Flutter default |

## What's Been Configured

✅ Release signing configuration in `android/app/build.gradle.kts`
✅ ProGuard rules for code shrinking
✅ Application ID changed from `com.example.tpex_healthcare` to `com.tpex.healthcare`
✅ `key.properties` template and example file
✅ Build helper script

## Troubleshooting

### Build fails with "Keystore file not found"
- Verify `storeFile` path in `key.properties` is correct
- Use forward slashes or escaped backslashes in the path
- Ensure the keystore file exists

### Flutter build fails
```bash
flutter doctor -v  # Check for issues
flutter clean      # Clean and retry
flutter pub get
```

### Keytool not found
Ensure Java/JDK is installed and in PATH:
```bash
java -version
keytool -help
```

## Security Notes

- Never commit `key.properties` or `.jks` files
- Store keystore backups securely (password manager, encrypted drive)
- Use Google Play App Signing for additional security (recommended in Play Console)

## Resources

- [Flutter Android Release Docs](https://docs.flutter.dev/deployment/android)
- [Google Play Console Help](https://support.google.com/googleplay/android-developer)
