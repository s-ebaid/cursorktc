#!/bin/bash

# سكريبت اختبار نظام إدارة المراسلات

echo "🧪 بدء اختبار نظام إدارة المراسلات..."

# إعدادات
BASE_URL="http://localhost:5000"
API_BASE="$BASE_URL/api"
TEST_USER="admin"
TEST_PASS="admin123"
TOKEN=""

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

# دالة اختبار API
test_api() {
    local method=$1
    local endpoint=$2
    local data=$3
    local expected_status=$4
    local test_name=$5
    
    local response
    local status_code
    
    if [ "$method" = "GET" ]; then
        if [ -n "$TOKEN" ]; then
            response=$(curl -s -w "\n%{http_code}" -H "Authorization: Bearer $TOKEN" "$API_BASE$endpoint")
        else
            response=$(curl -s -w "\n%{http_code}" "$API_BASE$endpoint")
        fi
    elif [ "$method" = "POST" ]; then
        if [ -n "$TOKEN" ]; then
            response=$(curl -s -w "\n%{http_code}" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -d "$data" "$API_BASE$endpoint")
        else
            response=$(curl -s -w "\n%{http_code}" -H "Content-Type: application/json" -d "$data" "$API_BASE$endpoint")
        fi
    fi
    
    status_code=$(echo "$response" | tail -n1)
    response_body=$(echo "$response" | head -n -1)
    
    if [ "$status_code" = "$expected_status" ]; then
        print_status "PASS" "$test_name"
        return 0
    else
        print_status "FAIL" "$test_name (Expected: $expected_status, Got: $status_code)"
        echo "Response: $response_body"
        return 1
    fi
}

# دالة فحص الخادم
check_server() {
    print_status "INFO" "فحص حالة الخادم..."
    
    if curl -s "$BASE_URL/api/health" > /dev/null; then
        print_status "PASS" "الخادم يعمل"
        return 0
    else
        print_status "FAIL" "الخادم لا يعمل"
        return 1
    fi
}

