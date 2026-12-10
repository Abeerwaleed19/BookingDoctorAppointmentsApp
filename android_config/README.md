# android_config - ملاحظات إعداد الأندرويد

فولدر `android/` جاهز ومتظبط، ومش محتاجة تعملي `flutter create`.

| الملف | بيعمل إيه |
|---|---|
| `android/app/build.gradle.kts` | applicationId = `com.healthpal.app`، minSdk 23 على الأقل (Firebase)، وبيقرا `MAPS_API_KEY` |
| `android/gradle.properties` | حطي فيه `MAPS_API_KEY=...` وإعدادات الرامات لـ Gradle |
| `android/app/src/main/AndroidManifest.xml` | صلاحية الإنترنت + مفتاح الخريطة + اسم التطبيق HealthPal |
| `android/app/google-services.json` | **مؤقت** - بيتبدل بالحقيقي بعد `flutterfire configure` |
| `android/settings.gradle.kts` | إصدارات Gradle plugins (نفس مشروعك القديم) |

## لو غيرتي اسم الباكيج (com.healthpal.app)
غيّريه في 4 أماكن بنفس الشكل:
1. `android/app/build.gradle.kts` (namespace و applicationId)
2. مسار الفولدر `android/app/src/main/kotlin/com/healthpal/app/`
3. السطر الأول في `MainActivity.kt`
4. تسجيل التطبيق في Firebase (وبعدها `flutterfire configure` تاني)

## SHA-1 (مهم لـ Google Sign-In)
PowerShell:
```
keytool -list -v -keystore $env:USERPROFILE\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
```
خدي SHA-1 و SHA-256 وضيفيهم في Firebase Console > Project settings > تطبيق الأندرويد > Add fingerprint.
(لو `keytool` مش معروف: هو جوه فولدر jbr/bin بتاع Android Studio.)
