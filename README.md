# Home Gym – جيم البيت

تطبيق أندرويد مجاني يعمل بدون إنترنت: تمارين منزلية، إحماء، تغذية مصرية، ومتابعة تقدم. مخصص للأعمار من 10 إلى 30 سنة.

## محتويات المجلد

```
www/                  التطبيق نفسه (HTML + CSS + JS + الصور) — يشتغل كموقع ويب وكـ PWA
android/              مشروع أندرويد (Java + WebView)
  AndroidManifest.xml
  java/com/sherif/homegym/   MainActivity (WebView + بصمة + إشعارات) و ReminderReceiver و BootReceiver
  res/                        الأيقونات والثيم والنصوص
keystore/hg.keystore  مفتاح توقيع التطبيق (لازم تحتفظ بيه لتحديث التطبيق لاحقًا)
build.sh              سكربت بناء APK من غير Android Studio
```

## بناء APK

المطلوب: JDK 17 + Android SDK (build-tools 34.0.0 و platform android-34).

```bash
export JAVA_HOME=/path/to/jdk-17
export ANDROID_HOME=/path/to/android-sdk
bash build.sh
```

السكربت يعمل: aapt2 compile/link → javac → d8 → zip (assets/www + classes.dex) → zipalign → apksigner.

## توقيع التطبيق

```
keystore: keystore/hg.keystore
alias:    homegym
password: HomeGym2026   (store + key)
```

مهم: أي تحديث مستقبلي لازم يتوقّع بنفس المفتاح ده، وإلا أندرويد هيرفض التحديث.

## تعديل التطبيق

- كل المحتوى (التمارين، الوجبات، النصوص) في `www/js/data.js` و`www/js/data2.js`.
- الشاشات والمنطق في `www/js/app.js`، والمؤقت في `www/js/workout.js`، والتنسيق في `www/css/style.css`.
- بعد أي تعديل: زوّد رقم نسخة الكاش في `www/sw.js` (`CACHE='homegym-v2'`) ورقم `versionCode` في `AndroidManifest.xml`.

## ملاحظات

- التطبيق لا يطلب أي صلاحيات غير: البصمة، الإشعارات، الاهتزاز، إعادة الجدولة بعد التشغيل.
- كل البيانات محفوظة على الجهاز فقط (localStorage داخل WebView) — مفيش سيرفر ولا حساب.
- البصمة تعمل من أندرويد 9 (API 28) فأعلى، والرقم/كلمة المرور تعمل على أي إصدار.
