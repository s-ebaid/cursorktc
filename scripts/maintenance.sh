#!/bin/bash

# سكريبت الصيانة لنظام إدارة المراسلات

echo "🔧 بدء صيانة نظام إدارة المراسلات..."

# إنشاء مجلد السجلات
mkdir -p logs

# دالة تسجيل الرسائل
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a logs/maintenance.log
}

log_message "بدء عملية الصيانة"

# 1. تنظيف الملفات المؤقتة
log_message "تنظيف الملفات المؤقتة..."
find . -name "*.tmp" -delete 2>/dev/null || true
find . -name "*.log" -mtime +30 -delete 2>/dev/null || true
find . -name "*.cache" -delete 2>/dev/null || true

# 2. تنظيف مجلد node_modules غير المستخدمة
log_message "تنظيف مجلدات node_modules غير المستخدمة..."
if [ -d "node_modules" ] && [ ! -f "package.json" ]; then
    rm -rf node_modules
    log_message "تم حذف node_modules الرئيسي"
fi

# 3. تنظيف مجلد uploads
log_message "تنظيف مجلد الملفات..."
if [ -d "server/uploads" ]; then
    # حذف الملفات المؤقتة
    find server/uploads -name "*.tmp" -delete 2>/dev/null || true
    
    # حذف الملفات القديمة (أكثر من 90 يوم)
    find server/uploads -type f -mtime +90 -delete 2>/dev/null || true
    
    # حذف المجلدات الفارغة
    find server/uploads -type d -empty -delete 2>/dev/null || true
fi

# 4. تنظيف قاعدة البيانات
log_message "تنظيف قاعدة البيانات..."
if [ -f "server/database/correspondence.db" ]; then
    cd server
    node -e "
    const sqlite3 = require('sqlite3').verbose();
    const db = new sqlite3.Database('./database/correspondence.db');
    
    // تنظيف السجلات القديمة (أكثر من 1 سنة)
    db.run('DELETE FROM activity_log WHERE created_at < datetime(\"now\", \"-1 year\")', function(err) {
        if (err) {
            console.error('فشل في تنظيف سجل النشاطات:', err);
        } else {
            console.log('تم تنظيف سجل النشاطات');
        }
    });
    
    // تنظيف الإشعارات المقروءة القديمة (أكثر من 6 أشهر)
    db.run('DELETE FROM notifications WHERE is_read = 1 AND created_at < datetime(\"now\", \"-6 months\")', function(err) {
        if (err) {
            console.error('فشل في تنظيف الإشعارات:', err);
        } else {
            console.log('تم تنظيف الإشعارات');
        }
    });
    
    // تحسين قاعدة البيانات
    db.run('VACUUM', function(err) {
        if (err) {
            console.error('فشل في تحسين قاعدة البيانات:', err);
        } else {
            console.log('تم تحسين قاعدة البيانات');
        }
        db.close();
    });
    "
    cd ..
fi

# 5. فحص صحة الملفات
log_message "فحص صحة الملفات..."
if [ -d "server/uploads" ]; then
    # فحص الملفات التالفة
    find server/uploads -type f -size 0 -delete 2>/dev/null || true
    
    # فحص الروابط المكسورة
    find server/uploads -type l ! -exec test -e {} \; -delete 2>/dev/null || true
fi

# 6. تنظيف السجلات
log_message "تنظيف السجلات..."
if [ -d "logs" ]; then
    # حذف السجلات القديمة (أكثر من 30 يوم)
    find logs -name "*.log" -mtime +30 -delete 2>/dev/null || true
    
    # ضغط السجلات الكبيرة
    find logs -name "*.log" -size +10M -exec gzip {} \; 2>/dev/null || true
fi

