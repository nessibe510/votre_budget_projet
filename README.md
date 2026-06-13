# Votre Budget — v2.0 (Architecture MVC) 💙

تطبيق موبايل لإدارة الميزانية الشخصية، مبني بـ **Flutter / Dart** باتباع بنية **MVC**، بتصميم أزرق عصري، ودعم **ثلاث لغات** (العربية، الفرنسية، الإنجليزية).

---

## 🏛️ بنية MVC (Architecture)

```
lib/
├── main.dart                                  # نقطة الدخول + إعداد اللغات
│
├── models/                                    # ▸ MODEL (البيانات)
│   ├── transaction.dart                       #   نموذج المعاملة
│   └── categorie.dart                         #   نموذج الفئة + قائمة الفئات
│
├── controllers/                               # ▸ CONTROLLER (المنطق)
│   └── transaction_controller.dart            #   الحالة + الحسابات + الحفظ
│
├── views/                                     # ▸ VIEW (الواجهات)
│   ├── main_shell.dart                        #   الهيكل + شريط التنقل
│   ├── home_screen.dart                       #   الرئيسية
│   ├── add_transaction_screen.dart            #   إضافة/تعديل
│   ├── historique_screen.dart                 #   السجل / كل المصاريف
│   ├── transaction_details_screen.dart        #   التفاصيل
│   ├── statistiques_screen.dart               #   الإحصائيات
│   ├── parametres_screen.dart                 #   الإعدادات
│   └── onboarding_screen.dart                 #   الترحيب
│
├── localization/
│   └── app_localizations.dart                 #   نظام الترجمة (FR/AR/EN)
│
├── theme/
│   └── app_theme.dart                         #   الألوان + الثيم + الانتقالات
│
├── widgets/                                   # عناصر مشتركة
│   ├── charts.dart                            #   الرسوم الدائرية والخطية
│   ├── dialogs.dart                           #   حوارات الميزانية/الاسم
│   └── date_helper.dart                       #   تنسيق التواريخ
│
└── services/
    └── format.dart                            #   تنسيق الأرقام
```

**فصل المسؤوليات (MVC):**
- **Model**: يحتوي فقط على البيانات وبنيتها (`Transaction`, `Categorie`).
- **Controller**: `TransactionController` يدير كل المنطق (إضافة/حذف/حساب المجموع والباقي والنسب/الحفظ). لا يحتوي على أي واجهة.
- **View**: الشاشات تعرض البيانات من الـ Controller عبر `Provider` ولا تحتوي على منطق أعمال.

---

## ✨ المميزات

- 🎨 **تصميم أزرق جديد** مطابق للنموذج (بطاقة متدرجة، إخفاء/إظهار الميزانية بالعين، أشرطة نسب مئوية).
- 🌍 **ثلاث لغات**: العربية (مع **RTL** تلقائي)، الفرنسية، الإنجليزية — تتغير فوراً.
- 💰 **تغيير الميزانية** في أي وقت (من البطاقة أو الإعدادات).
- 👤 **اسم مستخدم** قابل للتغيير، وشاشة ترحيب لأي مستخدم جديد.
- 🗂️ **17 فئة** بأيقونات وألوان.
- 📊 **إحصائيات** متحركة (donut + منحنى + متوسط يومي).
- ⚡ **سلاسة وديناميكية**: انتقالات صفحات ناعمة، حركات على الرسوم والأشرطة، تأثيرات لمس.
- 💾 **حفظ تلقائي** للبيانات.

---

## 🚀 التشغيل

```bash
# 1) توليد ملفات المنصات (مهم — لأن المشروع يحتوي فقط على lib/)
cd votre_budget
flutter create .

# 2) تحميل الحزم
flutter pub get

# 3) التشغيل
flutter run -d chrome        # على المتصفح (أسرع للتجربة)
# أو
flutter run                  # على الهاتف/المحاكي

# 4) بناء APK للأندرويد
flutter build apk --release
# الملف: build/app/outputs/flutter-apk/app-release.apk
```

---

## 📋 مرجع متطلبات العرض (من رسالة الأستاذ)

| المطلوب | الحالة |
|---------|--------|
| Présentation du projet | ✅ هذا الملف + البنية |
| Architecture (MVC) | ✅ Model / Controller / View |
| Fonctionnalités développées | ✅ موضحة أعلاه |
| Démo | ✅ التطبيق يعمل بالكامل |
| Lien git | جاهز للرفع على GitHub |
| Déploiement Play Store | `flutter build appbundle` ثم الرفع |

---

> ملاحظة: عند تغيير اللغة إلى العربية يتحوّل التطبيق تلقائياً إلى الاتجاه من اليمين لليسار (RTL).
