#!/bin/bash

# سكريبت فحص نظام إدارة المراسلات

echo "🔍 فحص نظام إدارة المراسلات..."

# إعدادات
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BASE_URL="http://localhost:5000"

# ألوان للطباعة
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# دالة طباعة الرسائل
print_status() {
    local status=$1
    local message=$2
    
    if [ "$status" = "PASS" ]; then
        echo -e "${GREEN}✅ PASS${NC}: $message"
    elif [ "$status" = "FAIL" ]; then
        echo -e "${RED}❌ FAIL${NC}: $message"
    elif [ "$status" = "INFO" ]; then
        echo -e "${BLUE}ℹ️ INFO${NC}: $message"
    elif [ "$status" = "WARN" ]; then
        echo -e "${YELLOW}⚠️ WARN${NC}: $message"
    fi
}

# دالة فحص المتطلبات
check_requirements() {
    print_status "INFO" "فحص متطلبات النظام..."
    
    local all_good=true
    
    # فحص Node.js
    if command -v node &> /dev/null; then
        local node_version=$(node -v)
        local major_version=$(echo "$node_version" | cut -d'v' -f2 | cut -d'.' -f1)
        
        if [ "$major_version" -ge 16 ]; then
            print_status "PASS" "Node.js $node_version"
        else
            print_status "FAIL" "Node.js $node_version (يتطلب إصدار 16 أو أحدث)"
            all_good=false
        fi
    else
        print_status "FAIL" "Node.js غير مثبت"
        all_good=false
    fi
    
    # فحص npm
    if command -v npm &> /dev/null; then
        local npm_version=$(npm -v)
        print_status "PASS" "npm $npm_version"
    else
        print_status "FAIL" "npm غير مثبت"
        all_good=false
    fi
    
    # فحص Git
    if command -v git &> /dev/null; then
        local git_version=$(git --version)
        print_status "PASS" "$git_version"
    else
        print_status "WARN" "Git غير مثبت (مطلوب للتحديثات)"
    fi
    
    # فحص curl
    if command -v curl &> /dev/null; then
        print_status "PASS" "curl متوفر"
    else
        print_status "WARN" "curl غير مثبت (مطلوب للاختبارات)"
    fi
    
    return $([ "$all_good" = true ] && echo 0 || echo 1)
}

# دالة فحص الملفات
check_files() {
    print_status "INFO" "فحص ملفات النظام..."
    
    local all_good=true
    
    # فحص الملفات الرئيسية
    local required_files=(
        "package.json"
        "server/package.json"
        "client/package.json"
        "server/index.js"
        "server/database/init.js"
        "README.md"
    )
    
    for file in "${required_files[@]}"; do
        if [ -f "$APP_DIR/$file" ]; then
            print_status "PASS" "الملف موجود: $file"
        else
            print_status "FAIL" "الملف مفقود: $file"
            all_good=false
        fi
    done
    
    # فحص المجلدات
    local required_dirs=(
        "server"
        "client"
        "server/database"
        "server/uploads"
        "scripts"
    )
    
    for dir in "${required_dirs[@]}"; do
        if [ -d "$APP_DIR/$dir" ]; then
            print_status "PASS" "المجلد موجود: $dir"
        else
            print_status "FAIL" "المجلد مفقود: $dir"
            all_good=false
        fi
    done
    
    return $([ "$all_good" = true ] && echo 0 || echo 1)
}

# دالة فحص التبعيات
check_dependencies() {
    print_status "INFO" "فحص التبعيات..."
    
    local all_good=true
    
    # فحص التبعيات الرئيسية
    if [ -d "$APP_DIR/node_modules" ]; then
        print_status "PASS" "التبعيات الرئيسية مثبتة"
    else
        print_status "FAIL" "التبعيات الرئيسية غير مثبتة"
        all_good=false
    fi
    
    # فحص تبعيات الخادم
    if [ -d "$APP_DIR/server/node_modules" ]; then
        print_status "PASS" "تبعيات الخادم مثبتة"
    else
        print_status "FAIL" "تبعيات الخادم غير مثبتة"
        all_good=false
    fi
    
    # فحص تبعيات العميل
    if [ -d "$APP_DIR/client/node_modules" ]; then
        print_status "PASS" "تبعيات العميل مثبتة"
    else
        print_status "FAIL" "تبعيات العميل غير مثبتة"
        all_good=false
    fi
    
    return $([ "$all_good" = true ] && echo 0 || echo 1)
}

