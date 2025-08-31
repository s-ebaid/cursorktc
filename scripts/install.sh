#!/bin/bash

# سكريبت تثبيت نظام إدارة المراسلات

echo "📦 بدء تثبيت نظام إدارة المراسلات..."

# التحقق من وجود Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js غير مثبت."
    echo "📥 يرجى تثبيت Node.js من: https://nodejs.org/"
    echo "💡 يتطلب Node.js إصدار 16 أو أحدث"
    exit 1
fi

# التحقق من وجود npm
if ! command -v npm &> /dev/null; then
    echo "❌ npm غير مثبت."
    echo "📥 يرجى تثبيت npm مع Node.js"
    exit 1
fi

# التحقق من إصدار Node.js
NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 16 ]; then
    echo "❌ يتطلب Node.js إصدار 16 أو أحدث."
    echo "📥 الإصدار الحالي: $(node -v)"
    echo "💡 يرجى تحديث Node.js من: https://nodejs.org/"
    exit 1
fi

echo "✅ Node.js $(node -v) مثبت"
echo "✅ npm $(npm -v) مثبت"

# إنشاء مجلدات المشروع
echo "📁 إنشاء مجلدات المشروع..."
mkdir -p server/uploads/attachments
mkdir -p server/uploads/documents
mkdir -p server/database
mkdir -p logs
mkdir -p scripts

echo "✅ تم إنشاء المجلدات"

# تثبيت التبعيات الرئيسية
echo "📦 تثبيت التبعيات الرئيسية..."
npm install

if [ $? -eq 0 ]; then
    echo "✅ تم تثبيت التبعيات الرئيسية"
else
    echo "❌ فشل في تثبيت التبعيات الرئيسية"
    exit 1
fi

# تثبيت تبعيات الخادم
echo "📦 تثبيت تبعيات الخادم..."
cd server
npm install
if [ $? -eq 0 ]; then
    echo "✅ تم تثبيت تبعيات الخادم"
else
    echo "❌ فشل في تثبيت تبعيات الخادم"
    exit 1
fi
cd ..

# تثبيت تبعيات العميل
echo "📦 تثبيت تبعيات العميل..."
cd client
npm install
if [ $? -eq 0 ]; then
    echo "✅ تم تثبيت تبعيات العميل"
else
    echo "❌ فشل في تثبيت تبعيات العميل"
    exit 1
fi
cd ..

# إنشاء ملف .env
if [ ! -f ".env" ]; then
    echo "📝 إنشاء ملف .env..."
    if [ -f ".env.example" ]; then
        cp .env.example .env
        echo "✅ تم إنشاء ملف .env من .env.example"
        echo "⚠️ يرجى تعديل ملف .env حسب احتياجاتك"
    else
        echo "❌ ملف .env.example غير موجود"
        exit 1
    fi
fi

# جعل السكريبتات قابلة للتنفيذ
echo "🔧 جعل السكريبتات قابلة للتنفيذ..."
chmod +x scripts/*.sh

# إنشاء قاعدة البيانات
echo "🗄️ تهيئة قاعدة البيانات..."
cd server
node -e "
const { initDatabase } = require('./database/init');
initDatabase().then(() => {
    console.log('✅ تم تهيئة قاعدة البيانات بنجاح');
    process.exit(0);
}).catch(err => {
    console.error('❌ فشل في تهيئة قاعدة البيانات:', err);
    process.exit(1);
});
"
cd ..

if [ $? -eq 0 ]; then
    echo "✅ تم تهيئة قاعدة البيانات"
else
    echo "❌ فشل في تهيئة قاعدة البيانات"
    exit 1
fi

echo ""
echo "🎉 تم تثبيت نظام إدارة المراسلات بنجاح!"
echo ""
echo "📋 معلومات التثبيت:"
echo "📁 مجلد المشروع: $(pwd)"
echo "🔧 الخادم: ./server"
echo "📱 العميل: ./client"
echo "🗄️ قاعدة البيانات: ./server/database"
echo "📁 الملفات: ./server/uploads"
echo ""
echo "🚀 لتشغيل التطبيق:"
echo "   npm run dev"
echo ""
echo "📖 للمزيد من المعلومات:"
echo "   README.md"
echo ""
echo "👤 المستخدم الافتراضي:"
echo "   اسم المستخدم: admin"
echo "   كلمة المرور: admin123"
echo ""
echo "⚠️ مهم: قم بتغيير كلمة المرور فوراً بعد أول تسجيل دخول"
echo ""
echo "🔧 أوامر مفيدة:"
echo "   npm run dev          # تشغيل التطبيق"
echo "   npm run server       # تشغيل الخادم فقط"
echo "   npm run client       # تشغيل العميل فقط"
echo "   npm run build        # بناء العميل"
echo "   npm run install-all  # إعادة تثبيت جميع التبعيات"