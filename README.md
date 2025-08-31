# 📬 نظام إدارة المراسلات الصادرة والواردة

نظام متكامل لإدارة المراسلات الصادرة والواردة مع أرشيف إلكتروني متقدم، مبني باستخدام **Node.js** للخادم و **React** للواجهة الأمامية.

## 🌟 الميزات الرئيسية

### 📋 إدارة المراسلات
- ✅ إنشاء وتحرير وحذف المراسلات
- ✅ رفع وإدارة المرفقات (PDF, DOC, صور)
- ✅ تتبع الحالة والأولوية
- ✅ تصنيف وعلامات متقدمة
- ✅ نظام تتبع المراسلات

### 👥 نظام المستخدمين
- ✅ إدارة المستخدمين والأدوار (مدير، مستخدم، مدير النظام)
- ✅ نظام صلاحيات متقدم
- ✅ تسجيل النشاطات والأحداث
- ✅ ملفات شخصية قابلة للتخصيص

### 🔍 الأرشيف والبحث
- ✅ أرشفة المراسلات
- ✅ بحث متقدم مع فلاتر متعددة
- ✅ تصدير البيانات (JSON/CSV)
- ✅ إحصائيات شاملة

### 📊 لوحة التحكم
- ✅ إحصائيات في الوقت الفعلي
- ✅ رسوم بيانية تفاعلية
- ✅ تقارير الأداء
- ✅ مراقبة النظام

## 🚀 التشغيل السريع

### الطريقة الأولى: التشغيل التلقائي (مُوصى به)
```bash
# جعل السكريبتات قابلة للتنفيذ
chmod +x scripts/*.sh

# التشغيل التلقائي
./scripts/quick-start.sh
```

### الطريقة الثانية: التشغيل اليدوي
```bash
# 1. تثبيت التبعيات
npm install
cd server && npm install
cd ../client && npm install

# 2. إنشاء المجلدات
mkdir -p server/uploads/attachments
mkdir -p server/uploads/documents
mkdir -p server/database

# 3. تشغيل النظام
npm run dev
```

### الطريقة الثالثة: تشغيل منفصل
```bash
# Terminal 1: تشغيل الخادم
cd server
npm run dev

# Terminal 2: تشغيل العميل
cd client
npm start
```

## 🌐 الوصول للنظام

| الخدمة | العنوان | الوصف |
|--------|---------|--------|
| 🌐 الواجهة الأمامية | http://localhost:3000 | واجهة المستخدم الرئيسية |
| 🔧 الخادم | http://localhost:5000 | واجهة الخادم |
| 📊 API الصحة | http://localhost:5000/api/health | فحص حالة النظام |

## 👤 المستخدم الافتراضي

```
اسم المستخدم: admin
كلمة المرور: admin123
```

⚠️ **مهم**: قم بتغيير كلمة المرور فوراً بعد أول تسجيل دخول!

## 🛠️ المتطلبات

### النظام
- **Node.js**: 18.x أو أحدث
- **npm**: 9.x أو أحدث
- **RAM**: 2GB على الأقل
- **مساحة**: 1GB متاحة

### المتصفحات المدعومة
- ✅ Chrome 90+
- ✅ Firefox 88+
- ✅ Safari 14+
- ✅ Edge 90+

## 📁 هيكل المشروع

```
correspondence-system/
├── 📁 server/                 # الخادم (Node.js + Express)
│   ├── 📁 database/          # قاعدة البيانات
│   ├── 📁 middleware/        # الوسائط البرمجية
│   ├── 📁 routes/            # مسارات API
│   ├── 📁 uploads/           # الملفات المرفقة
│   └── 📄 index.js           # نقطة البداية
├── 📁 client/                 # العميل (React + TypeScript)
│   ├── 📁 src/               # الكود المصدري
│   ├── 📁 public/            # الملفات العامة
│   └── 📄 package.json       # تبعيات العميل
├── 📁 scripts/                # سكريبتات التشغيل
├── 📁 docs/                   # الوثائق
├── 📁 logs/                   # سجلات النظام
└── 📄 package.json            # التبعيات الرئيسية
```

## 🔧 الأوامر المتاحة

### التشغيل
```bash
npm run dev          # تشغيل كامل (الخادم + العميل)
npm run server       # تشغيل الخادم فقط
npm run client       # تشغيل العميل فقط
npm run build        # بناء العميل للإنتاج
```

### الإدارة
```bash
npm run install-all  # تثبيت جميع التبعيات
npm run clean        # تنظيف الملفات المؤقتة
npm run test         # تشغيل الاختبارات
npm run lint         # فحص الكود
```

### السكريبتات
```bash
./scripts/quick-start.sh      # التشغيل التلقائي
./scripts/quick-start.sh manual  # الإعداد اليدوي
./scripts/quick-start.sh check   # فحص سريع
./scripts/quick-help.sh       # المساعدة
```

## 📚 API التوثيق

### المصادقة
```http
POST /api/auth/login          # تسجيل الدخول
POST /api/auth/register       # تسجيل مستخدم جديد
POST /api/auth/logout         # تسجيل الخروج
GET  /api/auth/verify         # التحقق من التوكن
```

### المراسلات
```http
GET    /api/correspondence           # قائمة المراسلات
POST   /api/correspondence           # إنشاء مراسلة جديدة
GET    /api/correspondence/:id       # مراسلة واحدة
PUT    /api/correspondence/:id       # تحديث مراسلة
DELETE /api/correspondence/:id       # حذف مراسلة
```

