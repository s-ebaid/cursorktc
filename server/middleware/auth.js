const jwt = require('jsonwebtoken');
const { db } = require('../database/init');

const JWT_SECRET = process.env.JWT_SECRET || 'your-secret-key-change-in-production';

// التحقق من التوكن
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'التوكن مطلوب' });
  }

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({ error: 'التوكن غير صحيح أو منتهي الصلاحية' });
    }

    req.user = user;
    next();
  });
};

// التحقق من الصلاحيات
const requireRole = (roles) => {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: 'المصادقة مطلوبة' });
    }

    if (!roles.includes(req.user.role)) {
      return res.status(403).json({ error: 'صلاحيات غير كافية' });
    }

    next();
  };
};

// التحقق من أن المستخدم هو نفسه أو مدير
const requireOwnershipOrRole = (roles) => {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: 'المصادقة مطلوبة' });
    }

    const resourceUserId = parseInt(req.params.userId || req.body.userId);
    
    if (req.user.id === resourceUserId || roles.includes(req.user.role)) {
      next();
    } else {
      res.status(403).json({ error: 'صلاحيات غير كافية' });
    }
  };
};

// تسجيل النشاط
const logActivity = (action, entityType, entityId = null) => {
  return (req, res, next) => {
    const originalSend = res.send;
    
    res.send = function(data) {
      if (res.statusCode < 400 && req.user) {
        db.run(`
          INSERT INTO activity_log (user_id, action, entity_type, entity_id, details, ip_address, user_agent)
          VALUES (?, ?, ?, ?, ?, ?, ?)
        `, [
          req.user.userId,
          action,
          entityType,
          entityId,
          JSON.stringify(req.body),
          req.ip,
          req.get('User-Agent')
        ]);
      }
      
      originalSend.call(this, data);
    };
    
    next();
  };
};

// التحقق من صحة البيانات
const validateCorrespondenceData = (req, res, next) => {
  const { type, subject, priority, status } = req.body;
  
  const validTypes = ['incoming', 'outgoing'];
  const validPriorities = ['low', 'normal', 'high', 'urgent'];
  const validStatuses = ['pending', 'in_progress', 'completed', 'archived'];
  
  if (type && !validTypes.includes(type)) {
    return res.status(400).json({ error: 'نوع المراسلة غير صحيح' });
  }
  
  if (priority && !validPriorities.includes(priority)) {
    return res.status(400).json({ error: 'الأولوية غير صحيحة' });
  }
  
  if (status && !validStatuses.includes(status)) {
    return res.status(400).json({ error: 'الحالة غير صحيحة' });
  }
  
  if (!subject || subject.trim().length < 3) {
    return res.status(400).json({ error: 'الموضوع يجب أن يكون 3 أحرف على الأقل' });
  }
  
  next();
};

// التحقق من حجم الملف
const validateFileSize = (maxSizeMB = 10) => {
  return (req, res, next) => {
    if (req.file && req.file.size > maxSizeMB * 1024 * 1024) {
      return res.status(400).json({ 
        error: `حجم الملف يجب أن يكون أقل من ${maxSizeMB} ميجابايت` 
      });
    }
    next();
  };
};

// التحقق من نوع الملف
const validateFileType = (allowedTypes = ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png']) => {
  return (req, res, next) => {
    if (req.file) {
      const fileExtension = req.file.originalname.split('.').pop().toLowerCase();
      if (!allowedTypes.includes(fileExtension)) {
        return res.status(400).json({ 
          error: `نوع الملف غير مسموح به. الأنواع المسموحة: ${allowedTypes.join(', ')}` 
        });
      }
    }
    next();
  };
};

module.exports = {
  authenticateToken,
  requireRole,
  requireOwnershipOrRole,
  logActivity,
  validateCorrespondenceData,
  validateFileSize,
  validateFileType
};