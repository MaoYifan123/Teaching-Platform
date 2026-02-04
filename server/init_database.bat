@echo off
chcp 65001
echo ========================================
echo 教育平台数据库初始化脚本
echo ========================================
echo.

set MYSQL_USER=root
set MYSQL_PASSWORD=123456
set SQL_FILE=%~dp0database\init.sql

echo MySQL用户名：%MYSQL_USER%
echo MySQL密码：%MYSQL_PASSWORD%
echo SQL文件路径：%SQL_FILE%
echo.

echo 正在连接MySQL并执行初始化脚本...
echo.

mysql -u %MYSQL_USER% -p%MYSQL_PASSWORD% < "%SQL_FILE%"

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo 数据库初始化成功！
    echo ========================================
    echo.
    echo 测试账号已创建：
    echo.
    echo 教师账号：
    echo   - 账号：T001，密码：123456 （张老师）
    echo   - 账号：T002，密码：123456 （李老师）
    echo.
    echo 学生账号：
    echo   - 账号：2021001，密码：123456 （王小明）
    echo   - 账号：2021002，密码：123456 （李小红）
    echo   - 账号：2021003，密码：123456 （刘小强）
    echo.
    echo 测试班级已创建：
    echo   - CS2021A（计算机科学2021A班）
    echo   - CS2021B（计算机科学2021B班）
    echo.
) else (
    echo.
    echo ========================================
    echo 错误：数据库初始化失败！
    echo ========================================
    echo.
    echo 请检查：
    echo 1. MySQL服务是否运行
    echo 2. 用户名和密码是否正确（默认：root/123456）
    echo 3. MySQL命令是否在PATH环境变量中
    echo.
)

pause
