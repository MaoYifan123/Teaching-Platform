# 教育平台 - Education Platform

师生交互平台，支持注册登录、班级管理、师生聊天、作业管理等功能。

## 功能特性

### 学生功能
- ✅ 用户注册（输入学号、姓名）
- ✅ 搜索班级号加入老师的班级
- ✅ 与老师/同学聊天
- ✅ 查看和提交作业
- ✅ 查看优秀作业

### 教师功能
- ✅ 用户注册
- ✅ 创建班级
- ✅ 与学生聊天
- ✅ 发布作业
- ✅ 查看学生提交
- ✅ 批改作业并打分、写评语
- ✅ 选出优秀作业
- ✅ 优秀作业全班可见

## 技术栈

- **前端**: HarmonyOS (ArkTS)
- **后端**: Node.js + Express
- **数据库**: MySQL 8.0
- **通信**: HTTP + WebSocket

## 项目结构

```
EducationPlatform/
├── entry/                    # HarmonyOS前端应用
│   └── src/
│       └── main/
│           ├── ets/
│           │   ├── entryability/
│           │   ├── pages/       # 页面文件
│           │   │   ├── Index.ets           # 启动页
│           │   │   ├── Login.ets           # 登录页
│           │   │   ├── Register.ets        # 注册页
│           │   │   ├── Home.ets            # 主页
│           │   │   ├── ChatList.ets        # 聊天列表
│           │   │   ├── Chat.ets            # 聊天页面
│           │   │   ├── ClassList.ets       # 班级列表
│           │   │   ├── ClassDetail.ets     # 班级详情
│           │   │   ├── AssignmentList.ets  # 作业列表
│           │   │   ├── AssignmentDetail.ets # 作业详情
│           │   │   ├── SubmitAssignment.ets # 提交作业
│           │   │   └── ExcellentWorks.ets  # 优秀作业
│           │   └── utils/       # 工具类
│           │       ├── HttpUtil.ets        # HTTP请求工具
│           │       └── UserManager.ets     # 用户状态管理
│           └── resources/
└── server/                   # Node.js后端服务
    ├── config/
    │   └── database.js      # 数据库配置
    ├── routes/              # API路由
    │   ├── auth.js          # 认证相关
    │   ├── classes.js       # 班级管理
    │   ├── messages.js      # 消息聊天
    │   ├── assignments.js   # 作业管理
    │   └── users.js         # 用户管理
    ├── database/
    │   └── init.sql         # 数据库初始化脚本
    ├── package.json
    ├── .env                 # 环境配置
    └── server.js            # 服务器入口
```

## 安装和运行

### 1. 数据库设置

#### 1.1 安装MySQL
确保已安装MySQL 8.0或更高版本。

#### 1.2 创建数据库并导入数据
```bash
# 登录MySQL
mysql -u root -p

# 执行初始化脚本
source D:/35026/DevEcoStudioProjects/EducationPlatform/server/database/init.sql

# 或者在MySQL命令行中：
# USE education_platform;
# 然后复制粘贴init.sql的内容执行
```

**测试账号（已在init.sql中创建）：**

教师账号：
- 账号：T001，密码：123456（张老师）
- 账号：T002，密码：123456（李老师）

学生账号：
- 账号：2021001，密码：123456（王小明）
- 账号：2021002，密码：123456（李小红）
- 账号：2021003，密码：123456（刘小强）

### 2. 后端服务器设置

```bash
# 进入server目录
cd server

# 安装依赖
npm install

# 启动服务器
npm start

# 或使用nodemon自动重启（开发模式）
npm run dev
```

服务器将运行在 http://localhost:3000

确认服务器启动成功的标志：
```
服务器运行在端口 3000
WebSocket服务运行在 ws://localhost:3000
```

### 3. HarmonyOS前端应用

#### 3.1 环境要求
- DevEco Studio 5.0或更高版本
- HarmonyOS SDK API 12或更高版本

#### 3.2 运行步骤
1. 使用DevEco Studio打开项目根目录
2. 等待项目构建和依赖下载完成
3. 连接HarmonyOS模拟器或真机
4. 点击运行按钮

