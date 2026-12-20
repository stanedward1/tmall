#!/usr/bin/env bash
# =============================================================================
# tmall（J2EE 天猫整站）跨平台启动脚本
# 支持 Linux / macOS / Windows-Git-Bash / WSL
#
# 前置条件：JDK 8+ 与 MySQL（本项目强依赖 MySQL，需先建库并导入 docs/tmall.sql）
#
# 用法：
#   ./start.sh                       # 默认端口 8080，上下文 /tmall
#   PORT=8081 ./start.sh             # 自定义端口
#   DB_HOST=... DB_USER=... DB_PASSWORD=... ./start.sh   # 数据库参数（见 .env.example）
#
# 说明：首次运行若无 Maven，脚本会自动下载便携版 Maven 到 .tools/ 目录（Linux/macOS）。
# =============================================================================
set -euo pipefail

cd "$(dirname "$0")"
ROOT="$(pwd)"

if [[ -t 1 ]]; then
  C_RED=$'\033[31m'; C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'; C_BLUE=$'\033[36m'; C_OFF=$'\033[0m'
else
  C_RED=""; C_GREEN=""; C_YELLOW=""; C_BLUE=""; C_OFF=""
fi
info() { echo "${C_BLUE}[INFO]${C_OFF} $*"; }
ok()   { echo "${C_GREEN}[ OK ]${C_OFF} $*"; }
warn() { echo "${C_YELLOW}[WARN]${C_OFF} $*"; }
die()  { echo "${C_RED}[ERR ]${C_OFF} $*" >&2; exit 1; }

# ---- 1. 检测 Java ----
command -v java >/dev/null 2>&1 || die "未找到 java，请先安装 JDK 8 或更高版本。"
JAVA_VER="$(java -version 2>&1 | head -n1)"
info "检测到 Java: $JAVA_VER"
java -version 2>&1 | grep -Eq 'version "?(1\.[89]|9|1[0-9]|2[0-9])' || die "需要 JDK 8 或更高版本。"

# ---- 2. 定位 Maven ----
MAVEN_BIN=""
if command -v mvn >/dev/null 2>&1; then
  MAVEN_BIN="$(command -v mvn)"
  info "使用系统 Maven: $MAVEN_BIN"
else
  MVN_VERSION="3.9.9"
  TOOLS_DIR="$ROOT/.tools"
  MAVEN_DIR="$TOOLS_DIR/apache-maven-$MVN_VERSION"
  if [[ -x "$MAVEN_DIR/bin/mvn" ]]; then
    MAVEN_BIN="$MAVEN_DIR/bin/mvn"
  else
    case "$(uname -s)" in
      MINGW*|MSYS*|CYGWIN*) die "Windows 环境请安装 Maven 并加入 PATH，或使用 Git Bash 手动放置 Maven 到 .tools/。" ;;
    esac
    info "未检测到 Maven，正在下载便携版 Maven $MVN_VERSION ..."
    mkdir -p "$TOOLS_DIR"
    ARCHIVE="apache-maven-$MVN_VERSION-bin.tar.gz"
    URL="https://archive.apache.org/dist/maven/maven-3/$MVN_VERSION/binaries/$ARCHIVE"
    curl -fsSL --retry 3 -o "$TOOLS_DIR/$ARCHIVE" "$URL" \
      || wget -q --tries=3 -O "$TOOLS_DIR/$ARCHIVE" "$URL" \
      || die "Maven 下载失败，请手动下载到 $TOOLS_DIR/"
    tar -xzf "$TOOLS_DIR/$ARCHIVE" -C "$TOOLS_DIR"
    MAVEN_BIN="$MAVEN_DIR/bin/mvn"
    ok "Maven 已就绪"
  fi
fi

# ---- 3. 数据库参数（写入 JVM 系统属性，DBUtil 会读取）----
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-tmall}"
DB_USER="${DB_USER:-root}"
DB_PASSWORD="${DB_PASSWORD:-root}"
MAVEN_OPTS="${MAVEN_OPTS:-} -DTMALL_DB_HOST=$DB_HOST -DTMALL_DB_PORT=$DB_PORT -DTMALL_DB_NAME=$DB_NAME -DTMALL_DB_USER=$DB_USER -DTMALL_DB_PASSWORD=$DB_PASSWORD"
export MAVEN_OPTS

PORT="${PORT:-8080}"
info "数据库: MySQL $DB_HOST:$DB_PORT/$DB_NAME （用户 $DB_USER）"
warn "首次运行请确保已建库并导入 docs/tmall.sql（见 README）"
info "端口: $PORT，上下文: /tmall"

# ---- 4. 启动 ----
ok "启动命令: mvn -Dserver.port=$PORT tomcat9:run"
exec "$MAVEN_BIN" -Dserver.port="$PORT" tomcat9:run
