#!/bin/bash

# سكريبت التشغيل السريع لنظام إدارة المراسلات

echo "🚀 التشغيل السريع لنظام إدارة المراسلات..."
echo "=========================================="
echo ""

# إعدادات
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="$APP_DIR/scripts"
BASE_URL="http://localhost:5000"

# ألوان للطباعة
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# دالة طباعة الرسائل
print_status() {
    local status=$1
    local message=$2
    
    if [ "$status" = "PASS" ]; then
        echo -e "${GREEN}✅ $message${NC}"
    elif [ "$status" = "FAIL" ]; then
        echo -e "${RED}❌ $message${NC}"
    elif [ "$status" = "INFO" ]; then
        echo -e "${BLUE}ℹ️ $message${NC}"
    elif [ "$status" = "WARN" ]; then
        echo -e "${YELLOW}⚠️ $message${NC}"
    fi
}

# دالة فحص سريع
quick_check() {
    print_status "INFO" "فحص سريع للنظام..."
    
    # فحص Node.js
    if ! command -v node &> /dev/null; then
        print_status "FAIL" "Node.js غير مثبت"
        return 1
    fi
    
    # فحص npm
    if ! command -v npm &> /dev/null; then
        print_status "FAIL" "npm غير مثبت"
        return 1
    fi
    
    # فحص الملفات الأساسية
    if [ ! -f "$APP_DIR/package.json" ]; then
        print_status "FAIL" "ملف package.json غير موجود"
        return 1
    fi
    
    if [ ! -f "$APP_DIR/server/package.json" ]; then
        print_status "FAIL" "ملف server/package.json غير موجود"
        return 1
    fi
    
    if [ ! -f "$APP_DIR/client/package.json" ]; then
        print_status "FAIL" "ملف client/package.json غير موجود"
        return 1
    fi
    
    print_status "PASS" "الفحص السريع ناجح"
    return 0
}

# دالة تثبيت سريع
quick_install() {
    print_status "INFO" "تثبيت سريع للتبعيات..."
    
    # تثبيت التبعيات الرئيسية
    if [ ! -d "$APP_DIR/node_modules" ]; then
        print_status "INFO" "تثبيت التبعيات الرئيسية..."
        cd "$APP_DIR"
        npm install
        cd - > /dev/null
    fi
    
    # تثبيت تبعيات الخادم
    if [ ! -d "$APP_DIR/server/node_modules" ]; then
        print_status "INFO" "تثبيت تبعيات الخادم..."
        cd "$APP_DIR/server"
        npm install
        cd - > /dev/null
    fi
    
    # تثبيت تبعيات العميل
    if [ ! -d "$APP_DIR/client/node_modules" ]; then
        print_status "INFO" "تثبيت تبعيات العميل..."
        cd "$APP_DIR/client"
        npm install
        cd - > /dev/null
    fi
    
    print_status "PASS" "تم تثبيت جميع التبعيات"
}

# دالة إنشاء المجلدات
create_directories() {
    print_status "INFO" "إنشاء المجلدات المطلوبة..."
    
    mkdir -p "$APP_DIR/server/uploads/attachments"
    mkdir -p "$APP_DIR/server/uploads/documents"
    mkdir -p "$APP_DIR/server/database"
    mkdir -p "$APP_DIR/logs"
    mkdir -p "$APP_DIR/backups"
    
    print_status "PASS" "تم إنشاء جميع المجلدات"
}

# دالة إنشاء ملف .env
create_env() {
    if [ ! -f "$APP_DIR/.env" ]; then
        print_status "INFO" "إنشاء ملف .env..."
        
        if [ -f "$APP_DIR/.env.example" ]; then
            cp "$APP_DIR/.env.example" "$APP_DIR/.env"
            print_status "PASS" "تم إنشاء ملف .env من .env.example"
        else
            print_status "WARN" "ملف .env.example غير موجود"
        fi
    fi
}