# دالة فحص قاعدة البيانات
check_database() {
    print_status "INFO" "فحص قاعدة البيانات..."
    
    local db_file="$APP_DIR/server/database/correspondence.db"
    
    if [ -f "$db_file" ]; then
        local db_size=$(du -h "$db_file" | cut -f1)
        print_status "PASS" "قاعدة البيانات موجودة (الحجم: $db_size)"
        
        # فحص صحة قاعدة البيانات
        cd "$APP_DIR/server"
        if node -e "
        const sqlite3 = require('sqlite3').verbose();
        const db = new sqlite3.Database('./database/correspondence.db');
        
        db.get('SELECT COUNT(*) as count FROM users', (err, row) => {
            if (err) {
                console.error('فشل في فحص قاعدة البيانات:', err);
                process.exit(1);
            } else {
                console.log('عدد المستخدمين:', row.count);
                process.exit(0);
            }
        });
        " > /dev/null 2>&1; then
            print_status "PASS" "قاعدة البيانات تعمل بشكل صحيح"
        else
            print_status "FAIL" "قاعدة البيانات تالفة"
            return 1
        fi
        cd - > /dev/null
    else
        print_status "FAIL" "قاعدة البيانات غير موجودة"
        return 1
    fi
    
    return 0
}

# دالة فحص الخادم
check_server() {
    print_status "INFO" "فحص الخادم..."
    
    if curl -s "$BASE_URL/api/health" > /dev/null; then
        print_status "PASS" "الخادم يعمل على $BASE_URL"
        
        # فحص استجابة API
        local response=$(curl -s "$BASE_URL/api/health")
        if echo "$response" | grep -q "status.*OK"; then
            print_status "PASS" "API يستجيب بشكل صحيح"
        else
            print_status "WARN" "API يستجيب ولكن الاستجابة غير متوقعة"
        fi
    else
        print_status "FAIL" "الخادم لا يعمل على $BASE_URL"
        return 1
    fi
    
    return 0
}

# دالة فحص العميل
check_client() {
    print_status "INFO" "فحص العميل..."
    
    local build_dir="$APP_DIR/client/build"
    
    if [ -d "$build_dir" ]; then
        print_status "PASS" "العميل مبني"
        
        # فحص الملفات الأساسية
        if [ -f "$build_dir/index.html" ]; then
            print_status "PASS" "ملف HTML الرئيسي موجود"
        else
            print_status "FAIL" "ملف HTML الرئيسي مفقود"
            return 1
        fi
    else
        print_status "WARN" "العميل غير مبني (قم بتشغيل: npm run build)"
    fi
    
    return 0
}

# دالة فحص السكريبتات
check_scripts() {
    print_status "INFO" "فحص السكريبتات..."
    
    local all_good=true
    local scripts_dir="$APP_DIR/scripts"
    
    if [ -d "$scripts_dir" ]; then
        local scripts=(
            "install.sh"
            "start.sh"
            "backup.sh"
            "maintenance.sh"
            "daemon.sh"
            "test.sh"
        )
        
        for script in "${scripts[@]}"; do
            local script_path="$scripts_dir/$script"
            if [ -f "$script_path" ]; then
                if [ -x "$script_path" ]; then
                    print_status "PASS" "السكريبت قابل للتنفيذ: $script"
                else
                    print_status "WARN" "السكريبت غير قابل للتنفيذ: $script"
                fi
            else
                print_status "WARN" "السكريبت مفقود: $script"
            fi
        done
    else
        print_status "FAIL" "مجلد السكريبتات مفقود"
        all_good=false
    fi
    
    return $([ "$all_good" = true ] && echo 0 || echo 1)
}

