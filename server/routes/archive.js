const express = require('express');
const { db } = require('../database/init');
const { authenticateToken, requireRole, logActivity } = require('../middleware/auth');

const router = express.Router();

// البحث في الأرشيف
router.get('/search', authenticateToken, (req, res) => {
  try {
    const {
      query,
      type,
      status,
      priority,
      category,
      date_from,
      date_to,
      sender,
      recipient,
      assigned_to,
      created_by,
      tags,
      page = 1,
      limit = 20,
      sort_by = 'created_at',
      sort_order = 'DESC'
    } = req.query;

    let whereClause = 'WHERE 1=1';
    const params = [];

    // البحث النصي
    if (query) {
      whereClause += ` AND (
        subject LIKE ? OR 
        content LIKE ? OR 
        reference_number LIKE ? OR
        sender LIKE ? OR 
        recipient LIKE ?
      )`;
      const searchTerm = `%${query}%`;
      params.push(searchTerm, searchTerm, searchTerm, searchTerm, searchTerm);
    }

    // فلترة حسب النوع
    if (type) {
      whereClause += ' AND type = ?';
      params.push(type);
    }

    // فلترة حسب الحالة
    if (status) {
      whereClause += ' AND status = ?';
      params.push(status);
    }

    // فلترة حسب الأولوية
    if (priority) {
      whereClause += ' AND priority = ?';
      params.push(priority);
    }

    // فلترة حسب الفئة
    if (category) {
      whereClause += ' AND category = ?';
      params.push(category);
    }

    // فلترة حسب التاريخ
    if (date_from) {
      whereClause += ' AND created_at >= ?';
      params.push(date_from);
    }

    if (date_to) {
      whereClause += ' AND created_at <= ?';
      params.push(date_to);
    }

    // فلترة حسب المرسل
    if (sender) {
      whereClause += ' AND sender LIKE ?';
      params.push(`%${sender}%`);
    }

    // فلترة حسب المستلم
    if (recipient) {
      whereClause += ' AND recipient LIKE ?';
      params.push(`%${recipient}%`);
    }

    // فلترة حسب المكلف
    if (assigned_to) {
      whereClause += ' AND assigned_to = ?';
      params.push(assigned_to);
    }

    // فلترة حسب المنشئ
    if (created_by) {
      whereClause += ' AND created_by = ?';
      params.push(created_by);
    }

    // فلترة حسب العلامات
    if (tags) {
      whereClause += ' AND tags LIKE ?';
      params.push(`%${tags}%`);
    }

    // التحقق من الصلاحيات
    if (req.user.role === 'user') {
      whereClause += ' AND (created_by = ? OR assigned_to = ?)';
      params.push(req.user.userId, req.user.userId);
    }

    // التحقق من صحة الترتيب
    const allowedSortFields = ['created_at', 'updated_at', 'subject', 'priority', 'status'];
    const allowedSortOrders = ['ASC', 'DESC'];
    
    const sortField = allowedSortFields.includes(sort_by) ? sort_by : 'created_at';
    const sortOrder = allowedSortOrders.includes(sort_order.toUpperCase()) ? sort_order.toUpperCase() : 'DESC';

    const offset = (page - 1) * limit;
    const countQuery = `SELECT COUNT(*) as total FROM correspondence ${whereClause}`;
    const dataQuery = `
      SELECT 
        c.*,
        u1.full_name as created_by_name,
        u2.full_name as assigned_to_name,
        (SELECT COUNT(*) FROM attachments WHERE correspondence_id = c.id) as attachments_count
      FROM correspondence c
      LEFT JOIN users u1 ON c.created_by = u1.id
      LEFT JOIN users u2 ON c.assigned_to = u2.id
      ${whereClause}
      ORDER BY c.${sortField} ${sortOrder}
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
          results: rows,
          pagination: {
            currentPage: parseInt(page),
            totalPages,
            totalItems: total,
            itemsPerPage: parseInt(limit)
          },
          filters: {
            query,
            type,
            status,
            priority,
            category,
            date_from,
            date_to,
            sender,
            recipient,
            assigned_to,
            created_by,
            tags
          }
        });
      });
    });
  } catch (error) {
    console.error('خطأ في البحث في الأرشيف:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// الحصول على إحصائيات الأرشيف
router.get('/stats', authenticateToken, (req, res) => {
  try {
    const { date_from, date_to, department } = req.query;
    
    let whereClause = 'WHERE 1=1';
    const params = [];

    if (date_from) {
      whereClause += ' AND c.created_at >= ?';
      params.push(date_from);
    }

    if (date_to) {
      whereClause += ' AND c.created_at <= ?';
      params.push(date_to);
    }

    if (department) {
      whereClause += ' AND u.department = ?';
      params.push(department);
    }

    // التحقق من الصلاحيات
    if (req.user.role === 'user') {
      whereClause += ' AND (c.created_by = ? OR c.assigned_to = ?)';
      params.push(req.user.userId, req.user.userId);
    }

    const statsQuery = `
      SELECT 
        COUNT(*) as total_correspondence,
        COUNT(CASE WHEN c.type = 'incoming' THEN 1 END) as incoming_count,
        COUNT(CASE WHEN c.type = 'outgoing' THEN 1 END) as outgoing_count,
        COUNT(CASE WHEN c.status = 'pending' THEN 1 END) as pending_count,
        COUNT(CASE WHEN c.status = 'in_progress' THEN 1 END) as in_progress_count,
        COUNT(CASE WHEN c.status = 'completed' THEN 1 END) as completed_count,
        COUNT(CASE WHEN c.status = 'archived' THEN 1 END) as archived_count,
        COUNT(CASE WHEN c.priority = 'urgent' THEN 1 END) as urgent_count,
        COUNT(CASE WHEN c.priority = 'high' THEN 1 END) as high_count,
        COUNT(CASE WHEN c.priority = 'normal' THEN 1 END) as normal_count,
        COUNT(CASE WHEN c.priority = 'low' THEN 1 END) as low_count
      FROM correspondence c
      LEFT JOIN users u ON c.created_by = u.id
      ${whereClause}
    `;

    db.get(statsQuery, params, (err, stats) => {
      if (err) {
        return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
      }

      // إحصائيات حسب الشهر
      const monthlyQuery = `
        SELECT 
          strftime('%Y-%m', c.created_at) as month,
          COUNT(*) as count
        FROM correspondence c
        LEFT JOIN users u ON c.created_by = u.id
        ${whereClause}
        GROUP BY strftime('%Y-%m', c.created_at)
        ORDER BY month DESC
        LIMIT 12
      `;

      db.all(monthlyQuery, params, (err, monthlyStats) => {
        if (err) {
          console.error('فشل في جلب الإحصائيات الشهرية:', err);
        }

        // إحصائيات حسب الفئة
        const categoryQuery = `
          SELECT 
            c.category,
            COUNT(*) as count
          FROM correspondence c
          LEFT JOIN users u ON c.created_by = u.id
          ${whereClause}
          GROUP BY c.category
          ORDER BY count DESC
          LIMIT 10
        `;

        db.all(categoryQuery, params, (err, categoryStats) => {
          if (err) {
            console.error('فشل في جلب إحصائيات الفئات:', err);
          }

          res.json({
            general: stats,
            monthly: monthlyStats || [],
            categories: categoryStats || []
          });
        });
      });
    });
  } catch (error) {
    console.error('خطأ في جلب إحصائيات الأرشيف:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// تصدير الأرشيف
router.get('/export', 
  authenticateToken, 
  requireRole(['admin', 'manager']),
  logActivity('export_archive', 'archive'),
  (req, res) => {
    try {
      const { format = 'json', ...filters } = req.query;
      
      // تطبيق نفس الفلاتر المستخدمة في البحث
      let whereClause = 'WHERE 1=1';
      const params = [];

      Object.keys(filters).forEach(key => {
        if (filters[key]) {
          switch (key) {
            case 'type':
            case 'status':
            case 'priority':
            case 'category':
            case 'assigned_to':
            case 'created_by':
              whereClause += ` AND ${key} = ?`;
              params.push(filters[key]);
              break;
            case 'date_from':
              whereClause += ' AND created_at >= ?';
              params.push(filters[key]);
              break;
            case 'date_to':
              whereClause += ' AND created_at <= ?';
              params.push(filters[key]);
              break;
            case 'sender':
            case 'recipient':
              whereClause += ` AND ${key} LIKE ?`;
              params.push(`%${filters[key]}%`);
              break;
          }
        }
      });

      const exportQuery = `
        SELECT 
          c.*,
          u1.full_name as created_by_name,
          u2.full_name as assigned_to_name
        FROM correspondence c
        LEFT JOIN users u1 ON c.created_by = u1.id
        LEFT JOIN users u2 ON c.assigned_to = u2.id
        ${whereClause}
        ORDER BY c.created_at DESC
      `;

      db.all(exportQuery, params, (err, rows) => {
        if (err) {
          return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
        }

        if (format === 'csv') {
          // تصدير كـ CSV
          const csvHeaders = [
            'الرقم المرجعي',
            'النوع',
            'الموضوع',
            'المرسل',
            'المستلم',
            'الأولوية',
            'الحالة',
            'الفئة',
            'تاريخ الإنشاء',
            'المنشئ',
            'المكلف'
          ];

          const csvData = rows.map(row => [
            row.reference_number,
            row.type === 'incoming' ? 'وارد' : 'صادر',
            row.subject,
            row.sender,
            row.recipient,
            row.priority,
            row.status,
            row.category,
            row.created_at,
            row.created_by_name,
            row.assigned_to_name
          ]);

          const csvContent = [csvHeaders, ...csvData]
            .map(row => row.map(field => `"${field || ''}"`).join(','))
            .join('\n');

          res.setHeader('Content-Type', 'text/csv');
          res.setHeader('Content-Disposition', `attachment; filename=archive-${Date.now()}.csv`);
          res.send(csvContent);
        } else {
          // تصدير كـ JSON
          res.setHeader('Content-Type', 'application/json');
          res.setHeader('Content-Disposition', `attachment; filename=archive-${Date.now()}.json`);
          res.json({
            export_date: new Date().toISOString(),
            filters: filters,
            total_records: rows.length,
            data: rows
          });
        }
      });
    } catch (error) {
      console.error('خطأ في تصدير الأرشيف:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// الحصول على المراسلات المؤرشفة
router.get('/archived', authenticateToken, (req, res) => {
  try {
    const { page = 1, limit = 20 } = req.query;
    
    let whereClause = 'WHERE c.status = "archived"';
    const params = [];

    // التحقق من الصلاحيات
    if (req.user.role === 'user') {
      whereClause += ' AND (c.created_by = ? OR c.assigned_to = ?)';
      params.push(req.user.userId, req.user.userId);
    }

    const offset = (page - 1) * limit;
    const countQuery = `SELECT COUNT(*) as total FROM correspondence c ${whereClause}`;
    const dataQuery = `
      SELECT 
        c.*,
        u1.full_name as created_by_name,
        u2.full_name as assigned_to_name
      FROM correspondence c
      LEFT JOIN users u1 ON c.created_by = u1.id
      LEFT JOIN users u2 ON c.assigned_to = u2.id
      ${whereClause}
      ORDER BY c.updated_at DESC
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
          archived: rows,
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
    console.error('خطأ في جلب المراسلات المؤرشفة:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// أرشفة مراسلة
router.post('/:id/archive', 
  authenticateToken, 
  requireRole(['admin', 'manager']),
  logActivity('archive', 'correspondence'),
  (req, res) => {
    try {
      const { id } = req.params;

      db.run('UPDATE correspondence SET status = "archived", updated_at = CURRENT_TIMESTAMP WHERE id = ?', 
        [id], function(err) {
        if (err) {
          return res.status(500).json({ error: 'فشل في أرشفة المراسلة' });
        }

        res.json({ message: 'تم أرشفة المراسلة بنجاح' });
      });
    } catch (error) {
      console.error('خطأ في أرشفة المراسلة:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

// إلغاء أرشفة مراسلة
router.post('/:id/unarchive', 
  authenticateToken, 
  requireRole(['admin', 'manager']),
  logActivity('unarchive', 'correspondence'),
  (req, res) => {
    try {
      const { id } = req.params;
      const { new_status = 'completed' } = req.body;

      db.run('UPDATE correspondence SET status = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?', 
        [new_status, id], function(err) {
        if (err) {
          return res.status(500).json({ error: 'فشل في إلغاء أرشفة المراسلة' });
        }

        res.json({ message: 'تم إلغاء أرشفة المراسلة بنجاح' });
      });
    } catch (error) {
      console.error('خطأ في إلغاء أرشفة المراسلة:', error);
      res.status(500).json({ error: 'خطأ في الخادم' });
    }
  }
);

module.exports = router;