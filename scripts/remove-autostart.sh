#!/bin/bash

# سكريبت إزالة التشغيل التلقائي لنظام إدارة المراسلات

# إعدادات
SERVICE_NAME="correspondence-system"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"

echo "🗑️ إزالة التشغيل التلقائي لنظام إدارة المراسلات..."

# التحقق من الصلاحيات
if [ "$EUID" -ne 0 ]; then
    echo "❌ يجب تشغيل هذا السكريبت كمدير (sudo)"
    echo "💡 استخدم: sudo $0"
    exit 1
fi

# التحقق من وجود الخدمة
if [ ! -f "$SERVICE_FILE" ]; then
    echo "⚠️ الخدمة غير موجودة: $SERVICE_NAME"
    exit 0
fi

# إيقاف الخدمة
echo "⏹️ إيقاف الخدمة..."
systemctl stop "$SERVICE_NAME" 2>/dev/null || true

# تعطيل الخدمة
echo "❌ تعطيل الخدمة..."
systemctl disable "$SERVICE_NAME" 2>/dev/null || true

# حذف ملف الخدمة
echo "🗑️ حذف ملف الخدمة..."
rm -f "$SERVICE_FILE"

# إعادة تحميل systemd
echo "🔄 إعادة تحميل systemd..."
systemctl daemon-reload

# إعادة تعيين الخدمات
echo "🔄 إعادة تعيين الخدمات..."
systemctl reset-failed

echo ""
echo "✅ تم إزالة التشغيل التلقائي بنجاح!"
echo ""
echo "📋 ما تم إزالته:"
echo "  - إيقاف الخدمة: $SERVICE_NAME"
echo "  - تعطيل التشغيل التلقائي"
echo "  - حذف ملف الخدمة: $SERVICE_FILE"
echo ""
echo "⚠️ ملاحظات مهمة:"
echo "  - التطبيق لن يبدأ تلقائياً عند تشغيل النظام"
echo "  - يمكنك تشغيل التطبيق يدوياً: npm run server"
echo "  - أو استخدام السكريبتات في مجلد scripts/"
echo ""
echo "🔧 أوامر مفيدة:"
echo "  npm run dev          # تشغيل التطبيق"
echo "  npm run server       # تشغيل الخادم فقط"
echo "  ./scripts/daemon.sh start    # تشغيل كخدمة في الخلفية"
echo ""
echo "💡 لإعادة إعداد التشغيل التلقائي:"
echo "  sudo ./scripts/autostart.sh"