# دالة فحص الأمان
check_security() {
    print_status "INFO" "فحص الأمان..."
    
    local all_good=true
    
    # فحص ملف .env
    if [ -f "$APP_DIR/.env" ]; then
        if grep -q "JWT_SECRET" "$APP_DIR/.env"; then
            local secret=$(grep "JWT_SECRET" "$APP_DIR/.env" | cut -d'=' -f2)
            if [ "$secret" = "your-secret-key-change-in-production" ]; then
                print_status "WARN" "JWT_SECRET يستخدم القيمة الافتراضية"
            else
                print_status "PASS" "JWT_SECRET محدد"
            fi
        else
            print_status "FAIL" "JWT_SECRET غير محدد"
            all_good=false
        fi
    else
        print_status "WARN" "ملف .env غير موجود"
    fi
    
    # فحص الصلاحيات
    local sensitive_dirs=(
        "server/database"
        "server/uploads"
    )
    
    for dir in "${sensitive_dirs[@]}"; do
        if [ -d "$APP_DIR/$dir" ]; then
            local perms=$(stat -c %a "$APP_DIR/$dir")
            if [ "$perms" = "755" ] || [ "$perms" = "750" ]; then
                print_status "PASS" "صلاحيات آمنة: $dir ($perms)"
            else
                print_status "WARN" "صلاحيات قد تكون غير آمنة: $dir ($perms)"
            fi
        fi
    done
    
    return $([ "$all_good" = true ] && echo 0 || echo 1)
}

# دالة فحص الأداء
check_performance() {
    print_status "INFO" "فحص الأداء..."
    
    # فحص استخدام الذاكرة
    if command -v free &> /dev/null; then
        local total_mem=$(free -m | awk 'NR==2{printf "%.0f", $2}')
        local used_mem=$(free -m | awk 'NR==2{printf "%.0f", $3}')
        local mem_usage=$((used_mem * 100 / total_mem))
        
        if [ "$mem_usage" -lt 80 ]; then
            print_status "PASS" "استخدام الذاكرة: ${mem_usage}%"
        else
            print_status "WARN" "استخدام الذاكرة مرتفع: ${mem_usage}%"
        fi
    fi
    
    # فحص المساحة المتاحة
    local disk_usage=$(df . | tail -1 | awk '{print $5}' | sed 's/%//')
    if [ "$disk_usage" -lt 80 ]; then
        print_status "PASS" "المساحة المتاحة: $((100 - disk_usage))%"
    else
        print_status "WARN" "المساحة المتاحة منخفضة: $((100 - disk_usage))%"
    fi
    
    return 0
}

# دالة إنشاء تقرير الفحص
create_check_report() {
    local report_file="$APP_DIR/logs/system_check_$(date +%Y%m%d_%H%M%S).txt"
    
    echo "تقرير فحص نظام إدارة المراسلات" > "$report_file"
    echo "=================================" >> "$report_file"
    echo "التاريخ: $(date)" >> "$report_file"
    echo "المجلد: $APP_DIR" >> "$report_file"
    echo "" >> "$report_file"
    
    # يمكن إضافة المزيد من التفاصيل هنا
    
    print_status "INFO" "تم إنشاء تقرير الفحص: $report_file"
}

# دالة رئيسية
main() {
    echo "🔍 فحص نظام إدارة المراسلات..."
    echo "================================"
    echo ""
    
    # إنشاء مجلد السجلات
    mkdir -p "$APP_DIR/logs"
    
    local overall_status=0
    
    # تشغيل الفحوصات
    check_requirements || overall_status=1
    echo ""
    
    check_files || overall_status=1
    echo ""
    
    check_dependencies || overall_status=1
    echo ""
    
    check_database || overall_status=1
    echo ""
    
    check_server || overall_status=1
    echo ""
    
    check_client || overall_status=1
    echo ""
    
    check_scripts || overall_status=1
    echo ""
    
    check_security || overall_status=1
    echo ""
    
    check_performance || overall_status=1
    echo ""
    
    # إنشاء التقرير
    create_check_report
    
    # عرض النتيجة النهائية
    echo "=================================="
    if [ $overall_status -eq 0 ]; then
        print_status "PASS" "جميع الفحوصات ناجحة!"
        echo ""
        echo "🎉 النظام يعمل بشكل مثالي!"
    else
        print_status "FAIL" "بعض الفحوصات فشلت!"
        echo ""
        echo "⚠️ يرجى مراجعة المشاكل المذكورة أعلاه"
    fi
    
    echo ""
    echo "📝 للتأكد من التقرير:"
    echo "  cat logs/system_check_*.txt"
    echo ""
    echo "🔧 لإصلاح المشاكل:"
    echo "  ./scripts/install.sh    # إعادة التثبيت"
    echo "  ./scripts/maintenance.sh # الصيانة"
    echo "  ./scripts/test.sh        # الاختبار"
}

# تشغيل الفحص
main "$@"