#!/bin/bash

# سكريبت النسخ الاحتياطي لنظام إدارة المراسلات

# إعدادات النسخ الاحتياطي
BACKUP_DIR="./backups"
DB_FILE="./server/database/correspondence.db"
UPLOADS_DIR="./server/uploads"
RETENTION_DAYS=30

# إنشاء مجلد النسخ الاحتياطي
mkdir -p "$BACKUP_DIR"

# الحصول على التاريخ الحالي
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="correspondence_backup_$DATE"

echo "🔄 بدء النسخ الاحتياطي: $BACKUP_NAME"

# إنشاء مجلد النسخ الاحتياطي
BACKUP_PATH="$BACKUP_DIR/$BACKUP_NAME"
mkdir -p "$BACKUP_PATH"

# نسخ قاعدة البيانات
if [ -f "$DB_FILE" ]; then
    echo "🗄️ نسخ قاعدة البيانات..."
    cp "$DB_FILE" "$BACKUP_PATH/database.db"
    echo "✅ تم نسخ قاعدة البيانات"
else
    echo "⚠️ قاعدة البيانات غير موجودة"
fi

# نسخ مجلد الملفات
if [ -d "$UPLOADS_DIR" ]; then
    echo "📁 نسخ مجلد الملفات..."
    cp -r "$UPLOADS_DIR" "$BACKUP_PATH/"
    echo "✅ تم نسخ مجلد الملفات"
else
    echo "⚠️ مجلد الملفات غير موجود"
fi

# إنشاء ملف معلومات النسخ الاحتياطي
INFO_FILE="$BACKUP_PATH/backup_info.txt"
echo "معلومات النسخ الاحتياطي" > "$INFO_FILE"
echo "========================" >> "$INFO_FILE"
echo "التاريخ: $(date)" >> "$INFO_FILE"
echo "المجلد: $(pwd)" >> "$INFO_FILE"
echo "حجم قاعدة البيانات: $(du -h "$DB_FILE" 2>/dev/null | cut -f1 || echo 'غير متوفر')" >> "$INFO_FILE"
echo "حجم الملفات: $(du -sh "$UPLOADS_DIR" 2>/dev/null | cut -f1 || echo 'غير متوفر')" >> "$INFO_FILE"
echo "إجمالي الحجم: $(du -sh "$BACKUP_PATH" | cut -f1)" >> "$INFO_FILE"

# ضغط النسخ الاحتياطي
echo "🗜️ ضغط النسخ الاحتياطي..."
cd "$BACKUP_DIR"
tar -czf "${BACKUP_NAME}.tar.gz" "$BACKUP_NAME"
cd - > /dev/null

# حذف المجلد غير المضغوط
rm -rf "$BACKUP_PATH"

echo "✅ تم إنشاء النسخ الاحتياطي: $BACKUP_DIR/${BACKUP_NAME}.tar.gz"

# حذف النسخ الاحتياطية القديمة
echo "🧹 حذف النسخ الاحتياطية القديمة (أكثر من $RETENTION_DAYS يوم)..."
find "$BACKUP_DIR" -name "*.tar.gz" -type f -mtime +$RETENTION_DAYS -delete

# عرض إحصائيات النسخ الاحتياطي
echo ""
echo "📊 إحصائيات النسخ الاحتياطي:"
echo "📁 مجلد النسخ الاحتياطي: $BACKUP_DIR"
echo "📦 عدد النسخ الاحتياطية: $(find "$BACKUP_DIR" -name "*.tar.gz" | wc -l)"
echo "💾 المساحة المستخدمة: $(du -sh "$BACKUP_DIR" | cut -f1)"
echo "🗓️ آخر نسخ احتياطي: $(ls -t "$BACKUP_DIR"/*.tar.gz 2>/dev/null | head -1 | xargs basename 2>/dev/null || echo 'لا يوجد')"

echo ""
echo "🎉 تم إكمال النسخ الاحتياطي بنجاح!"