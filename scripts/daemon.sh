#!/bin/bash

# سكريبت التشغيل في الخلفية لنظام إدارة المراسلات

# إعدادات
APP_NAME="correspondence-system"
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PID_FILE="$APP_DIR/logs/app.pid"
LOG_FILE="$APP_DIR/logs/daemon.log"
NODE_ENV=${NODE_ENV:-production}

# إنشاء مجلد السجلات
mkdir -p "$APP_DIR/logs"

# دالة تسجيل الرسائل
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# دالة فحص حالة التطبيق
check_status() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo "✅ التطبيق يعمل (PID: $PID)"
            return 0
        else
            echo "❌ التطبيق متوقف (PID: $PID - غير صحيح)"
            rm -f "$PID_FILE"
            return 1
        fi
    else
        echo "❌ التطبيق متوقف (لا يوجد PID)"
        return 1
    fi
}

# دالة بدء التطبيق
start_app() {
    log_message "بدء تشغيل التطبيق..."
    
    if check_status > /dev/null 2>&1; then
        echo "⚠️ التطبيق يعمل بالفعل"
        return 1
    fi
    
    # الانتقال لمجلد التطبيق
    cd "$APP_DIR" || exit 1
    
    # تشغيل التطبيق في الخلفية
    nohup npm run server > "$LOG_FILE" 2>&1 &
    PID=$!
    
    # حفظ PID
    echo "$PID" > "$PID_FILE"
    
    # انتظار قليل للتأكد من بدء التطبيق
    sleep 2
    
    if check_status > /dev/null 2>&1; then
        log_message "تم بدء التطبيق بنجاح (PID: $PID)"
        echo "✅ تم بدء التطبيق بنجاح"
        echo "📊 PID: $PID"
        echo "📝 السجلات: $LOG_FILE"
        echo "🔧 الخادم: http://localhost:5000"
        return 0
    else
        log_message "فشل في بدء التطبيق"
        echo "❌ فشل في بدء التطبيق"
        rm -f "$PID_FILE"
        return 1
    fi
}

# دالة إيقاف التطبيق
stop_app() {
    log_message "إيقاف التطبيق..."
    
    if [ ! -f "$PID_FILE" ]; then
        echo "⚠️ التطبيق متوقف بالفعل"
        return 0
    fi
    
    PID=$(cat "$PID_FILE")
    
    if ! ps -p "$PID" > /dev/null 2>&1; then
        echo "⚠️ التطبيق متوقف بالفعل"
        rm -f "$PID_FILE"
        return 0
    fi
    
    # إرسال إشارة الإيقاف
    kill "$PID" 2>/dev/null
    
    # انتظار قليل للإيقاف
    sleep 3
    
    # التحقق من الإيقاف
    if ps -p "$PID" > /dev/null 2>&1; then
        log_message "إجبار إيقاف التطبيق (PID: $PID)"
        echo "⚠️ إجبار إيقاف التطبيق..."
        kill -9 "$PID" 2>/dev/null
        sleep 1
    fi
    
    # حذف ملف PID
    rm -f "$PID_FILE"
    
    log_message "تم إيقاف التطبيق"
    echo "✅ تم إيقاف التطبيق"
}

# دالة إعادة تشغيل التطبيق
restart_app() {
    log_message "إعادة تشغيل التطبيق..."
    echo "🔄 إعادة تشغيل التطبيق..."
    
    stop_app
    sleep 2
    start_app
}

# دالة عرض السجلات
show_logs() {
    if [ -f "$LOG_FILE" ]; then
        echo "📝 عرض آخر 50 سطر من السجلات:"
        echo "=================================="
        tail -50 "$LOG_FILE"
    else
        echo "❌ ملف السجلات غير موجود"
    fi
}

# دالة عرض الإحصائيات
show_stats() {
    echo "📊 إحصائيات التطبيق:"
    echo "===================="
    
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo "✅ الحالة: يعمل"
            echo "🆔 PID: $PID"
            echo "⏱️ وقت التشغيل: $(ps -o etime= -p "$PID")"
            echo "💾 استخدام الذاكرة: $(ps -o rss= -p "$PID" | awk '{print $1/1024 " MB"}')"
            echo "💻 استخدام CPU: $(ps -o %cpu= -p "$PID")%"
        else
            echo "❌ الحالة: متوقف"
        fi
    else
        echo "❌ الحالة: متوقف"
    fi
    
    echo ""
    echo "📁 معلومات النظام:"
    echo "المجلد: $APP_DIR"
    echo "المساحة المستخدمة: $(df . | tail -1 | awk '{print $5}')"
    echo "المساحة المتاحة: $(df . | tail -1 | awk '{print $4}')"
    
    if [ -f "$LOG_FILE" ]; then
        echo ""
        echo "📝 معلومات السجلات:"
        echo "حجم السجل: $(du -h "$LOG_FILE" | cut -f1)"
        echo "آخر تعديل: $(stat -c %y "$LOG_FILE")"
    fi
}

# دالة عرض المساعدة
show_help() {
    echo "استخدام: $0 {start|stop|restart|status|logs|stats|help}"
    echo ""
    echo "الأوامر المتاحة:"
    echo "  start     - بدء تشغيل التطبيق"
    echo "  stop      - إيقاف التطبيق"
    echo "  restart   - إعادة تشغيل التطبيق"
    echo "  status    - عرض حالة التطبيق"
    echo "  logs      - عرض السجلات"
    echo "  stats     - عرض الإحصائيات"
    echo "  help      - عرض هذه المساعدة"
    echo ""
    echo "أمثلة:"
    echo "  $0 start"
    echo "  $0 status"
    echo "  $0 logs"
}

# دالة فحص المتطلبات
check_requirements() {
    # التحقق من وجود Node.js
    if ! command -v node &> /dev/null; then
        echo "❌ Node.js غير مثبت"
        return 1
    fi
    
    # التحقق من وجود npm
    if ! command -v npm &> /dev/null; then
        echo "❌ npm غير مثبت"
        return 1
    fi
    
    # التحقق من وجود package.json
    if [ ! -f "$APP_DIR/package.json" ]; then
        echo "❌ ملف package.json غير موجود"
        return 1
    fi
    
    return 0
}

# دالة التنظيف عند الإنهاء
cleanup() {
    log_message "تنظيف عند الإنهاء..."
    rm -f "$PID_FILE"
}

# تسجيل معالج الإنهاء
trap cleanup EXIT

# التحقق من المتطلبات
if ! check_requirements; then
    exit 1
fi

# معالجة الأوامر
case "$1" in
    start)
        start_app
        ;;
    stop)
        stop_app
        ;;
    restart)
        restart_app
        ;;
    status)
        check_status
        ;;
    logs)
        show_logs
        ;;
    stats)
        show_stats
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        echo "❌ أمر غير صحيح: $1"
        echo ""
        show_help
        exit 1
        ;;
esac

exit $?