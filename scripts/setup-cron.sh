#!/bin/bash

# سكريبت إعداد النسخ الاحتياطي التلقائي لنظام إدارة المراسلات

echo "⏰ إعداد النسخ الاحتياطي التلقائي..."

# إعدادات
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_SCRIPT="$APP_DIR/scripts/backup.sh"
MAINTENANCE_SCRIPT="$APP_DIR/scripts/maintenance.sh"
CRON_USER=$(whoami)

# التحقق من وجود السكريبتات
if [ ! -f "$BACKUP_SCRIPT" ]; then
    echo "❌ سكريبت النسخ الاحتياطي غير موجود: $BACKUP_SCRIPT"
    exit 1
fi

if [ ! -f "$MAINTENANCE_SCRIPT" ]; then
    echo "❌ سكريبت الصيانة غير موجود: $MAINTENANCE_SCRIPT"
    exit 1
fi

# جعل السكريبتات قابلة للتنفيذ
chmod +x "$BACKUP_SCRIPT"
chmod +x "$MAINTENANCE_SCRIPT"

echo "✅ تم جعل السكريبتات قابلة للتنفيذ"

# إنشاء مجلد السجلات
mkdir -p "$APP_DIR/logs"

# إنشاء سكريبت النسخ الاحتياطي مع المسار الكامل
BACKUP_CRON_SCRIPT="$APP_DIR/scripts/backup-cron.sh"
cat > "$BACKUP_CRON_SCRIPT" << EOF
#!/bin/bash
# سكريبت النسخ الاحتياطي للتشغيل التلقائي

# تعيين المسار
cd "$APP_DIR"

# تشغيل النسخ الاحتياطي
"$BACKUP_SCRIPT" >> "$APP_DIR/logs/backup-cron.log" 2>&1

# حذف السجلات القديمة (أكثر من 30 يوم)
find "$APP_DIR/logs" -name "backup-cron.log*" -mtime +30 -delete 2>/dev/null || true
EOF

chmod +x "$BACKUP_CRON_SCRIPT"

# إنشاء سكريبت الصيانة مع المسار الكامل
MAINTENANCE_CRON_SCRIPT="$APP_DIR/scripts/maintenance-cron.sh"
cat > "$MAINTENANCE_CRON_SCRIPT" << EOF
#!/bin/bash
# سكريبت الصيانة للتشغيل التلقائي

# تعيين المسار
cd "$APP_DIR"

# تشغيل الصيانة
"$MAINTENANCE_SCRIPT" >> "$APP_DIR/logs/maintenance-cron.log" 2>&1

# حذف السجلات القديمة (أكثر من 30 يوم)
find "$APP_DIR/logs" -name "maintenance-cron.log*" -mtime +30 -delete 2>/dev/null || true
EOF

chmod +x "$MAINTENANCE_CRON_SCRIPT"

echo "✅ تم إنشاء سكريبتات التشغيل التلقائي"

# إضافة المهام إلى crontab
echo "📅 إضافة المهام إلى crontab..."

# النسخ الاحتياطي اليومي الساعة 2 صباحاً
(crontab -l 2>/dev/null; echo "0 2 * * * $BACKUP_CRON_SCRIPT") | crontab -

# الصيانة الأسبوعية يوم الأحد الساعة 3 صباحاً
(crontab -l 2>/dev/null; echo "0 3 * * 0 $MAINTENANCE_CRON_SCRIPT") | crontab -

# تنظيف السجلات يومياً الساعة 4 صباحاً
(crontab -l 2>/dev/null; echo "0 4 * * * find $APP_DIR/logs -name '*.log' -mtime +30 -delete 2>/dev/null || true") | crontab -

echo "✅ تم إضافة المهام إلى crontab"

# عرض المهام المضافة
echo ""
echo "📋 المهام المضافة إلى crontab:"
echo "=================================="
crontab -l | grep -E "(backup|maintenance|cleanup)" || echo "لا توجد مهام"

echo ""
echo "🎉 تم إعداد النسخ الاحتياطي التلقائي بنجاح!"
echo ""
echo "📋 جدول المهام:"
echo "  📅 النسخ الاحتياطي: يومياً الساعة 2:00 صباحاً"
echo "  🔧 الصيانة: أسبوعياً يوم الأحد الساعة 3:00 صباحاً"
echo "  🧹 تنظيف السجلات: يومياً الساعة 4:00 صباحاً"
echo ""
echo "📁 الملفات:"
echo "  النسخ الاحتياطي: $APP_DIR/backups/"
echo "  السجلات: $APP_DIR/logs/"
echo "  سكريبت النسخ الاحتياطي: $BACKUP_CRON_SCRIPT"
echo "  سكريبت الصيانة: $MAINTENANCE_CRON_SCRIPT"
echo ""
echo "🔧 أوامر مفيدة:"
echo "  crontab -l                    # عرض المهام"
echo "  crontab -r                    # حذف جميع المهام"
echo "  tail -f logs/backup-cron.log  # متابعة سجلات النسخ الاحتياطي"
echo "  tail -f logs/maintenance-cron.log # متابعة سجلات الصيانة"
echo ""
echo "⚠️ ملاحظات مهمة:"
echo "  - تأكد من أن النظام يعمل في الأوقات المحددة"
echo "  - يمكن تعديل الأوقات بتعديل crontab: crontab -e"
echo "  - السجلات القديمة تحذف تلقائياً بعد 30 يوم"
echo ""
echo "💡 لإزالة المهام التلقائية:"
echo "  crontab -r"