# دالة تهيئة قاعدة البيانات
init_database() {
    print_status "INFO" "تهيئة قاعدة البيانات..."
    
    if [ -f "$APP_DIR/server/database/init.js" ]; then
        cd "$APP_DIR/server"
        if node -e "
        const { initDatabase } = require('./database/init');
        initDatabase().then(() => {
            console.log('تم تهيئة قاعدة البيانات بنجاح');
            process.exit(0);
        }).catch(err => {
            console.error('فشل في تهيئة قاعدة البيانات:', err);
            process.exit(1);
        });
        " > /dev/null 2>&1; then
            print_status "PASS" "تم تهيئة قاعدة البيانات"
        else
            print_status "FAIL" "فشل في تهيئة قاعدة البيانات"
            return 1
        fi
        cd - > /dev/null
    else
        print_status "FAIL" "ملف تهيئة قاعدة البيانات غير موجود"
        return 1
    fi
}

# دالة تشغيل النظام
start_system() {
    print_status "INFO" "بدء تشغيل النظام..."
    
    # الانتقال لمجلد التطبيق
    cd "$APP_DIR"
    
    # تشغيل النظام
    print_status "INFO" "تشغيل النظام... (اضغط Ctrl+C للإيقاف)"
    echo ""
    echo "🌐 الوصول للتطبيق:"
    echo "  📱 العميل: http://localhost:3000"
    echo "  🔧 الخادم: http://localhost:5000"
    echo "  📊 API الصحة: http://localhost:5000/api/health"
    echo ""
    echo "👤 المستخدم الافتراضي:"
    echo "  اسم المستخدم: admin"
    echo "  كلمة المرور: admin123"
    echo ""
    echo "⏹️ اضغط Ctrl+C لإيقاف التطبيق"
    echo ""
    
    # تشغيل النظام
    npm run dev
}

# دالة التشغيل التلقائي
auto_start() {
    print_status "INFO" "بدء التشغيل التلقائي..."
    
    # فحص سريع
    if ! quick_check; then
        print_status "FAIL" "فشل في الفحص السريع"
        return 1
    fi
    
    # إنشاء المجلدات
    create_directories
    
    # إنشاء ملف .env
    create_env
    
    # تثبيت سريع
    quick_install
    
    # تهيئة قاعدة البيانات
    if ! init_database; then
        print_status "FAIL" "فشل في تهيئة قاعدة البيانات"
        return 1
    fi
    
    # تشغيل النظام
    start_system
}

# دالة التشغيل اليدوي
manual_start() {
    print_status "INFO" "بدء التشغيل اليدوي..."
    
    # فحص سريع
    if ! quick_check; then
        print_status "FAIL" "فشل في الفحص السريع"
        return 1
    fi
    
    # إنشاء المجلدات
    create_directories
    
    # إنشاء ملف .env
    create_env
    
    # تثبيت سريع
    quick_install
    
    # تهيب قاعدة البيانات
    if ! init_database; then
        print_status "FAIL" "فشل في تهيئة قاعدة البيانات"
        return 1
    fi
    
    print_status "PASS" "تم إعداد النظام بنجاح!"
    echo ""
    echo "🚀 لتشغيل النظام:"
    echo "  npm run dev"
    echo ""
    echo "🔧 أوامر مفيدة:"
    echo "  npm run server       # تشغيل الخادم فقط"
    echo "  npm run client       # تشغيل العميل فقط"
    echo "  ./scripts/start.sh   # تشغيل كامل"
    echo ""
    echo "📖 للمساعدة:"
    echo "  ./scripts/quick-help.sh"
    echo "  cat README.md"
}

# دالة عرض المساعدة
show_help() {
    echo "استخدام: $0 [خيار]"
    echo ""
    echo "الخيارات المتاحة:"
    echo "  auto     - التشغيل التلقائي (افتراضي)"
    echo "  manual   - الإعداد اليدوي"
    echo "  check    - فحص سريع فقط"
    echo "  help     - عرض هذه المساعدة"
    echo ""
    echo "أمثلة:"
    echo "  $0              # التشغيل التلقائي"
    echo "  $0 auto         # التشغيل التلقائي"
    echo "  $0 manual       # الإعداد اليدوي"
    echo "  $0 check        # فحص سريع"
    echo ""
    echo "💡 نصائح:"
    echo "  - استخدم 'auto' للتشغيل السريع"
    echo "  - استخدم 'manual' للإعداد اليدوي"
    echo "  - استخدم 'check' للفحص السريع"
}

# دالة رئيسية
main() {
    local mode=${1:-auto}
    
    case "$mode" in
        auto)
            auto_start
            ;;
        manual)
            manual_start
            ;;
        check)
            quick_check
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            echo "❌ خيار غير صحيح: $mode"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# تشغيل السكريبت
main "$@"