**重要提示：**
- 确保模拟器或真机能访问localhost:3000
- 如果使用真机测试，需要修改`entry/src/main/ets/utils/HttpUtil.ets`中的`BASE_URL`为电脑的局域网IP地址
- 示例：`const BASE_URL = 'http://192.168.1.100:3000/api';`

### 4. 网络配置说明

#### 模拟器测试
模拟器可以直接访问localhost，无需额外配置。

#### 真机测试
1. 确保手机和电脑在同一局域网
2. 查看电脑的IP地址（Windows: ipconfig, Mac/Linux: ifconfig）
3. 修改HttpUtil.ets中的BASE_URL为电脑IP
4. 重新编译运行应用

## 数据库表结构

### users - 用户表
- id: 用户ID（主键）
- user_id: 登录ID（学号/工号）
- name: 姓名
- password: 密码
- role: 角色（teacher/student）
- avatar: 头像URL

### classes - 班级表
- id: 班级ID（主键）
- class_code: 班级号（唯一）
- class_name: 班级名称
- teacher_id: 教师ID
- description: 班级描述

### class_members - 班级成员表
- id: 记录ID
- class_id: 班级ID
- student_id: 学生ID

### messages - 消息表
- id: 消息ID
- from_user_id: 发送者ID
- to_user_id: 接收者ID
- content: 消息内容
- is_read: 是否已读

### assignments - 作业表
- id: 作业ID
- class_id: 班级ID
- title: 作业标题
- description: 作业描述
- deadline: 截止时间
- created_by: 创建者ID

### submissions - 作业提交表
- id: 提交ID
- assignment_id: 作业ID
- student_id: 学生ID
- content: 提交内容
- file_url: 附件URL
- score: 分数
- comment: 教师评语
- is_excellent: 是否优秀作业

## API接口文档

### 认证接口
- POST /api/auth/register - 用户注册
- POST /api/auth/login - 用户登录

### 班级接口
- POST /api/classes/create - 创建班级（教师）
- GET /api/classes/search - 搜索班级
- POST /api/classes/join - 加入班级（学生）
- GET /api/classes/my-classes/:userId - 获取用户的班级列表
- GET /api/classes/:classId/members - 获取班级成员

### 消息接口
- POST /api/messages/send - 发送消息
- GET /api/messages/history - 获取聊天记录
- GET /api/messages/contacts/:userId - 获取联系人列表

### 作业接口
- POST /api/assignments/create - 发布作业（教师）
- GET /api/assignments/class/:classId - 获取班级作业列表
- POST /api/assignments/submit - 提交作业（学生）
- GET /api/assignments/:assignmentId/submissions - 获取作业提交列表
- PUT /api/assignments/grade - 批改作业（教师）
- PUT /api/assignments/excellent - 设置优秀作业
- GET /api/assignments/class/:classId/excellent - 获取优秀作业列表
- GET /api/assignments/student/:studentId/status - 获取学生作业状态

## 使用流程

### 学生使用流程
1. 注册账号（输入学号、姓名、密码，选择"学生"角色）
2. 登录系统
3. 点击"班级"，搜索班级号加入班级
4. 在班级详情中查看作业和成员
5. 点击"我的作业"查看和提交作业
6. 点击"聊天"与老师或同学交流
7. 点击"优秀作业"查看班级优秀作业

### 教师使用流程
1. 注册账号（输入工号、姓名、密码，选择"教师"角色）
2. 登录系统
3. 点击"班级"，创建新班级（输入班级号、班级名称）
4. 点击"作业管理"，发布作业
5. 查看学生提交，进行批改和打分
6. 选择优秀作业，全班可见
7. 点击"聊天"与学生交流

## 故障排查

### 前端无法连接后端
1. 检查后端服务是否启动（访问 http://localhost:3000/health）
2. 检查防火墙设置
3. 确认BASE_URL配置正确

### 数据库连接失败
1. 确认MySQL服务运行
2. 检查数据库账号密码（root/123456）
3. 确认数据库education_platform已创建

### 登录失败
1. 确认用户已注册
2. 检查用户ID和密码是否正确
3. 查看后端日志

## 开发者信息

项目版本：1.0.0
开发日期：2025-12-19

## 许可证

ISC
