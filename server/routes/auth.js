const express = require('express');
const router = express.Router();
const db = require('../config/database');

// 用户注册
router.post('/register', async (req, res) => {
    try {
        const { userId, name, password, role } = req.body;
        
        if (!userId || !name || !password || !role) {
            return res.status(400).json({ success: false, message: '缺少必要参数' });
        }
        
        // 检查用户是否已存在
        const [existing] = await db.query('SELECT * FROM users WHERE user_id = ?', [userId]);
        if (existing.length > 0) {
            return res.status(400).json({ success: false, message: '用户ID已存在' });
        }
        
        // 插入新用户
        const [result] = await db.query(
            'INSERT INTO users (user_id, name, password, role) VALUES (?, ?, ?, ?)',
            [userId, name, password, role]
        );
        
        res.json({
            success: true,
            message: '注册成功',
            data: {
                id: result.insertId,
                userId,
                name,
                role
            }
        });
    } catch (error) {
        console.error('注册错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 用户登录
router.post('/login', async (req, res) => {
    try {
        const { userId, password } = req.body;
        
        if (!userId || !password) {
            return res.status(400).json({ success: false, message: '缺少用户ID或密码' });
        }
        
        const [users] = await db.query(
            'SELECT id, user_id, name, role FROM users WHERE user_id = ? AND password = ?',
            [userId, password]
        );
        
        if (users.length === 0) {
            return res.status(401).json({ success: false, message: '用户ID或密码错误' });
        }
        
        res.json({
            success: true,
            message: '登录成功',
            data: users[0]
        });
    } catch (error) {
        console.error('登录错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

module.exports = router;
