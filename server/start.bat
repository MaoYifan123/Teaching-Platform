@echo off
chcp 65001
echo ========================================
echo 教育平台后端服务器启动脚本
echo ========================================
echo.

cd /d %~dp0

echo [1/3] 检查Node.js环境...
where node >nul 2>nul
if %errorlevel% neq 0 (
    echo 错误：未检测到Node.js，请先安装Node.js
    pause
    exit /b 1
)
echo Node.js版本：
node --version
echo.

echo [2/3] 检查依赖...
if not exist "node_modules" (
    echo 依赖未安装，正在安装...
    call npm install
    if %errorlevel% neq 0 (
        echo 错误：依赖安装失败
        pause
        exit /b 1
    )
) else (
    echo 依赖已安装
)
echo.

echo [3/3] 启动服务器...
echo 服务器地址：http://localhost:3000
echo 按Ctrl+C停止服务器
echo.
node server.js

pause
