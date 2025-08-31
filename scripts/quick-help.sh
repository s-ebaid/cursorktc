#!/bin/bash

# ملف المساعدة السريع لنظام إدارة المراسلات

echo "📚 المساعدة السريعة لنظام إدارة المراسلات"
echo "=========================================="
echo ""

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
    
    if [ "$status" = "TITLE" ]; then
        echo -e "${BLUE}📖 $message${NC}"
    elif [ "$status" = "SUBTITLE" ]; then
        echo -e "${GREEN}  • $message${NC}"
    elif [ "$status" = "COMMAND" ]; then
        echo -e "${YELLOW}    $ $message${NC}"
    elif [ "$status" = "INFO" ]; then
        echo -e "${BLUE}    ℹ️ $message${NC}"
    fi
}

# دالة عرض المساعدة العامة
show_general_help() {
    print_status "TITLE" "المساعدة العامة"
    echo ""
    
    print_status "SUBTITLE" "التشغيل السريع"
    print_status "COMMAND" "./scripts/quick-start.sh"
    print_status "INFO" "تشغيل تلقائي كامل للنظام"
    echo ""
    
    print_status "SUBTITLE" "التشغيل اليدوي"
    print_status "COMMAND" "./scripts/quick-start.sh manual"
    print_status "INFO" "إعداد النظام بدون تشغيل"
    echo ""
    
    print_status "SUBTITLE" "الفحص السريع"
    print_status "COMMAND" "./scripts/quick-start.sh check"
    print_status "INFO" "فحص سريع للنظام"
    echo ""
    
    print_status "SUBTITLE" "عرض المساعدة"
    print_status "COMMAND" "./scripts/quick-help.sh"
    print_status "INFO" "عرض هذه المساعدة"
    echo ""
}

# دالة عرض أوامر التشغيل
show_startup_commands() {
    print_status "TITLE" "أوامر التشغيل"
    echo ""
    
    print_status "SUBTITLE" "تشغيل كامل (الخادم + العميل)"
    print_status "COMMAND" "npm run dev"
    print_status "INFO" "تشغيل النظام بالكامل"
    echo ""
    
    print_status "SUBTITLE" "تشغيل الخادم فقط"
    print_status "COMMAND" "npm run server"
    print_status "INFO" "تشغيل الخادم على المنفذ 5000"
    echo ""
    
    print_status "SUBTITLE" "تشغيل العميل فقط"
    print_status "COMMAND" "npm run client"
    print_status "INFO" "تشغيل العميل على المنفذ 3000"
    echo ""
    
    print_status "SUBTITLE" "تشغيل منفصل"
    print_status "COMMAND" "cd server && npm run dev"
    print_status "COMMAND" "cd client && npm start"
    print_status "INFO" "تشغيل كل جزء في terminal منفصل"
    echo ""
}

# دالة عرض أوامر الإدارة
show_admin_commands() {
    print_status "TITLE" "أوامر الإدارة"
    echo ""
    
    print_status "SUBTITLE" "تثبيت التبعيات"
    print_status "COMMAND" "npm install"
    print_status "COMMAND" "cd server && npm install"
    print_status "COMMAND" "cd client && npm install"
    echo ""
    
    print_status "SUBTITLE" "بناء التطبيق"
    print_status "COMMAND" "cd client && npm run build"
    print_status "INFO" "بناء نسخة الإنتاج"
    echo ""
    
    print_status "SUBTITLE" "اختبار النظام"
    print_status "COMMAND" "cd client && npm test"
    print_status "INFO" "تشغيل اختبارات العميل"
    echo ""
    
    print_status "SUBTITLE" "إعادة تشغيل قاعدة البيانات"
    print_status "COMMAND" "cd server && node database/init.js"
    print_status "INFO" "إعادة تهيئة قاعدة البيانات"
    echo ""
}

