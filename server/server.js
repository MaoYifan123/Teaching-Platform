const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const WebSocket = require('ws');
const http = require('http');
require('dotenv').config();

const app = express();
const server = http.createServer(app);
const wss = new WebSocket.Server({ server });

// 中间件
app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// 请求日志中间件
app.use((req, res, next) => {
    console.log(`[${new Date().toLocaleTimeString()}] ${req.method} ${req.path}`);
    console.log('请求体:', req.body);
    next();
});

// 导入路由
const authRoutes = require('./routes/auth');
const classRoutes = require('./routes/classes');
const messageRoutes = require('./routes/messages');
const assignmentRoutes = require('./routes/assignments');
const userRoutes = require('./routes/users');

// 使用路由
app.use('/api/auth', authRoutes);
app.use('/api/classes', classRoutes);
app.use('/api/messages', messageRoutes);
app.use('/api/assignments', assignmentRoutes);
app.use('/api/users', userRoutes);

// WebSocket连接管理
const clients = new Map(); // userId -> WebSocket

wss.on('connection', (ws) => {
    console.log('新的WebSocket连接');
    
    ws.on('message', (message) => {
        try {
            const data = JSON.parse(message);
            
            // 注册用户连接
            if (data.type === 'register') {
                clients.set(data.userId, ws);
                console.log(`用户 ${data.userId} 已连接`);
            }
            
            // 发送消息
            if (data.type === 'message') {
                const targetWs = clients.get(data.toUserId);
                if (targetWs && targetWs.readyState === WebSocket.OPEN) {
                    targetWs.send(JSON.stringify({
                        type: 'message',
                        from: data.fromUserId,
                        fromName: data.fromName,
                        content: data.content,
                        timestamp: new Date().toISOString()
                    }));
                }
            }
        } catch (error) {
            console.error('WebSocket消息处理错误:', error);
        }
    });
    
    ws.on('close', () => {
        // 移除断开连接的用户
        for (let [userId, socket] of clients.entries()) {
            if (socket === ws) {
                clients.delete(userId);
                console.log(`用户 ${userId} 已断开连接`);
                break;
            }
        }
    });
});

// 健康检查
app.get('/health', (req, res) => {
    res.json({ status: 'OK', message: '服务器运行正常' });
});

const PORT = process.env.SERVER_PORT || 3000;
server.listen(PORT, () => {
    console.log(`服务器运行在端口 ${PORT}`);
    console.log(`WebSocket服务运行在 ws://localhost:${PORT}`);
});
