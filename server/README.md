# خادم نظام إدارة المراسلات

هذا هو الجزء الخلفي (Backend) من نظام إدارة المراسلات، مبني باستخدام Node.js مع Express.js.

## المميزات

- 🚀 أداء عالي مع Express.js
- 🔐 مصادقة آمنة مع JWT
- 🗄️ قاعدة بيانات SQLite خفيفة
- 📁 إدارة ملفات متقدمة
- 🔍 بحث وفلترة متقدمة
- 📊 تقارير وإحصائيات
- 🛡️ أمان عالي
- 📝 تسجيل النشاطات

## التقنيات المستخدمة

- **Node.js** - بيئة تشغيل JavaScript
- **Express.js** - إطار عمل الويب
- **SQLite** - قاعدة بيانات خفيفة
- **JWT** - مصادقة آمنة
- **bcryptjs** - تشفير كلمات المرور
- **Multer** - رفع الملفات
- **Express Validator** - التحقق من البيانات
- **Helmet** - أمان HTTP
- **CORS** - مشاركة الموارد عبر المصادر

## التثبيت

```bash
# تثبيت التبعيات
npm install

# تشغيل في وضع التطوير
npm run dev

# تشغيل في وضع الإنتاج
npm start
```

## هيكل المشروع

```
server/
├── database/              # قاعدة البيانات
│   └── init.js           # تهيئة قاعدة البيانات
├── middleware/            # الوسائط البرمجية
│   └── auth.js           # مصادقة وصلاحيات
├── routes/                # مسارات API
│   ├── auth.js           # المصادقة
│   ├── correspondence.js # المراسلات
│   ├── users.js          # المستخدمين
│   ├── archive.js        # الأرشيف
│   └── dashboard.js      # لوحة التحكم
├── uploads/               # مجلد الملفات
│   ├── attachments/      # المرفقات
│   └── documents/        # المستندات
├── index.js               # نقطة الدخول
└── package.json
```

## قاعدة البيانات

### الجداول

#### 1. المستخدمين (users)
- `id` - المعرف الفريد
- `username` - اسم المستخدم
- `email` - البريد الإلكتروني
- `password` - كلمة المرور مشفرة
- `full_name` - الاسم الكامل
- `role` - الدور (user, manager, admin)
- `department` - القسم
- `is_active` - حالة النشاط
- `created_at` - تاريخ الإنشاء
- `updated_at` - تاريخ التحديث

#### 2. المراسلات (correspondence)
- `id` - المعرف الفريد
- `reference_number` - الرقم المرجعي
- `type` - النوع (incoming, outgoing)
- `subject` - الموضوع
- `content` - المحتوى
- `sender` - المرسل
- `recipient` - المستلم
- `date_received` - تاريخ الاستلام
- `date_sent` - تاريخ الإرسال
- `priority` - الأولوية (low, normal, high, urgent)
- `status` - الحالة (pending, in_progress, completed, archived)
- `category` - الفئة
- `tags` - العلامات
- `assigned_to` - المكلف
- `created_by` - المنشئ
- `created_at` - تاريخ الإنشاء
- `updated_at` - تاريخ التحديث

#### 3. المرفقات (attachments)
- `id` - المعرف الفريد
- `correspondence_id` - معرف المراسلة
- `filename` - اسم الملف
- `original_name` - الاسم الأصلي
- `file_path` - مسار الملف
- `file_size` - حجم الملف
- `mime_type` - نوع MIME
- `uploaded_by` - من رفع الملف
- `uploaded_at` - تاريخ الرفع

#### 4. سجل النشاطات (activity_log)
- `id` - المعرف الفريد
- `user_id` - معرف المستخدم
- `action` - العملية
- `entity_type` - نوع الكيان
- `entity_id` - معرف الكيان
- `details` - التفاصيل
- `ip_address` - عنوان IP
- `user_agent` - User Agent
- `created_at` - تاريخ الإنشاء

#### 5. الإشعارات (notifications)
- `id` - المعرف الفريد
- `user_id` - معرف المستخدم
- `title` - العنوان
- `message` - الرسالة
- `type` - النوع (info, success, warning, error)
- `is_read` - تم القراءة
- `created_at` - تاريخ الإنشاء

#### 6. الأقسام (departments)
- `id` - المعرف الفريد
- `name` - اسم القسم
- `description` - الوصف
- `manager_id` - معرف المدير
- `is_active` - حالة النشاط
- `created_at` - تاريخ الإنشاء