# دالة عرض معلومات الوصول
show_access_info() {
    print_status "TITLE" "معلومات الوصول"
    echo ""
    
    print_status "SUBTITLE" "واجهة المستخدم"
    print_status "INFO" "http://localhost:3000"
    echo ""
    
    print_status "SUBTITLE" "واجهة الخادم"
    print_status "INFO" "http://localhost:5000"
    echo ""
    
    print_status "SUBTITLE" "API الصحة"
    print_status "INFO" "http://localhost:5000/api/health"
    echo ""
    
    print_status "SUBTITLE" "المستخدم الافتراضي"
    print_status "INFO" "اسم المستخدم: admin"
    print_status "INFO" "كلمة المرور: admin123"
    echo ""
}

# دالة عرض هيكل المشروع
show_project_structure() {
    print_status "TITLE" "هيكل المشروع"
    echo ""
    
    print_status "SUBTITLE" "المجلدات الرئيسية"
    print_status "INFO" "server/     - الخادم (Node.js + Express)"
    print_status "INFO" "client/     - العميل (React + TypeScript)"
    print_status "INFO" "scripts/    - سكريبتات التشغيل"
    print_status "INFO" "docs/       - الوثائق"
    echo ""
    
    print_status "SUBTITLE" "ملفات التكوين"
    print_status "INFO" "package.json        - التبعيات الرئيسية"
    print_status "INFO" "server/package.json - تبعيات الخادم"
    print_status "INFO" "client/package.json - تبعيات العميل"
    print_status "INFO" ".env               - متغيرات البيئة"
    echo ""
    
    print_status "SUBTITLE" "قاعدة البيانات"
    print_status "INFO" "server/database/    - ملفات قاعدة البيانات"
    print_status "INFO" "server/uploads/     - الملفات المرفقة"
    echo ""
}

# دالة عرض استكشاف الأخطاء
show_troubleshooting() {
    print_status "TITLE" "استكشاف الأخطاء"
    echo ""
    
    print_status "SUBTITLE" "مشاكل شائعة"
    print_status "INFO" "المنفذ 3000 مشغول:"
    print_status "COMMAND" "lsof -ti:3000 | xargs kill -9"
    echo ""
    
    print_status "INFO" "المنفذ 5000 مشغول:"
    print_status "COMMAND" "lsof -ti:5000 | xargs kill -9"
    echo ""
    
    print_status "INFO" "مشاكل في قاعدة البيانات:"
    print_status "COMMAND" "cd server && rm -f database/*.db"
    print_status "COMMAND" "cd server && node database/init.js"
    echo ""
    
    print_status "INFO" "مشاكل في التبعيات:"
    print_status "COMMAND" "rm -rf node_modules package-lock.json"
    print_status "COMMAND" "cd server && rm -rf node_modules package-lock.json"
    print_status "COMMAND" "cd client && rm -rf node_modules package-lock.json"
    print_status "COMMAND" "npm install"
    echo ""
    
    print_status "SUBTITLE" "فحص السجلات"
    print_status "COMMAND" "tail -f logs/app.log"
    print_status "COMMAND" "tail -f logs/error.log"
    echo ""
}

# دالة عرض الميزات
show_features() {
    print_status "TITLE" "ميزات النظام"
    echo ""
    
    print_status "SUBTITLE" "إدارة المراسلات"
    print_status "INFO" "إنشاء وتحرير وحذف المراسلات"
    print_status "INFO" "رفع وإدارة المرفقات"
    print_status "INFO" "تتبع الحالة والأولوية"
    echo ""
    
    print_status "SUBTITLE" "نظام المستخدمين"
    print_status "INFO" "إدارة المستخدمين والأدوار"
    print_status "INFO" "نظام الصلاحيات"
    print_status "INFO" "تسجيل النشاطات"
    echo ""
    
    print_status "SUBTITLE" "الأرشيف والبحث"
    print_status "INFO" "أرشفة المراسلات"
    print_status "INFO" "بحث متقدم مع فلاتر"
    print_status "INFO" "تصدير البيانات"
    echo ""
    
    print_status "SUBTITLE" "لوحة التحكم"
    print_status "INFO" "إحصائيات شاملة"
    print_status "INFO" "تقارير الأداء"
    print_status "INFO" "رسم بياني للبيانات"
    echo ""
}