# 7. فحص المساحة المتاحة
log_message "فحص المساحة المتاحة..."
DISK_USAGE=$(df . | tail -1 | awk '{print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -gt 80 ]; then
    log_message "⚠️ تحذير: المساحة المتاحة منخفضة ($DISK_USAGE%)"
    
    # حذف النسخ الاحتياطية القديمة
    if [ -d "backups" ]; then
        find backups -name "*.tar.gz" -mtime +7 -delete 2>/dev/null || true
        log_message "تم حذف النسخ الاحتياطية القديمة"
    fi
    
    # تنظيف الملفات الكبيرة
    find . -type f -size +100M -exec ls -lh {} \; 2>/dev/null | head -10
fi

# 8. فحص التبعيات
log_message "فحص التبعيات..."
if [ -f "package.json" ]; then
    npm audit --audit-level=moderate 2>/dev/null || true
fi

# 9. إنشاء تقرير الصيانة
log_message "إنشاء تقرير الصيانة..."
REPORT_FILE="logs/maintenance_report_$(date +%Y%m%d_%H%M%S).txt"

echo "تقرير الصيانة - $(date)" > "$REPORT_FILE"
echo "================================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "📊 معلومات النظام:" >> "$REPORT_FILE"
echo "المجلد: $(pwd)" >> "$REPORT_FILE"
echo "المساحة المستخدمة: $(df . | tail -1 | awk '{print $5}')" >> "$REPORT_FILE"
echo "المساحة المتاحة: $(df . | tail -1 | awk '{print $4}')" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "🗄️ قاعدة البيانات:" >> "$REPORT_FILE"
if [ -f "server/database/correspondence.db" ]; then
    echo "الحجم: $(du -h server/database/correspondence.db | cut -f1)" >> "$REPORT_FILE"
    echo "آخر تعديل: $(stat -c %y server/database/correspondence.db)" >> "$REPORT_FILE"
else
    echo "غير موجودة" >> "$REPORT_FILE"
fi
echo "" >> "$REPORT_FILE"

echo "📁 الملفات:" >> "$REPORT_FILE"
if [ -d "server/uploads" ]; then
    echo "عدد الملفات: $(find server/uploads -type f | wc -l)" >> "$REPORT_FILE"
    echo "الحجم الإجمالي: $(du -sh server/uploads | cut -f1)" >> "$REPORT_FILE"
else
    echo "مجلد الملفات غير موجود" >> "$REPORT_FILE"
fi
echo "" >> "$REPORT_FILE"

echo "📦 التبعيات:" >> "$REPORT_FILE"
if [ -d "node_modules" ]; then
    echo "التبعيات الرئيسية: $(ls node_modules | wc -l)" >> "$REPORT_FILE"
fi
if [ -d "server/node_modules" ]; then
    echo "تبعيات الخادم: $(ls server/node_modules | wc -l)" >> "$REPORT_FILE"
fi
if [ -d "client/node_modules" ]; then
    echo "تبعيات العميل: $(ls client/node_modules | wc -l)" >> "$REPORT_FILE"
fi
echo "" >> "$REPORT_FILE"

echo "🔧 العمليات المنجزة:" >> "$REPORT_FILE"
echo "- تنظيف الملفات المؤقتة" >> "$REPORT_FILE"
echo "- تنظيف مجلد الملفات" >> "$REPORT_FILE"
echo "- تنظيف قاعدة البيانات" >> "$REPORT_FILE"
echo "- تنظيف السجلات" >> "$REPORT_FILE"
echo "- فحص المساحة المتاحة" >> "$REPORT_FILE"
echo "- فحص التبعيات" >> "$REPORT_FILE"

log_message "تم إنشاء تقرير الصيانة: $REPORT_FILE"

# 10. عرض ملخص الصيانة
echo ""
echo "🎉 تم إكمال الصيانة بنجاح!"
echo ""
echo "📋 ملخص الصيانة:"
echo "🗄️ قاعدة البيانات: تم تنظيفها وتحسينها"
echo "📁 الملفات: تم تنظيفها"
echo "📦 التبعيات: تم فحصها"
echo "📊 المساحة: تم فحصها"
echo "📝 التقرير: $REPORT_FILE"
echo ""
echo "🔧 للوصول للتقرير:"
echo "   cat $REPORT_FILE"
echo ""
echo "📊 لعرض السجلات:"
echo "   tail -f logs/maintenance.log"

log_message "انتهاء عملية الصيانة"