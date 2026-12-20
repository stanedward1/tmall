@echo off
chcp 65001 >nul
REM =============================================================================
REM tmall Windows 启动脚本
REM 前置：JDK 8+、Maven、MySQL（先建库并导入 docs/tmall.sql）
REM 用法：双击运行；start.bat 8081 指定端口
REM =============================================================================
setlocal

cd /d "%~dp0"
set "PORT=%~1"
if "%PORT%"=="" set "PORT=8080"

where mvn >nul 2>&1
if errorlevel 1 (
  echo [ERR ] 未找到 Maven，请先安装 Maven 并加入 PATH。
  exit /b 1
)
where java >nul 2>&1
if errorlevel 1 (
  echo [ERR ] 未找到 Java，请先安装 JDK 8+ 并加入 PATH。
  exit /b 1
)
java -version 2>&1

if "%DB_HOST%"=="" set "DB_HOST=127.0.0.1"
if "%DB_PORT%"=="" set "DB_PORT=3306"
if "%DB_NAME%"=="" set "DB_NAME=tmall"
if "%DB_USER%"=="" set "DB_USER=root"
if "%DB_PASSWORD%"=="" set "DB_PASSWORD=root"

set "MAVEN_OPTS=%MAVEN_OPTS% -DTMALL_DB_HOST=%DB_HOST% -DTMALL_DB_PORT=%DB_PORT% -DTMALL_DB_NAME=%DB_NAME% -DTMALL_DB_USER=%DB_USER% -DTMALL_DB_PASSWORD=%DB_PASSWORD%"

echo [INFO] 数据库: MySQL %DB_HOST%:%DB_PORT%/%DB_NAME%
echo [WARN] 首次运行请确保已建库并导入 docs/tmall.sql
echo [INFO] 端口: %PORT%，上下文: /tmall
call mvn -Dserver.port=%PORT% tomcat9:run
endlocal
