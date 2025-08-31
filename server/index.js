const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const path = require('path');
const fs = require('fs');

// استيراد المسارات
const authRoutes = require('./routes/auth');
const correspondenceRoutes = require('./routes/correspondence');
const userRoutes = require('./routes/users');
const archiveRoutes = require('./routes/archive');
const dashboardRoutes = require('./routes/dashboard');

// استيراد قاعدة البيانات
const { initDatabase } = require('./database/init');

const app = express();
const PORT = process.env.PORT || 5000;

// إنشاء مجلدات الملفات
const uploadsDir = path.join(__dirname, 'uploads');
const attachmentsDir = path.join(uploadsDir, 'attachments');
const documentsDir = path.join(uploadsDir, 'documents');

if (!fs.existsSync(uploadsDir)) fs.mkdirSync(uploadsDir);
if (!fs.existsSync(attachmentsDir)) fs.mkdirSync(attachmentsDir);
if (!fs.existsSync(documentsDir)) fs.mkdirSync(documentsDir);

// إعدادات الأمان
app.use(helmet());
app.use(cors({
  origin: process.env.NODE_ENV === 'production' 
    ? ['https://yourdomain.com'] 
    : ['http://localhost:3000'],
  credentials: true
}));

// حد معدل الطلبات
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 دقيقة
  max: 100 // حد أقصى 100 طلب لكل IP
});
app.use('/api/', limiter);

// تحليل البيانات
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// مجلدات الملفات الثابتة
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// المسارات
app.use('/api/auth', authRoutes);
app.use('/api/correspondence', correspondenceRoutes);
app.use('/api/users', userRoutes);
app.use('/api/archive', archiveRoutes);
app.use('/api/dashboard', dashboardRoutes);

// مسار الصحة
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'نظام إدارة المراسلات يعمل بشكل طبيعي' });
});

// معالجة الأخطاء
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ 
    error: 'خطأ في الخادم',
    message: process.env.NODE_ENV === 'development' ? err.message : 'حدث خطأ غير متوقع'
  });
});

// مسار 404
app.use('*', (req, res) => {
  res.status(404).json({ error: 'المسار غير موجود' });
});

// بدء الخادم
async function startServer() {
  try {
    // تهيئة قاعدة البيانات
    await initDatabase();
    console.log('✅ تم تهيئة قاعدة البيانات بنجاح');
    
    app.listen(PORT, () => {
      console.log(`🚀 الخادم يعمل على المنفذ ${PORT}`);
      console.log(`📁 مجلد الملفات: ${uploadsDir}`);
    });
  } catch (error) {
    console.error('❌ فشل في بدء الخادم:', error);
    process.exit(1);
  }
}

startServer();