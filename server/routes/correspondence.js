const express = require('express');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const { v4: uuidv4 } = require('uuid');
const { body, validationResult } = require('express-validator');
const { db } = require('../database/init');
const { 
  authenticateToken, 
  requireRole, 
  logActivity, 
  validateCorrespondenceData,
  validateFileSize,
  validateFileType
} = require('../middleware/auth');

const router = express.Router();

// إعداد multer للملفات
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const uploadPath = path.join(__dirname, '../uploads/attachments');
    if (!fs.existsSync(uploadPath)) {
      fs.mkdirSync(uploadPath, { recursive: true });
    }
    cb(null, uploadPath);
  },
  filename: (req, file, cb) => {
    const uniqueName = `${uuidv4()}-${Date.now()}${path.extname(file.originalname)}`;
    cb(null, uniqueName);
  }
});

const upload = multer({ 
  storage,
  limits: { fileSize: 10 * 1024 * 1024 } // 10MB
});

// إنشاء مراسلة جديدة
router.post('/', 
  authenticateToken,
  upload.array('attachments', 5),
  validateCorrespondenceData,
  validateFileSize(10),
  validateFileType(),
  logActivity('create', 'correspondence'),
  async (req, res) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const {
        type,
        subject,
        content,
        sender,
        recipient,
        date_received,
        date_sent,
        priority,
        category,
        tags,
        assigned_to
      } = req.body;

      // إنشاء رقم مرجعي
      const referenceNumber = `${type === 'incoming' ? 'IN' : 'OUT'}-${Date.now()}`;

      db.run(`
        INSERT INTO correspondence (
          reference_number, type, subject, content, sender, recipient,
          date_received, date_sent, priority, category, tags,
          assigned_to, created_by, status
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      `, [
        referenceNumber, type, subject, content, sender, recipient,
        date_received || null, date_sent || null, priority || 'normal',
        category, tags, assigned_to || null, req.user.userId, 'pending'
      ], function(err) {
        if (err) {
          return res.status(500).json({ error: 'فشل في إنشاء المراسلة' });
        }

        const correspondenceId = this.lastID;

        // رفع المرفقات
        if (req.files && req.files.length > 0) {
          const attachments = req.files.map(file => [
            correspondenceId,
            file.filename,
            file.originalname,
            file.path,
            file.size,
            file.mimetype,
            req.user.userId
          ]);

          const placeholders = attachments.map(() => '(?, ?, ?, ?, ?, ?, ?)').join(',');
          const values = attachments.flat();

          db.run(`
            INSERT INTO attachments (
              correspondence_id, filename, original_name, file_path,
              file_size, mime_type, uploaded_by
            ) VALUES ${placeholders}
          `, values, function(err) {
            if (err) {
              console.error('فشل في رفع المرفقات:', err);
            }
          });
        }

        res.status(201).json({
          message: 'تم إنشاء المراسلة بنجاح',
          correspondenceId,
          referenceNumber
        });
      });
    } catch (error) {
      console.error('خطأ في إنشاء المراسلة:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// الحصول على جميع المراسلات مع فلترة
router.get('/', authenticateToken, (req, res) => {
  try {
    const {
      type,
      status,
      priority,
      category,
      assigned_to,
      date_from,
      date_to,
      search,
      page = 1,
      limit = 20
    } = req.query;

    let whereClause = 'WHERE 1=1';
    const params = [];
    let paramIndex = 1;

    if (type) {
      whereClause += ` AND type = ?`;
      params.push(type);
    }

    if (status) {
      whereClause += ` AND status = ?`;
      params.push(status);
    }

    if (priority) {
      whereClause += ` AND priority = ?`;
      params.push(priority);
    }

    if (category) {
      whereClause += ` AND category = ?`;
      params.push(category);
    }

    if (assigned_to) {
      whereClause += ` AND assigned_to = ?`;
      params.push(assigned_to);
    }

    if (date_from) {
      whereClause += ` AND created_at >= ?`;
      params.push(date_from);
    }

    if (date_to) {
      whereClause += ` AND created_at <= ?`;
      params.push(date_to);
    }

    if (search) {
      whereClause += ` AND (subject LIKE ? OR content LIKE ? OR sender LIKE ? OR recipient LIKE ?)`;
      const searchTerm = `%${search}%`;
      params.push(searchTerm, searchTerm, searchTerm, searchTerm);
    }

    // التحقق من الصلاحيات
    if (req.user.role === 'user') {
      whereClause += ` AND (created_by = ? OR assigned_to = ?)`;
      params.push(req.user.userId, req.user.userId);
    }

    const offset = (page - 1) * limit;
    const countQuery = `SELECT COUNT(*) as total FROM correspondence ${whereClause}`;
    const dataQuery = `
      SELECT 
        c.*,
        u1.full_name as created_by_name,
        u2.full_name as assigned_to_name
      FROM correspondence c
      LEFT JOIN users u1 ON c.created_by = u1.id
      LEFT JOIN users u2 ON c.assigned_to = u2.id
      ${whereClause}
      ORDER BY c.created_at DESC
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
          correspondence: rows,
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
    console.error('خطأ في جلب المراسلات:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// الحصول على مراسلة واحدة
router.get('/:id', authenticateToken, (req, res) => {
  try {
    const { id } = req.params;

    db.get(`
      SELECT 
        c.*,
        u1.full_name as created_by_name,
        u2.full_name as assigned_to_name
      FROM correspondence c
      LEFT JOIN users u1 ON c.created_by = u1.id
      LEFT JOIN users u2 ON c.assigned_to = u2.id
      WHERE c.id = ?
    `, [id], (err, correspondence) => {
      if (err) {
        return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
      }

      if (!correspondence) {
        return res.status(404).json({ error: 'المراسلة غير موجودة' });
      }

      // التحقق من الصلاحيات
      if (req.user.role === 'user' && 
          correspondence.created_by !== req.user.userId && 
          correspondence.assigned_to !== req.user.userId) {
        return res.status(403).json({ error: 'صلاحيات غير كافية' });
      }

      // جلب المرفقات
      db.all('SELECT * FROM attachments WHERE correspondence_id = ?', [id], (err, attachments) => {
        if (err) {
          console.error('فشل في جلب المرفقات:', err);
        }

        res.json({
          ...correspondence,
          attachments: attachments || []
        });
      });
    });
  } catch (error) {
    console.error('خطأ في جلب المراسلة:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// تحديث مراسلة
router.put('/:id', 
  authenticateToken,
  validateCorrespondenceData,
  logActivity('update', 'correspondence'),
  (req, res) => {
    try {
      const { id } = req.params;
      const {
        subject,
        content,
        sender,
        recipient,
        date_received,
        date_sent,
        priority,
        status,
        category,
        tags,
        assigned_to
      } = req.body;

      // التحقق من وجود المراسلة
      db.get('SELECT * FROM correspondence WHERE id = ?', [id], (err, correspondence) => {
        if (err) {
          return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
        }

        if (!correspondence) {
          return res.status(404).json({ error: 'المراسلة غير موجودة' });
        }

        // التحقق من الصلاحيات
        if (req.user.role === 'user' && correspondence.created_by !== req.user.userId) {
          return res.status(403).json({ error: 'صلاحيات غير كافية' });
        }

        db.run(`
          UPDATE correspondence 
          SET subject = ?, content = ?, sender = ?, recipient = ?,
              date_received = ?, date_sent = ?, priority = ?, status = ?,
              category = ?, tags = ?, assigned_to = ?, updated_at = CURRENT_TIMESTAMP
          WHERE id = ?
        `, [
          subject, content, sender, recipient, date_received, date_sent,
          priority, status, category, tags, assigned_to, id
        ], function(err) {
          if (err) {
            return res.status(500).json({ error: 'فشل في تحديث المراسلة' });
          }

          res.json({ message: 'تم تحديث المراسلة بنجاح' });
        });
      });
    } catch (error) {
      console.error('خطأ في تحديث المراسلة:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// حذف مراسلة
router.delete('/:id', 
  authenticateToken,
  requireRole(['admin', 'manager']),
  logActivity('delete', 'correspondence'),
  (req, res) => {
    try {
      const { id } = req.params;

      // حذف المرفقات أولاً
      db.run('DELETE FROM attachments WHERE correspondence_id = ?', [id], (err) => {
        if (err) {
          console.error('فشل في حذف المرفقات:', err);
        }

        // حذف المراسلة
        db.run('DELETE FROM correspondence WHERE id = ?', [id], function(err) {
          if (err) {
            return res.status(500).json({ error: 'فشل في حذف المراسلة' });
          }

          res.json({ message: 'تم حذف المراسلة بنجاح' });
        });
      });
    } catch (error) {
      console.error('خطأ في حذف المراسلة:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// رفع مرفقات إضافية
router.post('/:id/attachments',
  authenticateToken,
  upload.array('attachments', 5),
  validateFileSize(10),
  validateFileType(),
  logActivity('upload_attachment', 'correspondence'),
  (req, res) => {
    try {
      const { id } = req.params;

      if (!req.files || req.files.length === 0) {
        return res.status(400).json({ error: 'لا توجد ملفات للرفع' });
      }

      const attachments = req.files.map(file => [
        id,
        file.filename,
        file.originalname,
        file.path,
        file.size,
        file.mimetype,
        req.user.userId
      ]);

      const placeholders = attachments.map(() => '(?, ?, ?, ?, ?, ?, ?)').join(',');
      const values = attachments.flat();

      db.run(`
        INSERT INTO attachments (
          correspondence_id, filename, original_name, file_path,
          file_size, mime_type, uploaded_by
        ) VALUES ${placeholders}
      `, values, function(err) {
        if (err) {
          return res.status(500).json({ error: 'فشل في رفع المرفقات' });
        }

        res.json({ 
          message: 'تم رفع المرفقات بنجاح',
          count: req.files.length
        });
      });
    } catch (error) {
      console.error('خطأ في رفع المرفقات:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// حذف مرفق
router.delete('/:id/attachments/:attachmentId',
  authenticateToken,
  logActivity('delete_attachment', 'correspondence'),
  (req, res) => {
    try {
      const { id, attachmentId } = req.params;

      db.get('SELECT * FROM attachments WHERE id = ? AND correspondence_id = ?', 
        [attachmentId, id], (err, attachment) => {
        if (err) {
          return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
        }

        if (!attachment) {
          return res.status(404).json({ error: 'المرفق غير موجود' });
        }

        // حذف الملف من النظام
        if (fs.existsSync(attachment.file_path)) {
          fs.unlinkSync(attachment.file_path);
        }

        // حذف المرفق من قاعدة البيانات
        db.run('DELETE FROM attachments WHERE id = ?', [attachmentId], function(err) {
          if (err) {
            return res.status(500).json({ error: 'فشل في حذف المرفق' });
          }

          res.json({ message: 'تم حذف المرفق بنجاح' });
        });
      });
    } catch (error) {
      console.error('خطأ في حذف المرفق:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

module.exports = router;