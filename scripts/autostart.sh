#!/bin/bash

# سكريبت التشغيل التلقائي لنظام إدارة المراسلات

# إعدادات
APP_NAME="correspondence-system"
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVICE_NAME="correspondence-system"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
USER=$(whoami)

echo "🚀 إعداد التشغيل التلقائي لنظام إدارة المراسلات..."

# التحقق من الصلاحيات
if [ "$EUID" -ne 0 ]; then
    echo "❌ يجب تشغيل هذا السكريبت كمدير (sudo)"
    echo "💡 استخدم: sudo $0"
    exit 1
fi

# التحقق من وجود التطبيق
if [ ! -f "$APP_DIR/package.json" ]; then
    echo "❌ مجلد التطبيق غير صحيح: $APP_DIR"
    exit 1
fi

# إنشاء ملف الخدمة
echo "📝 إنشاء ملف الخدمة..."
cat > "$SERVICE_FILE" << EOF
[Unit]
Description=Correspondence Management System
After=network.target
Wants=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$APP_DIR
Environment=NODE_ENV=production
Environment=PORT=5000
ExecStart=/usr/bin/npm run server
ExecReload=/bin/kill -HUP \$MAINPID
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal
SyslogIdentifier=$SERVICE_NAME

# إعدادات الأمان
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
ReadWritePaths=$APP_DIR/server/uploads
ReadWritePaths=$APP_DIR/server/database
ReadWritePaths=$APP_DIR/logs

# حدود الموارد
LimitNOFILE=65536
LimitNPROC=4096

[Install]
WantedBy=multi-user.target
EOF

echo "✅ تم إنشاء ملف الخدمة: $SERVICE_FILE"

# إعادة تحميل systemd
echo "🔄 إعادة تحميل systemd..."
systemctl daemon-reload

# تمكين الخدمة
echo "✅ تمكين الخدمة..."
systemctl enable "$SERVICE_NAME"

# بدء الخدمة
echo "🚀 بدء الخدمة..."
systemctl start "$SERVICE_NAME"

# التحقق من حالة الخدمة
echo "📊 فحص حالة الخدمة..."
sleep 3
systemctl status "$SERVICE_NAME" --no-pager -l

echo ""
echo "🎉 تم إعداد التشغيل التلقائي بنجاح!"
echo ""
echo "📋 معلومات الخدمة:"
echo "🔧 اسم الخدمة: $SERVICE_NAME"
echo "📁 مجلد التطبيق: $APP_DIR"
echo "👤 المستخدم: $USER"
echo "🌐 المنفذ: 5000"
echo ""
echo "🔧 أوامر مفيدة:"
echo "  sudo systemctl start $SERVICE_NAME      # بدء الخدمة"
echo "  sudo systemctl stop $SERVICE_NAME       # إيقاف الخدمة"
echo "  sudo systemctl restart $SERVICE_NAME    # إعادة تشغيل الخدمة"
echo "  sudo systemctl status $SERVICE_NAME     # عرض حالة الخدمة"
echo "  sudo systemctl enable $SERVICE_NAME     # تمكين التشغيل التلقائي"
echo "  sudo systemctl disable $SERVICE_NAME    # تعطيل التشغيل التلقائي"
echo ""
echo "📝 عرض السجلات:"
echo "  sudo journalctl -u $SERVICE_NAME -f     # متابعة السجلات"
echo "  sudo journalctl -u $SERVICE_NAME -n 50  # آخر 50 سطر"
echo ""
echo "⚠️ ملاحظات مهمة:"
echo "  - الخدمة ستبدأ تلقائياً عند تشغيل النظام"
echo "  - يمكنك إيقاف التشغيل التلقائي: sudo systemctl disable $SERVICE_NAME"
echo "  - للتأكد من العمل: curl http://localhost:5000/api/health"
echo ""
echo "🔧 للتأكد من العمل:"
echo "  curl http://localhost:5000/api/health"