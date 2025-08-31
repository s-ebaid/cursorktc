const express = require('express');
const bcrypt = require('bcryptjs');
const { body, validationResult } = require('express-validator');
const { db } = require('../database/init');
const { 
  authenticateToken, 
  requireRole, 
  requireOwnershipOrRole,
  logActivity 
} = require('../middleware/auth');

const router = express.Router();

// الحصول على جميع المستخدمين (للمديرين فقط)
router.get('/', 
  authenticateToken, 
  requireRole(['admin', 'manager']),
  (req, res) => {
    try {
      const { role, department, is_active, search, page = 1, limit = 20 } = req.query;
      
      let whereClause = 'WHERE 1=1';
      const params = [];

      if (role) {
        whereClause += ' AND role = ?';
        params.push(role);
      }

      if (department) {
        whereClause += ' AND department = ?';
        params.push(department);
      }

      if (is_active !== undefined) {
        whereClause += ' AND is_active = ?';
        params.push(is_active === 'true' ? 1 : 0);
      }

      if (search) {
        whereClause += ' AND (username LIKE ? OR full_name LIKE ? OR email LIKE ?)';
        const searchTerm = `%${search}%`;
        params.push(searchTerm, searchTerm, searchTerm);
      }

      const offset = (page - 1) * limit;
      const countQuery = `SELECT COUNT(*) as total FROM users ${whereClause}`;
      const dataQuery = `
        SELECT id, username, email, full_name, role, department, is_active, created_at, updated_at
        FROM users ${whereClause}
        ORDER BY created_at DESC
        LIMIT ? OFFSET ?
      `;

      db.get(countQuery, params, (err, countResult) => {
        if (err) {
          return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
        }

        const total = countResult.total;
        const totalPages = Math.ceil(total / limit);

        db.all(dataQuery, [...params, limit, offset], (err, rows) => {
          if (err) {
            return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
          }

          res.json({
            users: rows,
            pagination: {
              currentPage: parseInt(page),
              totalPages,
              totalItems: total,
              itemsPerPage: parseInt(limit)
            }
          });
        });
      });
    } catch (error) {
      console.error('خطأ في جلب المستخدمين:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// الحصول على مستخدم واحد
router.get('/:id', 
  authenticateToken, 
  requireOwnershipOrRole(['admin', 'manager']),
  (req, res) => {
    try {
      const { id } = req.params;

      db.get(`
        SELECT id, username, email, full_name, role, department, is_active, created_at, updated_at
        FROM users WHERE id = ?
      `, [id], (err, user) => {
        if (err) {
          return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
        }

        if (!user) {
          return res.status(404).json({ error: 'المستخدم غير موجود' });
        }

        res.json(user);
      });
    } catch (error) {
      console.error('خطأ في جلب المستخدم:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// إنشاء مستخدم جديد (للمديرين فقط)
router.post('/', 
  authenticateToken, 
  requireRole(['admin', 'manager']),
  [
    body('username').isLength({ min: 3 }).withMessage('اسم المستخدم يجب أن يكون 3 أحرف على الأقل'),
    body('email').isEmail().withMessage('البريد الإلكتروني غير صحيح'),
    body('password').isLength({ min: 6 }).withMessage('كلمة المرور يجب أن تكون 6 أحرف على الأقل'),
    body('full_name').notEmpty().withMessage('الاسم الكامل مطلوب'),
    body('role').isIn(['user', 'manager', 'admin']).withMessage('الدور غير صحيح'),
    body('department').notEmpty().withMessage('القسم مطلوب')
  ],
  logActivity('create', 'user'),
  async (req, res) => {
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
  }
);

// تحديث مستخدم
router.put('/:id', 
  authenticateToken, 
  requireOwnershipOrRole(['admin', 'manager']),
  [
    body('full_name').notEmpty().withMessage('الاسم الكامل مطلوب'),
    body('email').isEmail().withMessage('البريد الإلكتروني غير صحيح'),
    body('department').notEmpty().withMessage('القسم مطلوب')
  ],
  logActivity('update', 'user'),
  (req, res) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { id } = req.params;
      const { full_name, email, department, role, is_active } = req.body;

      // التحقق من وجود المستخدم
      db.get('SELECT * FROM users WHERE id = ?', [id], (err, user) => {
        if (err) {
          return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
        }

        if (!user) {
          return res.status(404).json({ error: 'المستخدم غير موجود' });
        }

        // التحقق من الصلاحيات
        if (req.user.role !== 'admin' && role && role !== user.role) {
          return res.status(403).json({ error: 'لا يمكن تغيير دور المستخدم' });
        }

        // التحقق من عدم تغيير دور المستخدم لنفسه
        if (req.user.userId === parseInt(id) && role && role !== user.role) {
          return res.status(403).json({ error: 'لا يمكن تغيير دورك' });
        }

        let updateQuery = `
          UPDATE users 
          SET full_name = ?, email = ?, department = ?, updated_at = CURRENT_TIMESTAMP
        `;
        let params = [full_name, email, department];

        if (role && req.user.role === 'admin') {
          updateQuery += ', role = ?';
          params.push(role);
        }

        if (is_active !== undefined && req.user.role === 'admin') {
          updateQuery += ', is_active = ?';
          params.push(is_active ? 1 : 0);
        }

        updateQuery += ' WHERE id = ?';
        params.push(id);

        db.run(updateQuery, params, function(err) {
          if (err) {
            return res.status(500).json({ error: 'فشل في تحديث المستخدم' });
          }

          res.json({ message: 'تم تحديث المستخدم بنجاح' });
        });
      });
    } catch (error) {
      console.error('خطأ في تحديث المستخدم:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// حذف مستخدم (للمديرين فقط)
router.delete('/:id', 
  authenticateToken, 
  requireRole(['admin']),
  logActivity('delete', 'user'),
  (req, res) => {
    try {
      const { id } = req.params;

      // منع حذف المستخدم لنفسه
      if (req.user.userId === parseInt(id)) {
        return res.status(400).json({ error: 'لا يمكن حذف حسابك' });
      }

      // التحقق من وجود المستخدم
      db.get('SELECT * FROM users WHERE id = ?', [id], (err, user) => {
        if (err) {
          return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
        }

        if (!user) {
          return res.status(404).json({ error: 'المستخدم غير موجود' });
        }

        // حذف المستخدم
        db.run('DELETE FROM users WHERE id = ?', [id], function(err) {
          if (err) {
            return res.status(500).json({ error: 'فشل في حذف المستخدم' });
          }

          res.json({ message: 'تم حذف المستخدم بنجاح' });
        });
      });
    } catch (error) {
      console.error('خطأ في حذف المستخدم:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// إعادة تعيين كلمة المرور (للمديرين فقط)
router.post('/:id/reset-password', 
  authenticateToken, 
  requireRole(['admin', 'manager']),
  [
    body('newPassword').isLength({ min: 6 }).withMessage('كلمة المرور يجب أن تكون 6 أحرف على الأقل')
  ],
  logActivity('reset_password', 'user'),
  async (req, res) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { id } = req.params;
      const { newPassword } = req.body;

      // التحقق من وجود المستخدم
      db.get('SELECT * FROM users WHERE id = ?', [id], (err, user) => {
        if (err) {
          return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
        }

        if (!user) {
          return res.status(404).json({ error: 'المستخدم غير موجود' });
        }

        // تشفير كلمة المرور الجديدة
        bcrypt.hash(newPassword, 10).then(hashedPassword => {
          db.run('UPDATE users SET password = ? WHERE id = ?', [hashedPassword, id], function(err) {
            if (err) {
              return res.status(500).json({ error: 'فشل في إعادة تعيين كلمة المرور' });
            }

            res.json({ message: 'تم إعادة تعيين كلمة المرور بنجاح' });
          });
        });
      });
    } catch (error) {
      console.error('خطأ في إعادة تعيين كلمة المرور:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// الحصول على إحصائيات المستخدم
router.get('/:id/stats', 
  authenticateToken, 
  requireOwnershipOrRole(['admin', 'manager']),
  (req, res) => {
    try {
      const { id } = req.params;

      // إحصائيات المراسلات
      db.get(`
        SELECT 
          COUNT(*) as total_correspondence,
          COUNT(CASE WHEN type = 'incoming' THEN 1 END) as incoming_count,
          COUNT(CASE WHEN type = 'outgoing' THEN 1 END) as outgoing_count,
          COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending_count,
          COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed_count
        FROM correspondence 
        WHERE created_by = ? OR assigned_to = ?
      `, [id, id], (err, correspondenceStats) => {
        if (err) {
          return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
        }

        // إحصائيات النشاط
        db.get(`
          SELECT COUNT(*) as total_activities
          FROM activity_log 
          WHERE user_id = ?
        `, [id], (err, activityStats) => {
          if (err) {
            return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
          }

          res.json({
            correspondence: correspondenceStats,
            activities: activityStats
          });
        });
      });
    } catch (error) {
      console.error('خطأ في جلب إحصائيات المستخدم:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// الحصول على الأقسام
router.get('/departments/list', authenticateToken, (req, res) => {
  try {
    db.all('SELECT DISTINCT department FROM users WHERE department IS NOT NULL ORDER BY department', (err, rows) => {
      if (err) {
        return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
      }

      res.json(rows.map(row => row.department));
    });
  } catch (error) {
    console.error('خطأ في جلب الأقسام:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

module.exports = router;