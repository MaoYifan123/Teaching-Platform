const express = require('express');
const router = express.Router();
const db = require('../config/database');

// 发布作业（教师）
router.post('/create', async (req, res) => {
    try {
        const { classId, title, description, deadline, createdBy } = req.body;
        
        if (!classId || !title || !createdBy) {
            return res.status(400).json({ success: false, message: '缺少必要参数' });
        }
        
        const [result] = await db.query(
            'INSERT INTO assignments (class_id, title, description, deadline, created_by) VALUES (?, ?, ?, ?, ?)',
            [classId, title, description || '', deadline || null, createdBy]
        );
        
        res.json({
            success: true,
            message: '作业发布成功',
            data: {
                id: result.insertId
            }
        });
    } catch (error) {
        console.error('发布作业错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 获取班级作业列表
router.get('/class/:classId', async (req, res) => {
    try {
        const { classId } = req.params;
        
        const [assignments] = await db.query(
            `SELECT a.id, a.id as assignment_id, a.class_id, a.title, a.description, 
                    a.deadline, a.created_at, a.created_by, u.name as teacher_name 
             FROM assignments a 
             JOIN users u ON a.created_by = u.id 
             WHERE a.class_id = ? 
             ORDER BY a.created_at DESC`,
            [classId]
        );
        
        res.json({
            success: true,
            data: assignments
        });
    } catch (error) {
        console.error('获取作业列表错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 提交作业（学生）
router.post('/submit', async (req, res) => {
    try {
        const { assignmentId, studentId, content, fileUrl } = req.body;
        
        if (!assignmentId || !studentId || !content) {
            return res.status(400).json({ success: false, message: '缺少必要参数' });
        }
        
        // 查询学生的数字ID
        const [students] = await db.query('SELECT id FROM users WHERE user_id = ?', [studentId]);
        if (students.length === 0) {
            return res.status(400).json({ success: false, message: '学生不存在' });
        }
        const studentNumericId = students[0].id;
        
        // 检查是否已提交
        const [existing] = await db.query(
            'SELECT * FROM submissions WHERE assignment_id = ? AND student_id = ?',
            [assignmentId, studentNumericId]
        );
        
        if (existing.length > 0) {
            // 更新提交
            await db.query(
                'UPDATE submissions SET content = ?, file_url = ?, submitted_at = NOW() WHERE assignment_id = ? AND student_id = ?',
                [content, fileUrl || null, assignmentId, studentNumericId]
            );
        } else {
            // 新提交
            await db.query(
                'INSERT INTO submissions (assignment_id, student_id, content, file_url) VALUES (?, ?, ?, ?)',
                [assignmentId, studentNumericId, content, fileUrl || null]
            );
        }
        
        res.json({
            success: true,
            message: '作业提交成功'
        });
    } catch (error) {
        console.error('提交作业错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 获取作业提交列表（教师查看）
router.get('/:assignmentId/submissions', async (req, res) => {
    try {
        const { assignmentId } = req.params;
        
        const [submissions] = await db.query(
            `SELECT s.*, u.user_id, u.name as student_name 
             FROM submissions s 
             JOIN users u ON s.student_id = u.id 
             WHERE s.assignment_id = ? 
             ORDER BY s.submitted_at DESC`,
            [assignmentId]
        );
        
        res.json({
            success: true,
            data: submissions
        });
    } catch (error) {
        console.error('获取提交列表错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 批改作业（教师）
router.put('/grade', async (req, res) => {
    try {
        const { submissionId, score, comment } = req.body;
        
        if (!submissionId) {
            return res.status(400).json({ success: false, message: '缺少提交ID' });
        }
        
        await db.query(
            'UPDATE submissions SET score = ?, comment = ?, graded_at = NOW() WHERE id = ?',
            [score || null, comment || '', submissionId]
        );
        
        res.json({
            success: true,
            message: '作业批改成功'
        });
    } catch (error) {
        console.error('批改作业错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 设置优秀作业
router.put('/excellent', async (req, res) => {
    try {
        const { submissionId, isExcellent } = req.body;
        
        if (!submissionId) {
            return res.status(400).json({ success: false, message: '缺少提交ID' });
        }
        
        await db.query(
            'UPDATE submissions SET is_excellent = ? WHERE id = ?',
            [isExcellent ? 1 : 0, submissionId]
        );
        
        res.json({
            success: true,
            message: isExcellent ? '已设为优秀作业' : '已取消优秀作业'
        });
    } catch (error) {
        console.error('设置优秀作业错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 获取优秀作业列表
router.get('/class/:classId/excellent', async (req, res) => {
    try {
        const { classId } = req.params;
        
        const [submissions] = await db.query(
            `SELECT s.*, a.title as assignment_title, u.name as student_name, u.user_id as student_user_id
             FROM submissions s 
             JOIN assignments a ON s.assignment_id = a.id 
             JOIN users u ON s.student_id = u.id 
             WHERE a.class_id = ? AND s.is_excellent = 1 
             ORDER BY s.graded_at DESC`,
            [classId]
        );
        
        res.json({
            success: true,
            data: submissions
        });
    } catch (error) {
        console.error('获取优秀作业错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 获取学生的作业提交状态
router.get('/student/:studentId/status', async (req, res) => {
    try {
        const { studentId } = req.params;
        const { classId } = req.query;
        
        // 转换user_id到数字ID
        const [students] = await db.query('SELECT id FROM users WHERE user_id = ?', [studentId]);
        if (students.length === 0) {
            return res.status(404).json({ success: false, message: '学生不存在' });
        }
        const studentNumericId = students[0].id;
        
        const [submissions] = await db.query(
            `SELECT a.id, a.id as assignment_id, a.title, a.description, a.deadline, a.created_at,
                    s.id as submission_id, s.content, s.score, s.comment, s.is_excellent, s.submitted_at
             FROM assignments a 
             LEFT JOIN submissions s ON a.id = s.assignment_id AND s.student_id = ?
             WHERE a.class_id = ?
             ORDER BY a.created_at DESC`,
            [studentNumericId, classId]
        );
        
        res.json({
            success: true,
            data: submissions
        });
    } catch (error) {
        console.error('获取学生作业状态错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

module.exports = router;
