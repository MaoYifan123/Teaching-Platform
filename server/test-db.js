const mysql = require('mysql2/promise');
require('dotenv').config();

async function testConnection() {
    try {
        // 先连接到MySQL服务器（不指定数据库）
        const connection = await mysql.createConnection({
            host: process.env.DB_HOST || 'localhost',
            user: process.env.DB_USER || 'root',
            password: process.env.DB_PASSWORD || '123456',
            port: process.env.DB_PORT || 3306
        });
        
        console.log('✓ MySQL连接成功');
        
        // 创建数据库
        await connection.query('CREATE DATABASE IF NOT EXISTS education_platform');
        console.log('✓ 数据库创建成功');
        
        await connection.query('USE education_platform');
        
        // 读取并执行SQL文件
        const fs = require('fs');
        const sql = fs.readFileSync('./database/init.sql', 'utf8');
        
        // 分割SQL语句并执行
        const statements = sql.split(';').filter(s => s.trim());
        for (const statement of statements) {
            if (statement.trim()) {
                await connection.query(statement);
            }
        }
        
        console.log('✓ 数据库初始化成功');
        
        // 测试查询
        const [users] = await connection.query('SELECT COUNT(*) as count FROM users');
        console.log(`✓ 用户表中有 ${users[0].count} 条记录`);
        
        await connection.end();
        console.log('\n数据库准备完成！');
        process.exit(0);
    } catch (error) {
        console.error('✗ 数据库错误:', error.message);
        process.exit(1);
    }
}

testConnection();
