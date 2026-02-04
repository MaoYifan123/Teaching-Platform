const express = require('express');
const router = express.Router();
const db = require('../config/database');

// 创建班级（教师）
router.post('/create', async (req, res) => {
    try {
        const { classCode, className, teacherId, description } = req.body;
        
        if (!classCode || !className || !teacherId) {
            return res.status(400).json({ success: false, message: '缺少必要参数' });
        }
        
        // 将 user_id 转换为数字 ID
        const [teacherData] = await db.query('SELECT id FROM users WHERE user_id = ?', [teacherId]);
        if (teacherData.length === 0) {
            return res.status(400).json({ success: false, message: '教师不存在' });
        }
        const teacherNumericId = teacherData[0].id;
        
        // 检查班级号是否已存在
        const [existing] = await db.query('SELECT * FROM classes WHERE class_code = ?', [classCode]);
        if (existing.length > 0) {
            return res.status(400).json({ success: false, message: '班级号已存在' });
        }
        
        const [result] = await db.query(
            'INSERT INTO classes (class_code, class_name, teacher_id, description) VALUES (?, ?, ?, ?)',
            [classCode, className, teacherNumericId, description || '']
        );
        
        res.json({
            success: true,
            message: '班级创建成功',
            data: {
                id: result.insertId,
                classCode,
                className
            }
        });
    } catch (error) {
        console.error('创建班级错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 搜索班级
router.get('/search', async (req, res) => {
    try {
        const { classCode } = req.query;
        
        if (!classCode) {
            return res.status(400).json({ success: false, message: '缺少班级号' });
        }
        
        const [classes] = await db.query(
            `SELECT c.*, u.name as teacher_name 
             FROM classes c 
             JOIN users u ON c.teacher_id = u.id 
             WHERE c.class_code LIKE ?`,
            [`%${classCode}%`]
        );
        
        res.json({
            success: true,
            data: classes
        });
    } catch (error) {
        console.error('搜索班级错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 加入班级（学生）
router.post('/join', async (req, res) => {
    try {
        const { classId, studentId } = req.body;
        
        if (!classId || !studentId) {
            return res.status(400).json({ success: false, message: '缺少必要参数' });
        }
        
        // 检查是否已加入
        const [existing] = await db.query(
            'SELECT * FROM class_members WHERE class_id = ? AND student_id = ?',
            [classId, studentId]
        );
        
        if (existing.length > 0) {
            return res.status(400).json({ success: false, message: '已加入该班级' });
        }
        
        await db.query(
            'INSERT INTO class_members (class_id, student_id) VALUES (?, ?)',
            [classId, studentId]
        );
        
        res.json({
            success: true,
            message: '加入班级成功'
        });
    } catch (error) {
        console.error('加入班级错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 获取用户的班级列表
router.get('/my-classes/:userId', async (req, res) => {
    try {
        const { userId } = req.params;
        
        // 先获取用户信息（支持user_id字符串）
        const [users] = await db.query('SELECT id, role FROM users WHERE user_id = ?', [userId]);
        if (users.length === 0) {
            return res.status(404).json({ success: false, message: '用户不存在' });
        }
        
        const user = users[0];
        const userNumericId = user.id;
        let classes;
        
        if (user.role === 'teacher') {
            // 教师：获取自己创建的班级
            [classes] = await db.query(
                'SELECT * FROM classes WHERE teacher_id = ?',
                [userNumericId]
            );
        } else {
            // 学生：获取已加入的班级
            [classes] = await db.query(
                `SELECT c.*, u.name as teacher_name 
                 FROM classes c 
                 JOIN class_members cm ON c.id = cm.class_id 
                 JOIN users u ON c.teacher_id = u.id 
                 WHERE cm.student_id = ?`,
                [userNumericId]
            );
        }
        
        res.json({
            success: true,
            data: classes
        });
    } catch (error) {
        console.error('获取班级列表错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 获取班级成员
router.get('/:classId/members', async (req, res) => {
    try {
        const { classId } = req.params;
        
        // 获取班级老师
        const [teachers] = await db.query(
            `SELECT u.id, u.user_id, u.name, u.role 
             FROM users u 
             JOIN classes c ON u.id = c.teacher_id 
             WHERE c.id = ?`,
            [classId]
        );
        
        // 获取班级学生
        const [students] = await db.query(
            `SELECT u.id, u.user_id, u.name, u.role 
             FROM users u 
             JOIN class_members cm ON u.id = cm.student_id 
             WHERE cm.class_id = ?`,
            [classId]
        );
        
        // 合并老师和学生列表
        const members = [...teachers, ...students];
        
        res.json({
            success: true,
            data: members
        });
    } catch (error) {
        console.error('获取班级成员错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

module.exports = router;
