# Dockerfile للعميل
FROM node:18-alpine AS builder

# تعيين مجلد العمل
WORKDIR /app

# نسخ ملفات التكوين
COPY package*.json ./

# تثبيت التبعيات
RUN npm ci

# نسخ الكود المصدري
COPY . .

# بناء التطبيق
RUN npm run build

# مرحلة الإنتاج
FROM nginx:alpine

# نسخ الملفات المبنية
COPY --from=builder /app/build /usr/share/nginx/html

# نسخ إعدادات Nginx
COPY nginx.conf /etc/nginx/nginx.conf

# تعيين الأذونات
RUN chown -R nginx:nginx /usr/share/nginx/html

# فتح المنفذ
EXPOSE 3000

# تشغيل Nginx
CMD ["nginx", "-g", "daemon off;"]