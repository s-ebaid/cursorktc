#!/bin/bash

# سكريبت تشغيل نظام إدارة المراسلات

echo "🚀 بدء تشغيل نظام إدارة المراسلات..."

# التحقق من وجود Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js غير مثبت. يرجى تثبيت Node.js أولاً."
    exit 1
fi

# التحقق من وجود npm
if ! command -v npm &> /dev/null; then
    echo "❌ npm غير مثبت. يرجى تثبيت npm أولاً."
    exit 1
fi

# التحقق من إصدار Node.js
NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 16 ]; then
    echo "❌ يتطلب Node.js إصدار 16 أو أحدث. الإصدار الحالي: $(node -v)"
    exit 1
fi

echo "✅ Node.js $(node -v) مثبت"

# التحقق من وجود ملفات التبعيات
if [ ! -f "package.json" ]; then
    echo "❌ ملف package.json غير موجود"
    exit 1
fi

if [ ! -f "server/package.json" ]; then
    echo "❌ ملف server/package.json غير موجود"
    exit 1
fi

if [ ! -f "client/package.json" ]; then
    echo "❌ ملف client/package.json غير موجود"
    exit 1
fi

echo "✅ تم العثور على ملفات التبعيات"

# إنشاء مجلدات الملفات
echo "📁 إنشاء مجلدات الملفات..."
mkdir -p server/uploads/attachments
mkdir -p server/uploads/documents
mkdir -p server/database
mkdir -p logs

# تثبيت التبعيات إذا لم تكن مثبتة
if [ ! -d "node_modules" ]; then
    echo "📦 تثبيت التبعيات الرئيسية..."
    npm install
fi

if [ ! -d "server/node_modules" ]; then
    echo "📦 تثبيت تبعيات الخادم..."
    cd server && npm install && cd ..
fi

if [ ! -d "client/node_modules" ]; then
    echo "📦 تثبيت تبعيات العميل..."
    cd client && npm install && cd ..
fi

echo "✅ تم تثبيت جميع التبعيات"

# التحقق من متغيرات البيئة
if [ ! -f ".env" ]; then
    echo "⚠️ ملف .env غير موجود. إنشاء ملف .env.example..."
    if [ -f ".env.example" ]; then
        cp .env.example .env
        echo "✅ تم إنشاء ملف .env من .env.example"
        echo "⚠️ يرجى تعديل ملف .env حسب احتياجاتك"
    else
        echo "❌ ملف .env.example غير موجود"
        exit 1
    fi
fi

# تشغيل التطبيق
echo "🚀 تشغيل التطبيق..."
echo "📱 العميل: http://localhost:3000"
echo "🔧 الخادم: http://localhost:5000"
echo "📊 API الصحة: http://localhost:5000/api/health"
echo ""
echo "المستخدم الافتراضي:"
echo "👤 اسم المستخدم: admin"
echo "🔑 كلمة المرور: admin123"
echo ""
echo "⏹️ اضغط Ctrl+C لإيقاف التطبيق"
echo ""

# تشغيل الخادم والعميل معاً
npm run dev