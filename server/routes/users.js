const express = require('express');
const router = express.Router();
const db = require('../config/database');

// 获取用户信息
router.get('/:userId', async (req, res) => {
    try {
        const { userId } = req.params;
        
        const [users] = await db.query(
            'SELECT id, user_id, name, role, avatar FROM users WHERE id = ?',
            [userId]
        );
        
        if (users.length === 0) {
            return res.status(404).json({ success: false, message: '用户不存在' });
        }
        
        res.json({
            success: true,
            data: users[0]
        });
    } catch (error) {
        console.error('获取用户信息错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 搜索用户
router.get('/search/query', async (req, res) => {
    try {
        const { keyword, role } = req.query;
        
        let query = 'SELECT id, user_id, name, role FROM users WHERE 1=1';
        let params = [];
        
        if (keyword) {
            query += ' AND (user_id LIKE ? OR name LIKE ?)';
            params.push(`%${keyword}%`, `%${keyword}%`);
        }
        
        if (role) {
            query += ' AND role = ?';
            params.push(role);
        }
        
        const [users] = await db.query(query, params);
        
        res.json({
            success: true,
            data: users
        });
    } catch (error) {
        console.error('搜索用户错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

module.exports = router;