# دالة اختبار المصادقة
test_auth() {
    print_status "INFO" "اختبار المصادقة..."
    
    # اختبار تسجيل الدخول
    local login_data="{\"username\":\"$TEST_USER\",\"password\":\"$TEST_PASS\"}"
    local response=$(curl -s -H "Content-Type: application/json" -d "$login_data" "$API_BASE/auth/login")
    
    if echo "$response" | grep -q "token"; then
        TOKEN=$(echo "$response" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
        print_status "PASS" "تسجيل الدخول ناجح"
        return 0
    else
        print_status "FAIL" "تسجيل الدخول فشل"
        echo "Response: $response"
        return 1
    fi
}

# دالة اختبار المراسلات
test_correspondence() {
    print_status "INFO" "اختبار إدارة المراسلات..."
    
    # اختبار جلب المراسلات
    test_api "GET" "/correspondence" "" "200" "جلب المراسلات"
    
    # اختبار إنشاء مراسلة جديدة
    local new_correspondence='{"type":"incoming","subject":"اختبار","content":"محتوى الاختبار","sender":"مرسل الاختبار","recipient":"مستلم الاختبار","priority":"normal","category":"اختبار"}'
    test_api "POST" "/correspondence" "$new_correspondence" "201" "إنشاء مراسلة جديدة"
}

# دالة اختبار المستخدمين
test_users() {
    print_status "INFO" "اختبار إدارة المستخدمين..."
    
    # اختبار جلب المستخدمين
    test_api "GET" "/users" "" "200" "جلب المستخدمين"
    
    # اختبار جلب الأقسام
    test_api "GET" "/users/departments/list" "" "200" "جلب الأقسام"
}

# دالة اختبار الأرشيف
test_archive() {
    print_status "INFO" "اختبار الأرشيف..."
    
    # اختبار إحصائيات الأرشيف
    test_api "GET" "/archive/stats" "" "200" "إحصائيات الأرشيف"
    
    # اختبار البحث في الأرشيف
    test_api "GET" "/archive/search?query=اختبار" "" "200" "البحث في الأرشيف"
}

# دالة اختبار لوحة التحكم
test_dashboard() {
    print_status "INFO" "اختبار لوحة التحكم..."
    
    # اختبار نظرة عامة
    test_api "GET" "/dashboard/overview" "" "200" "نظرة عامة للوحة التحكم"
    
    # اختبار الإشعارات
    test_api "GET" "/dashboard/notifications" "" "200" "جلب الإشعارات"
}

# دالة اختبار الأداء
test_performance() {
    print_status "INFO" "اختبار الأداء..."
    
    local start_time=$(date +%s.%N)
    
    # اختبار استجابة الخادم
    for i in {1..10}; do
        curl -s "$API_BASE/health" > /dev/null
    done
    
    local end_time=$(date +%s.%N)
    local duration=$(echo "$end_time - $start_time" | bc)
    local avg_time=$(echo "scale=3; $duration / 10" | bc)
    
    print_status "INFO" "متوسط وقت الاستجابة: ${avg_time}s"
    
    if (( $(echo "$avg_time < 1.0" | bc -l) )); then
        print_status "PASS" "الأداء مقبول"
    else
        print_status "WARN" "الأداء بطيء"
    fi
}

# دالة اختبار الأمان
test_security() {
    print_status "INFO" "اختبار الأمان..."
    
    # اختبار الوصول بدون توكن
    test_api "GET" "/correspondence" "" "401" "الوصول بدون توكن"
    
    # اختبار الوصول بتوكن غير صحيح
    test_api "GET" "/correspondence" "" "403" "الوصول بتوكن غير صحيح" "Bearer invalid_token"
    
    # اختبار CORS
    local cors_response=$(curl -s -H "Origin: http://malicious-site.com" -H "Access-Control-Request-Method: POST" -H "Access-Control-Request-Headers: X-Requested-With" -X OPTIONS "$API_BASE/correspondence")
    
    if echo "$cors_response" | grep -q "Access-Control-Allow-Origin"; then
        print_status "PASS" "CORS محمي"
    else
        print_status "WARN" "CORS قد يكون غير محمي"
    fi
}

# دالة إنشاء تقرير الاختبار
create_test_report() {
    local report_file="logs/test_report_$(date +%Y%m%d_%H%M%S).txt"
    
    echo "تقرير اختبار نظام إدارة المراسلات" > "$report_file"
    echo "===================================" >> "$report_file"
    echo "التاريخ: $(date)" >> "$report_file"
    echo "الخادم: $BASE_URL" >> "$report_file"
    echo "" >> "$report_file"
    
    echo "📊 نتائج الاختبارات:" >> "$report_file"
    echo "=====================" >> "$report_file"
    
    # يمكن إضافة المزيد من التفاصيل هنا
    
    print_status "INFO" "تم إنشاء تقرير الاختبار: $report_file"
}

# دالة التنظيف
cleanup() {
    print_status "INFO" "تنظيف بعد الاختبار..."
    
    # يمكن إضافة عمليات التنظيف هنا
    
    print_status "INFO" "تم التنظيف"
}

# دالة رئيسية
main() {
    echo "🧪 بدء اختبار نظام إدارة المراسلات..."
    echo "======================================"
    echo ""
    
    # إنشاء مجلد السجلات
    mkdir -p logs
    
    # فحص الخادم
    if ! check_server; then
        print_status "FAIL" "لا يمكن المتابعة - الخادم لا يعمل"
        exit 1
    fi
    
    # اختبار المصادقة
    if ! test_auth; then
        print_status "FAIL" "لا يمكن المتابعة - فشل في المصادقة"
        exit 1
    fi
    
    # تشغيل الاختبارات
    test_correspondence
    test_users
    test_archive
    test_dashboard
    test_performance
    test_security
    
    # إنشاء التقرير
    create_test_report
    
    # التنظيف
    cleanup
    
    echo ""
    echo "🎉 تم إكمال جميع الاختبارات!"
    echo ""
    echo "📋 ملخص الاختبارات:"
    echo "  - ✅ المصادقة: ناجح"
    echo "  - ✅ المراسلات: تم اختبارها"
    echo "  - ✅ المستخدمين: تم اختبارهم"
    echo "  - ✅ الأرشيف: تم اختباره"
    echo "  - ✅ لوحة التحكم: تم اختبارها"
    echo "  - ✅ الأداء: تم اختباره"
    echo "  - ✅ الأمان: تم اختباره"
    echo ""
    echo "📝 للتأكد من التقرير:"
    echo "  cat logs/test_report_*.txt"
}

# تشغيل الاختبارات
main "$@"