# دالة عرض المساعدة التفصيلية
show_detailed_help() {
    print_status "TITLE" "المساعدة التفصيلية"
    echo ""
    
    print_status "SUBTITLE" "الوثائق"
    print_status "COMMAND" "cat README.md"
    print_status "COMMAND" "cat docs/INSTALLATION.md"
    print_status "COMMAND" "cat docs/USER_GUIDE.md"
    echo ""
    
    print_status "SUBTITLE" "API التوثيق"
    print_status "INFO" "http://localhost:5000/api/health"
    print_status "INFO" "فحص endpoints المتاحة"
    echo ""
    
    print_status "SUBTITLE" "سجلات النظام"
    print_status "COMMAND" "ls -la logs/"
    print_status "COMMAND" "cat logs/app.log | tail -50"
    echo ""
}

# دالة عرض المساعدة الرئيسية
show_main_help() {
    echo "🚀 نظام إدارة المراسلات - المساعدة السريعة"
    echo "=========================================="
    echo ""
    echo "اختر نوع المساعدة:"
    echo ""
    echo "1️⃣  المساعدة العامة"
    echo "2️⃣  أوامر التشغيل"
    echo "3️⃣  أوامر الإدارة"
    echo "4️⃣  معلومات الوصول"
    echo "5️⃣  هيكل المشروع"
    echo "6️⃣  استكشاف الأخطاء"
    echo "7️⃣  ميزات النظام"
    echo "8️⃣  المساعدة التفصيلية"
    echo "9️⃣  عرض كل شيء"
    echo "0️⃣  خروج"
    echo ""
    
    read -p "اختر رقم (1-9, 0 للخروج): " choice
    
    case $choice in
        1)
            show_general_help
            ;;
        2)
            show_startup_commands
            ;;
        3)
            show_admin_commands
            ;;
        4)
            show_access_info
            ;;
        5)
            show_project_structure
            ;;
        6)
            show_troubleshooting
            ;;
        7)
            show_features
            ;;
        8)
            show_detailed_help
            ;;
        9)
            show_general_help
            echo ""
            show_startup_commands
            echo ""
            show_admin_commands
            echo ""
            show_access_info
            echo ""
            show_project_structure
            echo ""
            show_troubleshooting
            echo ""
            show_features
            echo ""
            show_detailed_help
            ;;
        0)
            echo "👋 شكراً لاستخدام نظام إدارة المراسلات!"
            exit 0
            ;;
        *)
            echo "❌ خيار غير صحيح"
            show_main_help
            ;;
    esac
}

# دالة عرض المساعدة السريعة
show_quick_help() {
    local topic=${1:-main}
    
    case $topic in
        main)
            show_main_help
            ;;
        general)
            show_general_help
            ;;
        startup)
            show_startup_commands
            ;;
        admin)
            show_admin_commands
            ;;
        access)
            show_access_info
            ;;
        structure)
            show_project_structure
            ;;
        troubleshoot)
            show_troubleshooting
            ;;
        features)
            show_features
            ;;
        detailed)
            show_detailed_help
            ;;
        *)
            echo "❌ موضوع غير معروف: $topic"
            echo ""
            echo "المواضيع المتاحة:"
            echo "  main, general, startup, admin, access"
            echo "  structure, troubleshoot, features, detailed"
            echo ""
            echo "استخدام: $0 [موضوع]"
            echo "مثال: $0 startup"
            exit 1
            ;;
    esac
}

# دالة رئيسية
main() {
    if [ $# -eq 0 ]; then
        show_main_help
    else
        show_quick_help "$1"
    fi
}

# تشغيل السكريبت
main "$@"