### المستخدمين
```http
GET    /api/users                    # قائمة المستخدمين
POST   /api/users                    # إنشاء مستخدم جديد
GET    /api/users/:id                # مستخدم واحد
PUT    /api/users/:id                # تحديث مستخدم
DELETE /api/users/:id                # حذف مستخدم
```

### الأرشيف
```http
GET  /api/archive/search             # البحث في الأرشيف
GET  /api/archive/stats              # إحصائيات الأرشيف
GET  /api/archive/export             # تصدير البيانات
POST /api/archive/:id/archive        # أرشفة مراسلة
```

### لوحة التحكم
```http
GET /api/dashboard/overview          # نظرة عامة
GET /api/dashboard/performance       # إحصائيات الأداء
GET /api/dashboard/reports           # التقارير
GET /api/dashboard/notifications     # الإشعارات
```

## 🔐 الأمان

### الميزات الأمنية
- ✅ تشفير كلمات المرور (bcrypt)
- ✅ مصادقة JWT
- ✅ حماية من CSRF
- ✅ حماية من XSS
- ✅ حد معدل الطلبات
- ✅ تسجيل النشاطات

### أفضل الممارسات
- 🔒 تغيير كلمة المرور الافتراضية
- 🔒 استخدام HTTPS في الإنتاج
- 🔒 تحديث التبعيات بانتظام
- 🔒 مراجعة السجلات دورياً

## 📊 قاعدة البيانات

### الجداول الرئيسية
- **users**: المستخدمين والصلاحيات
- **correspondence**: المراسلات
- **attachments**: المرفقات
- **activity_log**: سجل النشاطات
- **notifications**: الإشعارات
- **departments**: الأقسام

### النسخ الاحتياطي
```bash
# نسخة احتياطية يدوية
cp server/database/correspondence.db backups/backup-$(date +%Y%m%d).db

# نسخة احتياطية تلقائية (cron)
0 2 * * * /path/to/backup-script.sh
```

## 🐳 Docker

### بناء الصورة
```bash
docker build -t correspondence-system .
```

### التشغيل
```bash
docker-compose up -d
```

### الإيقاف
```bash
docker-compose down
```

## 📈 المراقبة والأداء

### المراقبة
```bash
# مراقبة الموارد
htop
iotop

# مراقبة السجلات
tail -f logs/app.log
tail -f logs/error.log

# مراقبة قاعدة البيانات
sqlite3 server/database/correspondence.db ".tables"
```

### تحسين الأداء
- ✅ ضغط الاستجابات
- ✅ تخزين مؤقت للاستعلامات
- ✅ تحسين قاعدة البيانات
- ✅ تحميل تدريجي للبيانات

## 🧪 الاختبار

### تشغيل الاختبارات
```bash
# اختبارات العميل
cd client && npm test

# اختبارات الخادم
cd server && npm test

# اختبارات شاملة
npm run test:all
```

### تغطية الاختبارات
```bash
npm run test:coverage
```

## 🔍 استكشاف الأخطاء

### مشاكل شائعة

#### المنفذ مشغول
```bash
# فحص المنافذ المستخدمة
lsof -i :3000
lsof -i :5000

# إيقاف العمليات
kill -9 $(lsof -ti:3000)
kill -9 $(lsof -ti:5000)
```

#### مشاكل في قاعدة البيانات
```bash
# إعادة تهيئة قاعدة البيانات
cd server
rm -f database/*.db
node database/init.js
```

#### مشاكل في التبعيات
```bash
# إعادة تثبيت التبعيات
rm -rf node_modules package-lock.json
npm install
```

### السجلات
```bash
# عرض السجلات
tail -f logs/app.log
tail -f logs/error.log

# البحث في السجلات
grep "ERROR" logs/*.log
grep "WARN" logs/*.log
```

## 📚 الوثائق الإضافية

- 📖 [دليل التثبيت](docs/INSTALLATION.md)
- 👥 [دليل المستخدم](docs/USER_GUIDE.md)
- 🔧 [دليل المطور](docs/DEVELOPER_GUIDE.md)
- 🚀 [دليل النشر](docs/DEPLOYMENT.md)
- 🐳 [دليل Docker](docs/DOCKER.md)

## 🤝 المساهمة

### كيفية المساهمة
1. Fork المشروع
2. إنشاء فرع للميزة الجديدة
3. Commit التغييرات
4. Push للفرع
5. إنشاء Pull Request

### معايير الكود
- استخدام ESLint
- اتباع معايير TypeScript
- كتابة تعليقات واضحة
- اختبار الكود قبل الإرسال

## 📄 الترخيص

هذا المشروع مرخص تحت رخصة MIT. راجع ملف [LICENSE](LICENSE) للتفاصيل.

## 📞 الدعم

### قنوات الدعم
- 📧 البريد الإلكتروني: support@correspondence-system.com
- 🐛 تقارير الأخطاء: [GitHub Issues](https://github.com/your-repo/issues)
- 💬 المناقشات: [GitHub Discussions](https://github.com/your-repo/discussions)

### المساعدة السريعة
```bash
# عرض المساعدة
./scripts/quick-help.sh

# المساعدة في موضوع محدد
./scripts/quick-help.sh startup
./scripts/quick-help.sh troubleshoot
```

## 🙏 الشكر

شكر خاص لجميع المساهمين والمطورين الذين ساعدوا في تطوير هذا النظام.

---

**نظام إدارة المراسلات** - مبني بـ ❤️ باستخدام Node.js و React

*آخر تحديث: ديسمبر 2024*