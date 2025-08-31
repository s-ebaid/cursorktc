const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { body, validationResult } = require('express-validator');
const { db } = require('../database/init');

const router = express.Router();

const JWT_SECRET = process.env.JWT_SECRET || 'your-secret-key-change-in-production';

// تسجيل الدخول
router.post('/login', [
  body('username').notEmpty().withMessage('اسم المستخدم مطلوب'),
  body('password').notEmpty().withMessage('كلمة المرور مطلوبة')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { username, password } = req.body;

    // البحث عن المستخدم
    db.get('SELECT * FROM users WHERE username = ? AND is_active = 1', [username], async (err, user) => {
      if (err) {
        return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
      }

      if (!user) {
        return res.status(401).json({ error: 'اسم المستخدم أو كلمة المرور غير صحيحة' });
      }

      // التحقق من كلمة المرور
      const isValidPassword = await bcrypt.compare(password, user.password);
      if (!isValidPassword) {
        return res.status(401).json({ error: 'اسم المستخدم أو كلمة المرور غير صحيحة' });
      }

      // إنشاء توكن
      const token = jwt.sign(
        { 
          userId: user.id, 
          username: user.username, 
          role: user.role,
          department: user.department
        },
        JWT_SECRET,
        { expiresIn: '24h' }
      );

      // تسجيل النشاط
      db.run(`
        INSERT INTO activity_log (user_id, action, entity_type, details, ip_address, user_agent)
        VALUES (?, ?, ?, ?, ?, ?)
      `, [user.id, 'login', 'auth', 'تسجيل دخول ناجح', req.ip, req.get('User-Agent')]);

      res.json({
        message: 'تم تسجيل الدخول بنجاح',
        token,
        user: {
          id: user.id,
          username: user.username,
          full_name: user.full_name,
          role: user.role,
          department: user.department,
          email: user.email
        }
      });
    });
  } catch (error) {
    console.error('خطأ في تسجيل الدخول:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// تسجيل مستخدم جديد (للمديرين فقط)
router.post('/register', [
  body('username').isLength({ min: 3 }).withMessage('اسم المستخدم يجب أن يكون 3 أحرف على الأقل'),
  body('email').isEmail().withMessage('البريد الإلكتروني غير صحيح'),
  body('password').isLength({ min: 6 }).withMessage('كلمة المرور يجب أن تكون 6 أحرف على الأقل'),
  body('full_name').notEmpty().withMessage('الاسم الكامل مطلوب'),
  body('role').isIn(['user', 'manager', 'admin']).withMessage('الدور غير صحيح'),
  body('department').notEmpty().withMessage('القسم مطلوب')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { username, email, password, full_name, role, department } = req.body;

    // التحقق من وجود المستخدم
    db.get('SELECT id FROM users WHERE username = ? OR email = ?', [username, email], (err, existingUser) => {
      if (err) {
        return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
      }

      if (existingUser) {
        return res.status(400).json({ error: 'اسم المستخدم أو البريد الإلكتروني موجود مسبقاً' });
      }

      // تشفير كلمة المرور
      bcrypt.hash(password, 10).then(hashedPassword => {
        // إنشاء المستخدم
        db.run(`
          INSERT INTO users (username, email, password, full_name, role, department)
          VALUES (?, ?, ?, ?, ?, ?)
        `, [username, email, hashedPassword, full_name, role, department], function(err) {
          if (err) {
            return res.status(500).json({ error: 'فشل في إنشاء المستخدم' });
          }

          res.status(201).json({
            message: 'تم إنشاء المستخدم بنجاح',
            userId: this.lastID
          });
        });
      });
    });
  } catch (error) {
    console.error('خطأ في إنشاء المستخدم:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// تحديث الملف الشخصي
router.put('/profile', async (req, res) => {
  try {
    const { full_name, email, department } = req.body;
    const userId = req.user.userId; // من middleware المصادقة

    db.run(`
      UPDATE users 
      SET full_name = ?, email = ?, department = ?, updated_at = CURRENT_TIMESTAMP
      WHERE id = ?
    `, [full_name, email, department, userId], function(err) {
      if (err) {
        return res.status(500).json({ error: 'فشل في تحديث الملف الشخصي' });
      }

      res.json({ message: 'تم تحديث الملف الشخصي بنجاح' });
    });
  } catch (error) {
    console.error('خطأ في تحديث الملف الشخصي:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// تغيير كلمة المرور
router.put('/change-password', [
  body('currentPassword').notEmpty().withMessage('كلمة المرور الحالية مطلوبة'),
  body('newPassword').isLength({ min: 6 }).withMessage('كلمة المرور الجديدة يجب أن تكون 6 أحرف على الأقل')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { currentPassword, newPassword } = req.body;
    const userId = req.user.userId;

    // التحقق من كلمة المرور الحالية
    db.get('SELECT password FROM users WHERE id = ?', [userId], async (err, user) => {
      if (err) {
        return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
      }

      const isValidPassword = await bcrypt.compare(currentPassword, user.password);
      if (!isValidPassword) {
        return res.status(400).json({ error: 'كلمة المرور الحالية غير صحيحة' });
      }

      // تشفير كلمة المرور الجديدة
      const hashedNewPassword = await bcrypt.hash(newPassword, 10);
      
      db.run('UPDATE users SET password = ? WHERE id = ?', [hashedNewPassword, userId], function(err) {
        if (err) {
          return res.status(500).json({ error: 'فشل في تغيير كلمة المرور' });
        }

        res.json({ message: 'تم تغيير كلمة المرور بنجاح' });
      });
    });
  } catch (error) {
    console.error('خطأ في تغيير كلمة المرور:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// تسجيل الخروج
router.post('/logout', (req, res) => {
  try {
    const userId = req.user?.userId;
    
    if (userId) {
      // تسجيل النشاط
      db.run(`
        INSERT INTO activity_log (user_id, action, entity_type, details, ip_address, user_agent)
        VALUES (?, ?, ?, ?, ?, ?)
      `, [userId, 'logout', 'auth', 'تسجيل خروج', req.ip, req.get('User-Agent')]);
    }

    res.json({ message: 'تم تسجيل الخروج بنجاح' });
  } catch (error) {
    console.error('خطأ في تسجيل الخروج:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// التحقق من صحة التوكن
router.get('/verify', (req, res) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];
    
    if (!token) {
      return res.status(401).json({ error: 'التوكن مطلوب' });
    }

    jwt.verify(token, JWT_SECRET, (err, decoded) => {
      if (err) {
        return res.status(401).json({ error: 'التوكن غير صحيح أو منتهي الصلاحية' });
      }

      res.json({ 
        valid: true, 
        user: decoded 
      });
    });
  } catch (error) {
    console.error('خطأ في التحقق من التوكن:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

module.exports = router;