# استخدام صورة Node.js رسمية
FROM node:18-alpine

# تعيين مجلد العمل
WORKDIR /app

# نسخ ملفات التبعيات
COPY package*.json ./
COPY server/package*.json ./server/
COPY client/package*.json ./client/

# تثبيت التبعيات
RUN npm install
RUN cd server && npm install
RUN cd client && npm install

# نسخ الكود المصدري
COPY . .

# بناء العميل
RUN cd client && npm run build

# إنشاء مجلدات الملفات
RUN mkdir -p server/uploads/attachments server/uploads/documents

# تعيين المنافذ
EXPOSE 5000

# تعيين متغيرات البيئة
ENV NODE_ENV=production
ENV PORT=5000

# تشغيل الخادم
CMD ["npm", "run", "server"]