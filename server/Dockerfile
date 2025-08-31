# Dockerfile للخادم
FROM node:18-alpine

# تعيين مجلد العمل
WORKDIR /app

# نسخ ملفات التكوين
COPY package*.json ./

# تثبيت التبعيات
RUN npm ci --only=production && npm cache clean --force

# نسخ الكود المصدري
COPY . .

# إنشاء المجلدات المطلوبة
RUN mkdir -p uploads/attachments uploads/documents database logs

# تعيين الأذونات
RUN chown -R node:node /app
USER node

# تعيين متغيرات البيئة
ENV NODE_ENV=production
ENV PORT=5000

# فتح المنفذ
EXPOSE 5000

# أمر التشغيل
CMD ["npm", "start"]