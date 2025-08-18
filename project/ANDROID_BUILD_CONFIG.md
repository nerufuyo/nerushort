# Android Build Configuration for NeruShort

## Release Build Configuration

### Gradle Configuration (android/app/build.gradle.kts)

```kotlin
android {
    compileSdk 34
    
    defaultConfig {
        applicationId "com.nerustudio.nerushort"
        minSdk 21
        targetSdk 34
        versionCode 1
        versionName "1.0.0"
        
        // ProGuard configuration
        proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            isDebuggable = false
            signingConfig = signingConfigs.getByName("release")
            
            // Optimization flags
            ndk {
                debugSymbolLevel = "NONE"
            }
        }
        
        debug {
            isMinifyEnabled = false
            isDebuggable = true
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
        }
    }

    // Enable app bundle
    bundle {
        language {
            enableSplit = true
        }
        density {
            enableSplit = true
        }
        abi {
            enableSplit = true
        }
    }

    // Signing configuration
    signingConfigs {
        create("release") {
            keyAlias = project.findProperty("NERUSHORT_KEY_ALIAS") as String? ?: System.getenv("NERUSHORT_KEY_ALIAS")
            keyPassword = project.findProperty("NERUSHORT_KEY_PASSWORD") as String? ?: System.getenv("NERUSHORT_KEY_PASSWORD")
            storeFile = file(project.findProperty("NERUSHORT_STORE_FILE") as String? ?: System.getenv("NERUSHORT_STORE_FILE") ?: "keystore/nerushort-release.keystore")
            storePassword = project.findProperty("NERUSHORT_STORE_PASSWORD") as String? ?: System.getenv("NERUSHORT_STORE_PASSWORD")
        }
    }
}

dependencies {
    // Firebase
    implementation(platform("com.google.firebase:firebase-bom:32.7.0"))
    implementation("com.google.firebase:firebase-analytics-ktx")
    implementation("com.google.firebase:firebase-crashlytics-ktx")
    implementation("com.google.firebase:firebase-performance-ktx")
    
    // AdMob
    implementation("com.google.android.gms:play-services-ads:22.6.0")
}

// Apply Firebase plugins
apply(plugin = "com.google.gms.google-services")
apply(plugin = "com.google.firebase.crashlytics")
apply(plugin = "com.google.firebase.firebase-perf")
```

### ProGuard Rules (android/app/proguard-rules.pro)

```proguard
# Flutter specific rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Firebase rules
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Supabase rules
-keep class io.supabase.** { *; }

# Video processing rules
-keep class com.arthenica.ffmpegkit.** { *; }

# AdMob rules
-keep class com.google.android.gms.ads.** { *; }

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep enums
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Remove logging in release
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int i(...);
    public static int w(...);
    public static int d(...);
    public static int e(...);
}
```

### Key Store Generation

```bash
# Generate release keystore
keytool -genkey -v -keystore nerushort-release.keystore -alias nerushort-key -keyalg RSA -keysize 2048 -validity 10000

# Keystore information
Keystore: nerushort-release.keystore
Alias: nerushort-key
Key Algorithm: RSA
Key Size: 2048 bits
Validity: 10000 days
```

### Environment Variables for CI/CD

```bash
NERUSHORT_KEY_ALIAS=nerushort-key
NERUSHORT_KEY_PASSWORD=your-key-password
NERUSHORT_STORE_FILE=keystore/nerushort-release.keystore
NERUSHORT_STORE_PASSWORD=your-store-password
```

### Gradle Properties (android/gradle.properties)

```properties
# Release optimization
android.useAndroidX=true
android.enableJetifier=true
org.gradle.jvmargs=-Xmx4096m -XX:MaxPermSize=512m -XX:+HeapDumpOnOutOfMemoryError -Dfile.encoding=UTF-8
org.gradle.parallel=true
org.gradle.configureondemand=true
org.gradle.daemon=true
org.gradle.caching=true

# Build optimization
android.enableR8=true
android.enableR8.fullMode=true
android.enableDexingArtifactTransform=false

# Flutter build optimization
flutter.compilationTraceFilename=app_compile_trace.txt
```

## Build Commands

### Development Build
```bash
flutter build apk --debug --flavor development
flutter build appbundle --debug --flavor development
```

### Release Build
```bash
flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols
```

### Optimization Flags
- `--obfuscate`: Enable code obfuscation
- `--split-debug-info`: Separate debug information for smaller APK
- `--tree-shake-icons`: Remove unused icons
- `--shrink`: Enable resource shrinking

## App Signing Configuration

### Upload Key Configuration
- Store the upload key securely
- Use different keys for development and production
- Keep backup of signing keys
- Configure automatic signing in CI/CD

### Play App Signing
- Enable Google Play App Signing
- Upload signing key to Play Console
- Download upload certificate
- Configure build to use upload key

## Security Considerations

### Code Obfuscation
- Enable R8 obfuscation for release builds
- Configure ProGuard rules for third-party libraries
- Remove debug symbols from release builds

### Network Security
- Enable certificate pinning for production
- Use HTTPS for all network requests
- Implement proper SSL/TLS configuration

### Data Protection
- Encrypt sensitive local data
- Use Android Keystore for key management
- Implement proper session management

## Performance Optimization

### Build Performance
- Enable Gradle daemon and parallel builds
- Use R8 for better optimization
- Configure proper JVM heap size

### Runtime Performance
- Enable app bundle for smaller downloads
- Implement lazy loading where possible
- Optimize image and asset sizes

## Testing Configuration

### Debug Build Testing
```bash
flutter test
flutter drive --target=test_driver/app.dart
```

### Release Build Testing
```bash
flutter build apk --release
adb install build/app/outputs/flutter-apk/app-release.apk
```

## Deployment Checklist

- [ ] App signing configured
- [ ] ProGuard rules tested
- [ ] Release build tested
- [ ] App bundle generated
- [ ] Upload key secured
- [ ] Version code incremented
- [ ] Crash reporting configured
- [ ] Analytics configured
