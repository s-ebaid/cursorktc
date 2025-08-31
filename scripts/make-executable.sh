#!/bin/bash

# سكريبت لجعل جميع السكريبتات قابلة للتنفيذ

echo "🔧 جعل جميع السكريبتات قابلة للتنفيذ..."

# إعدادات
SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "$SCRIPTS_DIR/.." && pwd)"

echo "📁 مجلد السكريبتات: $SCRIPTS_DIR"
echo "📁 مجلد التطبيق: $APP_DIR"

# التحقق من وجود مجلد السكريبتات
if [ ! -d "$SCRIPTS_DIR" ]; then
    echo "❌ مجلد السكريبتات غير موجود: $SCRIPTS_DIR"
    exit 1
fi

# قائمة السكريبتات
SCRIPTS=(
    "install.sh"
    "start.sh"
    "backup.sh"
    "maintenance.sh"
    "daemon.sh"
    "test.sh"
    "update.sh"
    "setup-cron.sh"
    "remove-cron.sh"
    "remove-autostart.sh"
    "autostart.sh"
    "check-system.sh"
    "quick-help.sh"
    "make-executable.sh"
)

echo ""
echo "📋 السكريبتات الموجودة:"
echo "========================"

# عرض السكريبتات الموجودة
for script in "${SCRIPTS[@]}"; do
    script_path="$SCRIPTS_DIR/$script"
    if [ -f "$script_path" ]; then
        if [ -x "$script_path" ]; then
            echo "✅ $script (قابل للتنفيذ)"
        else
            echo "❌ $script (غير قابل للتنفيذ)"
        fi
    else
        echo "⚠️ $script (غير موجود)"
    fi
done

echo ""
echo "🔧 جعل السكريبتات قابلة للتنفيذ..."

# جعل السكريبتات قابلة للتنفيذ
for script in "${SCRIPTS[@]}"; do
    script_path="$SCRIPTS_DIR/$script"
    if [ -f "$script_path" ]; then
        if chmod +x "$script_path" 2>/dev/null; then
            echo "✅ تم جعل $script قابل للتنفيذ"
        else
            echo "❌ فشل في جعل $script قابل للتنفيذ"
        fi
    fi
done

echo ""
echo "🔍 التحقق من النتيجة..."

# التحقق من النتيجة
executable_count=0
total_count=0

for script in "${SCRIPTS[@]}"; do
    script_path="$SCRIPTS_DIR/$script"
    if [ -f "$script_path" ]; then
        total_count=$((total_count + 1))
        if [ -x "$script_path" ]; then
            executable_count=$((executable_count + 1))
        fi
    fi
done

echo ""
echo "📊 ملخص النتيجة:"
echo "=================="
echo "✅ قابل للتنفيذ: $executable_count"
echo "❌ غير قابل للتنفيذ: $((total_count - executable_count))"
echo "📁 إجمالي الملفات: $total_count"

if [ $executable_count -eq $total_count ]; then
    echo ""
    echo "🎉 تم جعل جميع السكريبتات قابلة للتنفيذ بنجاح!"
else
    echo ""
    echo "⚠️ بعض السكريبتات لم تصبح قابلة للتنفيذ"
    echo "💡 تحقق من الصلاحيات: ls -la $SCRIPTS_DIR/"
fi

echo ""
echo "🔧 اختبار السكريبتات:"
echo "======================"

# اختبار بعض السكريبتات الأساسية
test_scripts=(
    "install.sh"
    "start.sh"
    "quick-help.sh"
)

for script in "${test_scripts[@]}"; do
    script_path="$SCRIPTS_DIR/$script"
    if [ -f "$script_path" ] && [ -x "$script_path" ]; then
        echo "🧪 اختبار $script..."
        if timeout 5s "$script_path" --help > /dev/null 2>&1 || timeout 5s "$script_path" -h > /dev/null 2>&1 || timeout 5s "$script_path" help > /dev/null 2>&1; then
            echo "✅ $script يعمل بشكل صحيح"
        else
            echo "⚠️ $script قد يحتاج إلى معاملات"
        fi
    fi
done

echo ""
echo "📋 أوامر مفيدة:"
echo "================"
echo "🔧 لجعل سكريبت واحد قابل للتنفيذ:"
echo "   chmod +x scripts/script-name.sh"
echo ""
echo "🔍 لعرض صلاحيات السكريبتات:"
echo "   ls -la scripts/"
echo ""
echo "🧪 لاختبار سكريبت:"
echo "   ./scripts/script-name.sh"
echo ""
echo "📖 لعرض المساعدة:"
echo "   ./scripts/quick-help.sh"
echo ""
echo "🔍 لفحص النظام:"
echo "   ./scripts/check-system.sh"
echo ""
echo "💡 نصائح:"
echo "  - استخدم Tab لإكمال أسماء السكريبتات"
echo "  - استخدم ./scripts/script-name.sh لتشغيل السكريبتات"
echo "  - استخدم --help أو -h للمساعدة (إذا كان مدعوماً)"
echo ""
echo "🎯 السكريبتات الرئيسية:"
echo "  🚀 install.sh      - التثبيت"
echo "  🚀 start.sh        - التشغيل"
echo "  🔧 maintenance.sh  - الصيانة"
echo "  💾 backup.sh       - النسخ الاحتياطي"
echo "  🧪 test.sh         - الاختبار"
echo "  🔍 check-system.sh - فحص النظام"
echo "  📚 quick-help.sh   - المساعدة السريعة"