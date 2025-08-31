# Makefile لنظام إدارة المراسلات
# استخدام: make [target]

.PHONY: help install dev server client build clean test docker docker-up docker-down backup restore

# المتغيرات
APP_NAME = correspondence-system
NODE_VERSION = 18
DOCKER_COMPOSE = docker-compose

# الألوان
GREEN = \033[0;32m
BLUE = \033[0;34m
YELLOW = \033[1;33m
RED = \033[0;31m
NC = \033[0m # No Color

# الهدف الافتراضي
help: ## عرض المساعدة
	@echo "$(BLUE)🚀 نظام إدارة المراسلات - Makefile$(NC)"
	@echo "=========================================="
	@echo ""
	@echo "$(GREEN)الأهداف المتاحة:$(NC)"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  $(YELLOW)%-15s$(NC) %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "$(GREEN)أمثلة:$(NC)"
	@echo "  make install    # تثبيت التبعيات"
	@echo "  make dev        # تشغيل النظام"
	@echo "  make docker-up  # تشغيل Docker"
	@echo "  make help       # عرض المساعدة"

# التثبيت
install: ## تثبيت جميع التبعيات
	@echo "$(BLUE)📦 تثبيت التبعيات...$(NC)"
	@npm install
	@cd server && npm install
	@cd client && npm install
	@echo "$(GREEN)✅ تم تثبيت جميع التبعيات$(NC)"

install-all: install ## تثبيت التبعيات (مختصر)
	@echo "$(GREEN)✅ تم التثبيت$(NC)"

# التشغيل
dev: ## تشغيل النظام بالكامل
	@echo "$(BLUE)🚀 تشغيل النظام...$(NC)"
	@npm run dev

server: ## تشغيل الخادم فقط
	@echo "$(BLUE)🔧 تشغيل الخادم...$(NC)"
	@cd server && npm run dev

client: ## تشغيل العميل فقط
	@echo "$(BLUE)📱 تشغيل العميل...$(NC)"
	@cd client && npm start

# البناء
build: ## بناء العميل للإنتاج
	@echo "$(BLUE)🔨 بناء العميل...$(NC)"
	@cd client && npm run build
	@echo "$(GREEN)✅ تم بناء العميل$(NC)"

build-all: ## بناء النظام بالكامل
	@echo "$(BLUE)🔨 بناء النظام...$(NC)"
	@npm run build
	@echo "$(GREEN)✅ تم بناء النظام$(NC)"

# التنظيف
clean: ## تنظيف الملفات المؤقتة
	@echo "$(BLUE)🧹 تنظيف الملفات...$(NC)"
	@rm -rf node_modules
	@cd server && rm -rf node_modules
	@cd client && rm -rf node_modules
	@rm -rf client/build
	@rm -rf logs/*
	@echo "$(GREEN)✅ تم التنظيف$(NC)"

clean-db: ## تنظيف قاعدة البيانات
	@echo "$(BLUE)🗄️ تنظيف قاعدة البيانات...$(NC)"
	@rm -f server/database/*.db
	@echo "$(GREEN)✅ تم تنظيف قاعدة البيانات$(NC)"

# الاختبار
test: ## تشغيل الاختبارات
	@echo "$(BLUE)🧪 تشغيل الاختبارات...$(NC)"
	@npm test
	@cd server && npm test
	@cd client && npm test

test-client: ## اختبار العميل
	@echo "$(BLUE)🧪 اختبار العميل...$(NC)"
	@cd client && npm test

test-server: ## اختبار الخادم
	@echo "$(BLUE)🧪 اختبار الخادم...$(NC)"
	@cd server && npm test

# Docker
docker-build: ## بناء صور Docker
	@echo "$(BLUE)🐳 بناء صور Docker...$(NC)"
	@$(DOCKER_COMPOSE) build
	@echo "$(GREEN)✅ تم بناء الصور$(NC)"

docker-up: ## تشغيل Docker
	@echo "$(BLUE)🐳 تشغيل Docker...$(NC)"
	@$(DOCKER_COMPOSE) up -d
	@echo "$(GREEN)✅ تم تشغيل Docker$(NC)"

docker-down: ## إيقاف Docker
	@echo "$(BLUE)🐳 إيقاف Docker...$(NC)"
	@$(DOCKER_COMPOSE) down
	@echo "$(GREEN)✅ تم إيقاف Docker$(NC)"

docker-logs: ## عرض سجلات Docker
	@echo "$(BLUE)📋 سجلات Docker...$(NC)"
	@$(DOCKER_COMPOSE) logs -f

docker-restart: ## إعادة تشغيل Docker
	@echo "$(BLUE)🔄 إعادة تشغيل Docker...$(NC)"
	@$(DOCKER_COMPOSE) restart
	@echo "$(GREEN)✅ تم إعادة التشغيل$(NC)"

# النسخ الاحتياطي
backup: ## إنشاء نسخة احتياطية
	@echo "$(BLUE)💾 إنشاء نسخة احتياطية...$(NC)"
	@mkdir -p backups
	@cp server/database/correspondence.db backups/backup-$$(date +%Y%m%d-%H%M%S).db
	@echo "$(GREEN)✅ تم إنشاء النسخة الاحتياطية$(NC)"

backup-full: ## نسخة احتياطية كاملة
	@echo "$(BLUE)💾 نسخة احتياطية كاملة...$(NC)"
	@mkdir -p backups
	@tar -czf backups/full-backup-$$(date +%Y%m%d-%H%M%S).tar.gz \
		--exclude=node_modules \
		--exclude=*.db \
		--exclude=uploads \
		--exclude=logs \
		--exclude=backups \
		.
	@echo "$(GREEN)✅ تم إنشاء النسخة الاحتياطية الكاملة$(NC)"

restore: ## استعادة من نسخة احتياطية
	@echo "$(YELLOW)⚠️ استعادة من نسخة احتياطية...$(NC)"
	@echo "الملفات المتاحة:"
	@ls -la backups/
	@echo ""
	@echo "استخدم: make restore-file FILE=backup-YYYYMMDD-HHMMSS.db"

restore-file: ## استعادة ملف محدد
	@if [ -z "$(FILE)" ]; then \
		echo "$(RED)❌ يرجى تحديد الملف: make restore-file FILE=backup-YYYYMMDD-HHMMSS.db$(NC)"; \
		exit 1; \
	fi
	@if [ ! -f "backups/$(FILE)" ]; then \
		echo "$(RED)❌ الملف غير موجود: backups/$(FILE)$(NC)"; \
		exit 1; \
	fi
	@echo "$(BLUE)🔄 استعادة من $(FILE)...$(NC)"
	@cp backups/$(FILE) server/database/correspondence.db
	@echo "$(GREEN)✅ تم الاستعادة$(NC)"

# الصيانة
maintenance: ## تشغيل الصيانة
	@echo "$(BLUE)🔧 تشغيل الصيانة...$(NC)"
	@npm audit fix
	@cd server && npm audit fix
	@cd client && npm audit fix
	@echo "$(GREEN)✅ تم إصلاح الثغرات$(NC)"

update: ## تحديث التبعيات
	@echo "$(BLUE)🔄 تحديث التبعيات...$(NC)"
	@npm update
	@cd server && npm update
	@cd client && npm update
	@echo "$(GREEN)✅ تم التحديث$(NC)"

# الفحص
check: ## فحص النظام
	@echo "$(BLUE)🔍 فحص النظام...$(NC)"
	@echo "Node.js: $$(node --version)"
	@echo "npm: $$(npm --version)"
	@echo "المجلد الحالي: $$(pwd)"
	@echo "المساحة المتاحة: $$(df -h . | tail -1)"
	@echo "الذاكرة المتاحة: $$(free -h | grep Mem | awk '{print $$7}')"
	@echo "$(GREEN)✅ تم الفحص$(NC)"

status: ## حالة النظام
	@echo "$(BLUE)📊 حالة النظام...$(NC)"
	@echo "العمليات النشطة:"
	@ps aux | grep -E "(node|npm)" | grep -v grep || echo "لا توجد عمليات نشطة"
	@echo ""
	@echo "المنافذ المستخدمة:"
	@lsof -i :3000 -i :5000 2>/dev/null || echo "المنافذ متاحة"
	@echo "$(GREEN)✅ تم عرض الحالة$(NC)"

# الإعداد
setup: ## إعداد النظام
	@echo "$(BLUE)⚙️ إعداد النظام...$(NC)"
	@mkdir -p server/uploads/attachments server/uploads/documents server/database logs backups
	@chmod +x scripts/*.sh
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "$(YELLOW)⚠️ تم إنشاء ملف .env من .env.example$(NC)"; \
		echo "$(YELLOW)⚠️ يرجى تعديل المتغيرات حسب احتياجاتك$(NC)"; \
	fi
	@echo "$(GREEN)✅ تم الإعداد$(NC)"

setup-dev: setup ## إعداد بيئة التطوير
	@echo "$(BLUE)🔧 إعداد بيئة التطوير...$(NC)"
	@npm install
	@cd server && npm install
	@cd client && npm install
	@echo "$(GREEN)✅ تم إعداد بيئة التطوير$(NC)"

# المساعدة الإضافية
quick-start: ## التشغيل السريع
	@echo "$(BLUE)🚀 التشغيل السريع...$(NC)"
	@./scripts/quick-start.sh

quick-help: ## المساعدة السريعة
	@echo "$(BLUE)📚 المساعدة السريعة...$(NC)"
	@./scripts/quick-help.sh

# معلومات إضافية
info: ## معلومات النظام
	@echo "$(BLUE)ℹ️ معلومات النظام...$(NC)"
	@echo "اسم التطبيق: $(APP_NAME)"
	@echo "إصدار Node.js المطلوب: $(NODE_VERSION)+"
	@echo "المجلد الحالي: $$(pwd)"
	@echo "المستخدم: $$(whoami)"
	@echo "التاريخ: $$(date)"
	@echo "نظام التشغيل: $$(uname -s) $$(uname -r)"
	@echo "$(GREEN)✅ تم عرض المعلومات$(NC)"

# التنظيف الشامل
clean-all: clean clean-db ## تنظيف شامل
	@echo "$(BLUE)🧹 تنظيف شامل...$(NC)"
	@rm -rf .env
	@rm -rf backups/*
	@echo "$(GREEN)✅ تم التنظيف الشامل$(NC)"

# إعادة البناء الكامل
rebuild: clean-all setup-dev ## إعادة بناء كاملة
	@echo "$(BLUE)🔨 إعادة بناء كاملة...$(NC)"
	@make install
	@make build
	@echo "$(GREEN)✅ تم إعادة البناء$(NC)"

# عرض المساعدة عند عدم تحديد هدف
.DEFAULT_GOAL := help