#!/bin/bash

# سكريبت تحديث نظام إدارة المراسلات

echo "🔄 بدء تحديث نظام إدارة المراسلات..."

# التحقق من وجود Git
if ! command -v git &> /dev/null; then
    echo "❌ Git غير مثبت. يرجى تثبيت Git أولاً."
    exit 1
fi

# التحقق من أن المجلد هو مستودع Git
if [ ! -d ".git" ]; then
    echo "❌ هذا المجلد ليس مستودع Git."
    echo "💡 إذا كنت تريد التحديث من مستودع آخر، يرجى استنساخه أولاً."
    exit 1
fi

# حفظ التغييرات المحلية
echo "💾 حفظ التغييرات المحلية..."
git stash

# جلب التحديثات
echo "📥 جلب التحديثات من المستودع..."
git fetch origin

# عرض التحديثات المتاحة
echo "📋 التحديثات المتاحة:"
git log --oneline HEAD..origin/main

# التحقق من وجود تحديثات
if [ "$(git rev-list HEAD..origin/main --count)" -eq 0 ]; then
    echo "✅ لا توجد تحديثات متاحة"
    git stash pop 2>/dev/null || true
    exit 0
fi

# عرض التغييرات
echo ""
echo "📝 ملخص التغييرات:"
git diff --stat HEAD..origin/main

echo ""
read -p "هل تريد المتابعة مع التحديث؟ (y/N): " -n 1 -r
echo

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ تم إلغاء التحديث"
    git stash pop 2>/dev/null || true
    exit 0
fi

# إنشاء نسخة احتياطية
echo "💾 إنشاء نسخة احتياطية..."
./scripts/backup.sh

# دمج التحديثات
echo "🔄 دمج التحديثات..."
git merge origin/main

if [ $? -ne 0 ]; then
    echo "❌ فشل في دمج التحديثات. يرجى حل التعارضات يدوياً."
    git status
    exit 1
fi

echo "✅ تم دمج التحديثات بنجاح"

# تثبيت التبعيات الجديدة
echo "📦 تثبيت التبعيات الجديدة..."
npm install

if [ -d "server" ]; then
    echo "📦 تثبيت تبعيات الخادم..."
    cd server && npm install && cd ..
fi

if [ -d "client" ]; then
    echo "📦 تثبيت تبعيات العميل..."
    cd client && npm install && cd ..
fi

# بناء العميل
if [ -d "client" ]; then
    echo "🔨 بناء العميل..."
    cd client && npm run build && cd ..
fi

# تحديث قاعدة البيانات
echo "🗄️ تحديث قاعدة البيانات..."
cd server
node -e "
const { initDatabase } = require('./database/init');
initDatabase().then(() => {
    console.log('✅ تم تحديث قاعدة البيانات بنجاح');
    process.exit(0);
}).catch(err => {
    console.error('❌ فشل في تحديث قاعدة البيانات:', err);
    process.exit(1);
});
"
cd ..

if [ $? -eq 0 ]; then
    echo "✅ تم تحديث قاعدة البيانات"
else
    echo "❌ فشل في تحديث قاعدة البيانات"
    exit 1
fi

# عرض معلومات التحديث
echo ""
echo "🎉 تم تحديث النظام بنجاح!"
echo ""
echo "📋 معلومات التحديث:"
echo "🔄 التحديث من: $(git rev-parse HEAD~1 --short)"
echo "✅ التحديث إلى: $(git rev-parse HEAD --short)"
echo "📅 تاريخ التحديث: $(date)"
echo ""
echo "🚀 لتشغيل التطبيق:"
echo "   npm run dev"
echo ""
echo "📖 للتأكد من التحديث:"
echo "   git log --oneline -5"
echo ""
echo "⚠️ إذا واجهت أي مشاكل، يمكنك العودة للإصدار السابق:"
echo "   git reset --hard HEAD~1"