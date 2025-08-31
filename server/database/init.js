const sqlite3 = require('sqlite3').verbose();
const path = require('path');
const bcrypt = require('bcryptjs');

const dbPath = path.join(__dirname, 'correspondence.db');
const db = new sqlite3.Database(dbPath);

// إنشاء الجداول
const createTables = () => {
  return new Promise((resolve, reject) => {
    db.serialize(() => {
      // جدول المستخدمين
      db.run(`
        CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT UNIQUE NOT NULL,
          email TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL,
          full_name TEXT NOT NULL,
          role TEXT NOT NULL DEFAULT 'user',
          department TEXT,
          is_active BOOLEAN DEFAULT 1,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )
      `);

      // جدول المراسلات
      db.run(`
        CREATE TABLE IF NOT EXISTS correspondence (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          reference_number TEXT UNIQUE NOT NULL,
          type TEXT NOT NULL CHECK(type IN ('incoming', 'outgoing')),
          subject TEXT NOT NULL,
          content TEXT,
          sender TEXT,
          recipient TEXT,
          date_received DATETIME,
          date_sent DATETIME,
          priority TEXT DEFAULT 'normal' CHECK(priority IN ('low', 'normal', 'high', 'urgent')),
          status TEXT DEFAULT 'pending' CHECK(status IN ('pending', 'in_progress', 'completed', 'archived')),
          category TEXT,
          tags TEXT,
          assigned_to INTEGER,
          created_by INTEGER NOT NULL,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (assigned_to) REFERENCES users (id),
          FOREIGN KEY (created_by) REFERENCES users (id)
        )
      `);

      // جدول المرفقات
      db.run(`
        CREATE TABLE IF NOT EXISTS attachments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          correspondence_id INTEGER NOT NULL,
          filename TEXT NOT NULL,
          original_name TEXT NOT NULL,
          file_path TEXT NOT NULL,
          file_size INTEGER,
          mime_type TEXT,
          uploaded_by INTEGER NOT NULL,
          uploaded_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (correspondence_id) REFERENCES correspondence (id),
          FOREIGN KEY (uploaded_by) REFERENCES users (id)
        )
      `);

      // جدول سجل النشاطات
      db.run(`
        CREATE TABLE IF NOT EXISTS activity_log (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER,
          action TEXT NOT NULL,
          entity_type TEXT NOT NULL,
          entity_id INTEGER,
          details TEXT,
          ip_address TEXT,
          user_agent TEXT,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_id) REFERENCES users (id)
        )
      `);

      // جدول الإشعارات
      db.run(`
        CREATE TABLE IF NOT EXISTS notifications (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          title TEXT NOT NULL,
          message TEXT NOT NULL,
          type TEXT DEFAULT 'info' CHECK(type IN ('info', 'success', 'warning', 'error')),
          is_read BOOLEAN DEFAULT 0,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_id) REFERENCES users (id)
        )
      `);

      // جدول الأقسام
      db.run(`
        CREATE TABLE IF NOT EXISTS departments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          description TEXT,
          manager_id INTEGER,
          is_active BOOLEAN DEFAULT 1,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (manager_id) REFERENCES users (id)
        )
      `);

      // إنشاء المستخدم الافتراضي (مدير النظام)
      createDefaultUser();
      
      resolve();
    });
  });
};

// إنشاء المستخدم الافتراضي
const createDefaultUser = async () => {
  const defaultUser = {
    username: 'admin',
    email: 'admin@system.com',
    password: await bcrypt.hash('admin123', 10),
    full_name: 'مدير النظام',
    role: 'admin',
    department: 'إدارة النظام'
  };

  db.get('SELECT id FROM users WHERE username = ?', [defaultUser.username], (err, row) => {
    if (!row) {
      db.run(`
        INSERT INTO users (username, email, password, full_name, role, department)
        VALUES (?, ?, ?, ?, ?, ?)
      `, [defaultUser.username, defaultUser.email, defaultUser.password, defaultUser.full_name, defaultUser.role, defaultUser.department]);
      console.log('✅ تم إنشاء المستخدم الافتراضي: admin/admin123');
    }
  });
};

// تهيئة قاعدة البيانات
const initDatabase = async () => {
  try {
    await createTables();
    console.log('✅ تم إنشاء جميع الجداول بنجاح');
  } catch (error) {
    console.error('❌ فشل في إنشاء الجداول:', error);
    throw error;
  }
};

// إغلاق قاعدة البيانات
const closeDatabase = () => {
  db.close();
};

module.exports = {
  db,
  initDatabase,
  closeDatabase
};