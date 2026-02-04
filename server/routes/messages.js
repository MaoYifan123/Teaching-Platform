const express = require('express');
const router = express.Router();
const db = require('../config/database');

// 发送消息
router.post('/send', async (req, res) => {
    try {
        const { fromUserId, toUserId, content } = req.body;
        
        if (!fromUserId || !toUserId || !content) {
            return res.status(400).json({ success: false, message: '缺少必要参数' });
        }
        
        // 查询发送者和接收者的数字ID
        const [fromUsers] = await db.query('SELECT id FROM users WHERE user_id = ?', [fromUserId]);
        const [toUsers] = await db.query('SELECT id FROM users WHERE user_id = ?', [toUserId]);
        
        if (fromUsers.length === 0 || toUsers.length === 0) {
            return res.status(400).json({ success: false, message: '用户不存在' });
        }
        
        const [result] = await db.query(
            'INSERT INTO messages (from_user_id, to_user_id, content) VALUES (?, ?, ?)',
            [fromUsers[0].id, toUsers[0].id, content]
        );
        
        res.json({
            success: true,
            message: '消息发送成功',
            data: {
                id: result.insertId
            }
        });
    } catch (error) {
        console.error('发送消息错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 获取聊天记录
router.get('/history', async (req, res) => {
    try {
        const { user1, user2 } = req.query;
        
        if (!user1 || !user2) {
            return res.status(400).json({ success: false, message: '缺少用户ID' });
        }
        
        const [messages] = await db.query(
            `SELECT m.*, 
                    u1.name as from_name, 
                    u2.name as to_name 
             FROM messages m 
             JOIN users u1 ON m.from_user_id = u1.id 
             JOIN users u2 ON m.to_user_id = u2.id 
             WHERE (m.from_user_id = ? AND m.to_user_id = ?) 
                OR (m.from_user_id = ? AND m.to_user_id = ?) 
             ORDER BY m.created_at ASC`,
            [user1, user2, user2, user1]
        );
        
        res.json({
            success: true,
            data: messages
        });
    } catch (error) {
        console.error('获取聊天记录错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 获取联系人列表（最近聊天的人）
router.get('/contacts/:userId', async (req, res) => {
    try {
        const { userId } = req.params;
        
        const [contacts] = await db.query(
            `SELECT DISTINCT 
                CASE 
                    WHEN m.from_user_id = ? THEN m.to_user_id 
                    ELSE m.from_user_id 
                END as contact_id,
                u.user_id,
                u.name,
                u.role,
                MAX(m.created_at) as last_message_time
             FROM messages m 
             JOIN users u ON (
                CASE 
                    WHEN m.from_user_id = ? THEN m.to_user_id 
                    ELSE m.from_user_id 
                END = u.id
             )
             WHERE m.from_user_id = ? OR m.to_user_id = ?
             GROUP BY contact_id, u.user_id, u.name, u.role
             ORDER BY last_message_time DESC`,
            [userId, userId, userId, userId]
        );
        
        res.json({
            success: true,
            data: contacts
        });
    } catch (error) {
        console.error('获取联系人列表错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

// 标记消息为已读
router.put('/read', async (req, res) => {
    try {
        const { fromUserId, toUserId } = req.body;
        
        await db.query(
            'UPDATE messages SET is_read = TRUE WHERE from_user_id = ? AND to_user_id = ?',
            [fromUserId, toUserId]
        );
        
        res.json({
            success: true,
            message: '消息已标记为已读'
        });
    } catch (error) {
        console.error('标记已读错误:', error);
        res.status(500).json({ success: false, message: '服务器错误' });
    }
});

module.exports = router;
