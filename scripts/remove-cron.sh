#!/bin/bash

# سكريبت إزالة المهام التلقائية لنظام إدارة المراسلات

echo "🗑️ إزالة المهام التلقائية..."

# إعدادات
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# التحقق من وجود crontab
if ! crontab -l > /dev/null 2>&1; then
    echo "⚠️ لا توجد مهام crontab"
    exit 0
fi

# عرض المهام الحالية
echo "📋 المهام الحالية في crontab:"
echo "================================"
crontab -l

echo ""
echo "🔍 البحث عن مهام نظام إدارة المراسلات..."

# البحث عن المهام المتعلقة بالنظام
CORRESPONDENCE_TASKS=$(crontab -l | grep -E "(backup|maintenance|cleanup|$APP_DIR)" || true)

if [ -n "$CORRESPONDENCE_TASKS" ]; then
    echo "📋 المهام المتعلقة بنظام إدارة المراسلات:"
    echo "=========================================="
    echo "$CORRESPONDENCE_TASKS"
    
    echo ""
    read -p "هل تريد إزالة هذه المهام؟ (y/N): " -n 1 -r
    echo
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # إزالة المهام المتعلقة بالنظام
        crontab -l | grep -v -E "(backup|maintenance|cleanup|$APP_DIR)" | crontab -
        
        echo "✅ تم إزالة المهام المتعلقة بنظام إدارة المراسلات"
        
        # عرض المهام المتبقية
        echo ""
        echo "📋 المهام المتبقية في crontab:"
        echo "================================"
        if crontab -l > /dev/null 2>&1; then
            crontab -l
        else
            echo "لا توجد مهام متبقية"
        fi
    else
        echo "❌ تم إلغاء العملية"
        exit 0
    fi
else
    echo "✅ لا توجد مهام متعلقة بنظام إدارة المراسلات"
fi

# حذف ملفات السكريبتات التلقائية
echo ""
echo "🗑️ حذف ملفات السكريبتات التلقائية..."

BACKUP_CRON_SCRIPT="$APP_DIR/scripts/backup-cron.sh"
MAINTENANCE_CRON_SCRIPT="$APP_DIR/scripts/maintenance-cron.sh"

if [ -f "$BACKUP_CRON_SCRIPT" ]; then
    rm -f "$BACKUP_CRON_SCRIPT"
    echo "✅ تم حذف: $BACKUP_CRON_SCRIPT"
else
    echo "⚠️ الملف غير موجود: $BACKUP_CRON_SCRIPT"
fi

if [ -f "$MAINTENANCE_CRON_SCRIPT" ]; then
    rm -f "$MAINTENANCE_CRON_SCRIPT"
    echo "✅ تم حذف: $MAINTENANCE_CRON_SCRIPT"
else
    echo "⚠️ الملف غير موجود: $MAINTENANCE_CRON_SCRIPT"
fi

echo ""
echo "🎉 تم إزالة جميع المهام التلقائية بنجاح!"
echo ""
echo "📋 ملخص ما تم إزالته:"
echo "  - ✅ مهام crontab المتعلقة بالنظام"
echo "  - ✅ ملفات السكريبتات التلقائية"
echo ""
echo "⚠️ ملاحظات مهمة:"
echo "  - النسخ الاحتياطي والصيانة لن تتم تلقائياً"
echo "  - يمكنك تشغيلها يدوياً:"
echo "    ./scripts/backup.sh"
echo "    ./scripts/maintenance.sh"
echo ""
echo "💡 لإعادة إعداد المهام التلقائية:"
echo "  ./scripts/setup-cron.sh"
echo ""
echo "🔧 للتحقق من crontab:"
echo "  crontab -l"