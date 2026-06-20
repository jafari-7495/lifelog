# LifeLog 📖

> خاطره + تقویم + وظایف — یک اپ برای زندگی کامل‌تر

---

## ساختار پروژه

```
lifelog/
├── lib/
│   ├── main.dart                    # UI اصلی (تایم‌لاین، تقویم، وظایف)
│   ├── models/
│   │   ├── memory_model.dart        # مدل خاطره (Hive)
│   │   ├── memory_model.g.dart      # کد تولید شده Hive
│   │   ├── task_model.dart          # مدل وظیفه (Hive)
│   │   └── task_model.g.dart        # کد تولید شده Hive
│   └── services/
│       ├── database_service.dart    # CRUD با Hive
│       ├── audio_service.dart       # ضبط و پخش صدا
│       └── notification_service.dart # نوتیفیکیشن روزانه
├── android/app/src/main/
│   └── AndroidManifest.xml         # مجوزهای اندروید
├── ios/Runner/
│   └── Info.plist                  # مجوزهای iOS
└── pubspec.yaml
```

---

## نصب و راه‌اندازی

### ۱. پیش‌نیازها
```bash
flutter --version   # نیاز به Flutter 3.10+
```

### ۲. نصب پکیج‌ها
```bash
flutter pub get
```

### ۳. فونت Vazirmatn
فونت رو از [فونت‌استور](https://fontstore.ir/vazirmatn) دانلود کن و در پوشه `assets/fonts/` بذار:
```
assets/fonts/Vazirmatn-Regular.ttf
assets/fonts/Vazirmatn-Bold.ttf
assets/fonts/Vazirmatn-Light.ttf
```

### ۴. اجرا
```bash
# اندروید
flutter run

# iOS
cd ios && pod install && cd ..
flutter run
```

---

## ویژگی‌ها

### 📱 تایم‌لاین
- ثبت خاطره متنی یا صوتی
- انتخاب موود (emoji)
- کارت «این روز در سال قبل»
- حذف با کشیدن به چپ

### 📅 تقویم
- نقطه سبز روی روزهای با خاطره
- کلیک روی هر روز → نمایش خاطرات
- ناوبری بین ماه‌ها

### ✅ وظایف
- اضافه/حذف task
- وقتی تیک می‌زنی → پرسیده می‌شه یادداشت بذاری
- task انجام‌شده → خودکار به خاطرات اضافه می‌شه
- نوار پیشرفت

### 🔔 نوتیفیکیشن‌ها
- هر شب ساعت ۹: یادآوری ثبت خاطره
- هر صبح ساعت ۸: «این روز در گذشته»

### 💾 پایگاه داده
- ذخیره محلی با Hive (بدون نیاز به اینترنت)
- داده‌ها حتی بعد از بستن اپ حفظ می‌شن

---

## مجوزهای مورد نیاز

| مجوز | دلیل |
|------|------|
| RECORD_AUDIO | ضبط یادداشت صوتی |
| POST_NOTIFICATIONS | نوتیفیکیشن روزانه |
| SCHEDULE_EXACT_ALARM | زمان‌بندی دقیق نوتیف |

---

## مرحله بعدی (آپدیت‌های آینده)

- [ ] فونت فارسی Vazirmatn کامل
- [ ] تم روشن/تاریک قابل تغییر
- [ ] پشتیبان‌گیری ابری (Firebase)
- [ ] اشتراک‌گذاری خاطره
- [ ] آمار و نمودار ماهانه
- [ ] ویجت iOS/Android
