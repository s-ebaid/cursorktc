const express = require('express');
const { db } = require('../database/init');
const { authenticateToken, requireRole } = require('../middleware/auth');

const router = express.Router();

// الحصول على إحصائيات لوحة التحكم الرئيسية
router.get('/overview', authenticateToken, (req, res) => {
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

    // إحصائيات عامة
    const overviewQuery = `
      SELECT 
        COUNT(*) as total_correspondence,
        COUNT(CASE WHEN c.type = 'incoming' THEN 1 END) as incoming_count,
        COUNT(CASE WHEN c.type = 'outgoing' THEN 1 END) as outgoing_count,
        COUNT(CASE WHEN c.status = 'pending' THEN 1 END) as pending_count,
        COUNT(CASE WHEN c.status = 'in_progress' THEN 1 END) as in_progress_count,
        COUNT(CASE WHEN c.status = 'completed' THEN 1 END) as completed_count,
        COUNT(CASE WHEN c.priority = 'urgent' THEN 1 END) as urgent_count,
        COUNT(CASE WHEN c.priority = 'high' THEN 1 END) as high_count
      FROM correspondence c
      LEFT JOIN users u ON c.created_by = u.id
      ${whereClause}
    `;

    db.get(overviewQuery, params, (err, overview) => {
      if (err) {
        return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
      }

      // إحصائيات حسب اليوم (آخر 7 أيام)
      const dailyQuery = `
        SELECT 
          DATE(c.created_at) as date,
          COUNT(*) as count,
          COUNT(CASE WHEN c.type = 'incoming' THEN 1 END) as incoming,
          COUNT(CASE WHEN c.type = 'outgoing' THEN 1 END) as outgoing
        FROM correspondence c
        LEFT JOIN users u ON c.created_by = u.id
        ${whereClause}
        AND c.created_at >= DATE('now', '-7 days')
        GROUP BY DATE(c.created_at)
        ORDER BY date DESC
      `;

      db.all(dailyQuery, params, (err, dailyStats) => {
        if (err) {
          console.error('فشل في جلب الإحصائيات اليومية:', err);
        }

        // إحصائيات حسب الأولوية
        const priorityQuery = `
          SELECT 
            c.priority,
            COUNT(*) as count
          FROM correspondence c
          LEFT JOIN users u ON c.created_by = u.id
          ${whereClause}
          GROUP BY c.priority
          ORDER BY 
            CASE c.priority 
              WHEN 'urgent' THEN 1
              WHEN 'high' THEN 2
              WHEN 'normal' THEN 3
              WHEN 'low' THEN 4
            END
        `;

        db.all(priorityQuery, params, (err, priorityStats) => {
          if (err) {
            console.error('فشل في جلب إحصائيات الأولوية:', err);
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

            // إحصائيات المستخدمين النشطين
            const activeUsersQuery = `
              SELECT 
                u.full_name,
                u.department,
                COUNT(c.id) as correspondence_count
              FROM users u
              LEFT JOIN correspondence c ON (u.id = c.created_by OR u.id = c.assigned_to)
              LEFT JOIN correspondence c2 ON c2.created_at >= DATE('now', '-30 days')
              WHERE u.is_active = 1
              GROUP BY u.id, u.full_name, u.department
              ORDER BY correspondence_count DESC
              LIMIT 10
            `;

            db.all(activeUsersQuery, [], (err, activeUsers) => {
              if (err) {
                console.error('فشل في جلب المستخدمين النشطين:', err);
              }

              res.json({
                overview,
                daily: dailyStats || [],
                priorities: priorityStats || [],
                categories: categoryStats || [],
                activeUsers: activeUsers || []
              });
            });
          });
        });
      });
    });
  } catch (error) {
    console.error('خطأ في جلب إحصائيات لوحة التحكم:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// الحصول على إحصائيات الأداء
router.get('/performance', authenticateToken, requireRole(['admin', 'manager']), (req, res) => {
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

    // متوسط وقت الإنجاز
    const avgCompletionQuery = `
      SELECT 
        AVG(JULIANDAY(c.updated_at) - JULIANDAY(c.created_at)) as avg_days,
        COUNT(*) as completed_count
      FROM correspondence c
      LEFT JOIN users u ON c.created_by = u.id
      ${whereClause}
      AND c.status = 'completed'
      AND c.updated_at IS NOT NULL
    `;

    db.get(avgCompletionQuery, params, (err, completionStats) => {
      if (err) {
        return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
      }

      // إحصائيات حسب القسم
      const departmentQuery = `
        SELECT 
          u.department,
          COUNT(c.id) as total_count,
          COUNT(CASE WHEN c.status = 'completed' THEN 1 END) as completed_count,
          COUNT(CASE WHEN c.status = 'pending' THEN 1 END) as pending_count,
          AVG(JULIANDAY(c.updated_at) - JULIANDAY(c.created_at)) as avg_completion_days
        FROM correspondence c
        LEFT JOIN users u ON c.created_by = u.id
        ${whereClause}
        GROUP BY u.department
        ORDER BY total_count DESC
      `;

      db.all(departmentQuery, params, (err, departmentStats) => {
        if (err) {
          console.error('فشل في جلب إحصائيات الأقسام:', err);
        }

        // إحصائيات حسب المستخدم
        const userPerformanceQuery = `
          SELECT 
            u.full_name,
            u.department,
            COUNT(c.id) as total_assigned,
            COUNT(CASE WHEN c.status = 'completed' THEN 1 END) as completed_count,
            AVG(JULIANDAY(c.updated_at) - JULIANDAY(c.created_at)) as avg_completion_days
          FROM users u
          LEFT JOIN correspondence c ON u.id = c.assigned_to
          LEFT JOIN correspondence c2 ON c2.created_at >= DATE('now', '-30 days')
          WHERE u.is_active = 1
          GROUP BY u.id, u.full_name, u.department
          ORDER BY total_assigned DESC
          LIMIT 20
        `;

        db.all(userPerformanceQuery, [], (err, userPerformance) => {
          if (err) {
            console.error('فشل في جلب أداء المستخدمين:', err);
          }

          res.json({
            completion: completionStats,
            departments: departmentStats || [],
            users: userPerformance || []
          });
        });
      });
    });
  } catch (error) {
    console.error('خطأ في جلب إحصائيات الأداء:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// الحصول على التقارير
router.get('/reports', authenticateToken, requireRole(['admin', 'manager']), (req, res) => {
  try {
    const { report_type, date_from, date_to, format = 'json' } = req.query;
    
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

    let reportQuery = '';
    let reportData = [];

    switch (report_type) {
      case 'monthly_summary':
        reportQuery = `
          SELECT 
            strftime('%Y-%m', c.created_at) as month,
            COUNT(*) as total,
            COUNT(CASE WHEN c.type = 'incoming' THEN 1 END) as incoming,
            COUNT(CASE WHEN c.type = 'outgoing' THEN 1 END) as outgoing,
            COUNT(CASE WHEN c.status = 'completed' THEN 1 END) as completed,
            COUNT(CASE WHEN c.priority = 'urgent' THEN 1 END) as urgent
          FROM correspondence c
          ${whereClause}
          GROUP BY strftime('%Y-%m', c.created_at)
          ORDER BY month DESC
          LIMIT 12
        `;
        break;

      case 'department_analysis':
        reportQuery = `
          SELECT 
            u.department,
            COUNT(c.id) as total,
            COUNT(CASE WHEN c.type = 'incoming' THEN 1 END) as incoming,
            COUNT(CASE WHEN c.type = 'outgoing' THEN 1 END) as outgoing,
            COUNT(CASE WHEN c.status = 'pending' THEN 1 END) as pending,
            COUNT(CASE WHEN c.status = 'completed' THEN 1 END) as completed
          FROM correspondence c
          LEFT JOIN users u ON c.created_by = u.id
          ${whereClause}
          GROUP BY u.department
          ORDER BY total DESC
        `;
        break;

      case 'priority_distribution':
        reportQuery = `
          SELECT 
            c.priority,
            COUNT(*) as count,
            ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM correspondence c2 ${whereClause}), 2) as percentage
          FROM correspondence c
          ${whereClause}
          GROUP BY c.priority
          ORDER BY 
            CASE c.priority 
              WHEN 'urgent' THEN 1
              WHEN 'high' THEN 2
              WHEN 'normal' THEN 3
              WHEN 'low' THEN 4
            END
        `;
        break;

      case 'user_workload':
        reportQuery = `
          SELECT 
            u.full_name,
            u.department,
            COUNT(c.id) as total_assigned,
            COUNT(CASE WHEN c.status = 'pending' THEN 1 END) as pending,
            COUNT(CASE WHEN c.status = 'in_progress' THEN 1 END) as in_progress,
            COUNT(CASE WHEN c.status = 'completed' THEN 1 END) as completed
          FROM users u
          LEFT JOIN correspondence c ON u.id = c.assigned_to
          ${whereClause}
          WHERE u.is_active = 1
          GROUP BY u.id, u.full_name, u.department
          ORDER BY total_assigned DESC
        `;
        break;

      default:
        return res.status(400).json({ error: 'نوع التقرير غير صحيح' });
    }

    db.all(reportQuery, params, (err, rows) => {
      if (err) {
        return res.status(500).json({ error: 'خطأ في قاعدة البيانات' });
      }

      if (format === 'csv') {
        // تصدير كـ CSV
        const headers = Object.keys(rows[0] || {});
        const csvContent = [headers, ...rows.map(row => headers.map(header => row[header]))]
          .map(row => row.map(field => `"${field || ''}"`).join(','))
          .join('\n');

        res.setHeader('Content-Type', 'text/csv');
        res.setHeader('Content-Disposition', `attachment; filename=report-${report_type}-${Date.now()}.csv`);
        res.send(csvContent);
      } else {
        // تصدير كـ JSON
        res.json({
          report_type,
          generated_at: new Date().toISOString(),
          filters: { date_from, date_to },
          data: rows
        });
      }
    });
  } catch (error) {
    console.error('خطأ في إنشاء التقرير:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// الحصول على التنبيهات والإشعارات
router.get('/notifications', authenticateToken, (req, res) => {
  try {
    const { is_read, type, page = 1, limit = 20 } = req.query;
    
    let whereClause = 'WHERE n.user_id = ?';
    const params = [req.user.userId];

    if (is_read !== undefined) {
      whereClause += ' AND n.is_read = ?';
      params.push(is_read === 'true' ? 1 : 0);
    }

    if (type) {
      whereClause += ' AND n.type = ?';
      params.push(type);
    }

    const offset = (page - 1) * limit;
    const countQuery = `SELECT COUNT(*) as total FROM notifications n ${whereClause}`;
    const dataQuery = `
      SELECT * FROM notifications n
      ${whereClause}
      ORDER BY n.created_at DESC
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
          notifications: rows,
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
    console.error('خطأ في جلب الإشعارات:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// تحديث حالة الإشعار
router.put('/notifications/:id/read', authenticateToken, (req, res) => {
  try {
    const { id } = req.params;

    db.run('UPDATE notifications SET is_read = 1 WHERE id = ? AND user_id = ?', 
      [id, req.user.userId], function(err) {
      if (err) {
        return res.status(500).json({ error: 'فشل في تحديث الإشعار' });
      }

      res.json({ message: 'تم تحديث الإشعار بنجاح' });
    });
  } catch (error) {
    console.error('خطأ في تحديث الإشعار:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

// الحصول على سجل النشاطات
router.get('/activity-log', authenticateToken, (req, res) => {
  try {
    const { user_id, action, entity_type, page = 1, limit = 20 } = req.query;
    
    let whereClause = 'WHERE 1=1';
    const params = [];

    if (user_id) {
      whereClause += ' AND al.user_id = ?';
      params.push(user_id);
    }

    if (action) {
      whereClause += ' AND al.action = ?';
      params.push(action);
    }

    if (entity_type) {
      whereClause += ' AND al.entity_type = ?';
      params.push(entity_type);
    }

    // التحقق من الصلاحيات
    if (req.user.role === 'user') {
      whereClause += ' AND al.user_id = ?';
      params.push(req.user.userId);
    }

    const offset = (page - 1) * limit;
    const countQuery = `SELECT COUNT(*) as total FROM activity_log al ${whereClause}`;
    const dataQuery = `
      SELECT 
        al.*,
        u.full_name as user_name,
        u.department as user_department
      FROM activity_log al
      LEFT JOIN users u ON al.user_id = u.id
      ${whereClause}
      ORDER BY al.created_at DESC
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
          activities: rows,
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
    console.error('خطأ في جلب سجل النشاطات:', error);
    res.status(500).json({ error: 'خطأ في الخادم' });
  }
});

module.exports = router;