## API Endpoints

### المصادقة
```
POST /api/auth/login          # تسجيل الدخول
POST /api/auth/register      # تسجيل مستخدم جديد
POST /api/auth/logout        # تسجيل الخروج
PUT /api/auth/profile        # تحديث الملف الشخصي
PUT /api/auth/change-password # تغيير كلمة المرور
GET /api/auth/verify         # التحقق من التوكن
```

### المراسلات
```
GET /api/correspondence                    # جلب المراسلات
POST /api/correspondence                   # إنشاء مراسلة جديدة
GET /api/correspondence/:id                # جلب مراسلة واحدة
PUT /api/correspondence/:id                # تحديث مراسلة
DELETE /api/correspondence/:id             # حذف مراسلة
POST /api/correspondence/:id/attachments  # رفع مرفقات
DELETE /api/correspondence/:id/attachments/:attachmentId # حذف مرفق
```

### المستخدمين
```
GET /api/users                    # جلب المستخدمين
GET /api/users/:id                # جلب مستخدم واحد
POST /api/users                   # إنشاء مستخدم جديد
PUT /api/users/:id                # تحديث مستخدم
DELETE /api/users/:id             # حذف مستخدم
POST /api/users/:id/reset-password # إعادة تعيين كلمة المرور
GET /api/users/:id/stats          # إحصائيات المستخدم
GET /api/users/departments/list   # قائمة الأقسام
```

### الأرشيف
```
GET /api/archive/search           # البحث في الأرشيف
GET /api/archive/stats            # إحصائيات الأرشيف
GET /api/archive/export           # تصدير الأرشيف
GET /api/archive/archived         # المراسلات المؤرشفة
POST /api/archive/:id/archive     # أرشفة مراسلة
POST /api/archive/:id/unarchive   # إلغاء أرشفة مراسلة
```

### لوحة التحكم
```
GET /api/dashboard/overview       # نظرة عامة
GET /api/dashboard/performance    # إحصائيات الأداء
GET /api/dashboard/reports        # التقارير
GET /api/dashboard/notifications # الإشعارات
PUT /api/dashboard/notifications/:id/read # تحديث الإشعار
GET /api/dashboard/activity-log   # سجل النشاطات
```

## الأمان

### المصادقة
- JWT مع انتهاء صلاحية
- تشفير كلمات المرور
- التحقق من الصلاحيات

### الحماية
- Helmet للأمان
- CORS محدد
- حد معدل الطلبات
- التحقق من البيانات

### تسجيل النشاطات
- جميع العمليات مسجلة
- عنوان IP و User Agent
- تفاصيل العملية

## إدارة الملفات

### أنواع الملفات المدعومة
- PDF, DOC, DOCX
- JPG, JPEG, PNG
- حد أقصى 10 ميجابايت

### تنظيم الملفات
- مجلد منفصل للمرفقات
- أسماء فريدة للملفات
- حفظ المسار الأصلي

## الأداء

### التحسينات
- استعلامات قاعدة البيانات محسنة
- فهرسة الحقول المهمة
- تقسيم الصفحات
- تخزين مؤقت للبيانات

### المراقبة
- تسجيل الأخطاء
- قياس الأداء
- مراقبة الذاكرة

## الاختبار

```bash
# تشغيل الاختبارات
npm test

# تشغيل الاختبارات مع التغطية
npm test -- --coverage

# تشغيل الاختبارات في وضع المراقبة
npm test -- --watch
```

## النشر

### متغيرات البيئة
```bash
NODE_ENV=production
JWT_SECRET=your-secure-secret-key
PORT=5000
CORS_ORIGIN=https://yourdomain.com
```

### Docker
```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
EXPOSE 5000
CMD ["npm", "start"]
```

### PM2
```bash
# تثبيت PM2
npm install -g pm2

# تشغيل التطبيق
pm2 start ecosystem.config.js

# مراقبة التطبيق
pm2 monit
```

## الصيانة

### النسخ الاحتياطي
- نسخ احتياطي لقاعدة البيانات
- نسخ احتياطي للملفات
- جدولة النسخ الاحتياطي

### التحديثات
- تحديث التبعيات
- مراجعة الأمان
- اختبار التحديثات

## الدعم

لأي استفسارات أو مشاكل:
- إنشاء Issue في GitHub
- مراجعة السجلات
- التواصل مع فريق التطوير

---

**تم تطوير هذا الخادم بواسطة فريق التطوير**