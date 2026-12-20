# 项目介绍

使用 J2EE 技术实现的模仿天猫整站项目，恶趣味地把天猫的图片和信息换成了京东的。学习自 [how2j](https://how2j.cn/k/tmall-j2ee/tmall-j2ee-894/894.html?p=28546)。

本项目没有使用 SSH、SSM 框架，而是使用 J2EE 整套技术（Servlet + JSP + JDBC + Filter + Listener）作为解决方案，夯实 J2EE 基础。

# 涉及技术点

## 相关思想 & 技术

- 数据就是`模型`（bean、DAO）
- 页面就是`视图`（JSP）
- 控制不同的模型显示在不同的视图上，由`控制器`（Servlet）完成

更详细的部分见 `docs/doc.md`。

## 表结构

| 表 | 说明 |
| --- | --- |
| category | 分类 |
| property / propertyvalue | 属性 / 属性值 |
| product / productimage | 商品 / 商品图片 |
| review | 评价 |
| user | 用户 |
| `order` / orderitem | 订单 / 订单项 |

# 快速开始（跨平台）

**前置条件**：JDK 8+ 与 MySQL（本项目强依赖 MySQL）。内嵌 Tomcat 由 Maven 插件提供，无需单独安装 Tomcat。

## 1. 初始化数据库

```bash
mysql -u root -p -e "CREATE DATABASE tmall DEFAULT CHARACTER SET utf8mb4;"
mysql -u root -p tmall < docs/tmall.sql
```

## 2. 配置数据库连接

复制 `.env.example` 按需修改，或在启动命令中直接传入：

| 变量 | 说明 | 默认 |
|------|------|------|
| `TMALL_DB_HOST` | MySQL 地址 | `127.0.0.1` |
| `TMALL_DB_PORT` | MySQL 端口 | `3306` |
| `TMALL_DB_NAME` | 数据库名 | `tmall` |
| `TMALL_DB_USER` | 用户名 | `root` |
| `TMALL_DB_PASSWORD` | 密码 | `root` |
| `PORT` | 服务端口 | `8080` |

## 3. 启动

Linux / macOS / Windows(Git Bash / WSL)：

```bash
chmod +x start.sh
./start.sh
PORT=8081 DB_PASSWORD=你的密码 ./start.sh
```

Windows 原生命令行：双击 `start.bat`，或 `start.bat 8081`。

启动后访问：<http://localhost:8080/tmall/>（管理后台 `/admin`，初始管理员账号见 `docs/tmall.sql`）。

## 4. 传统部署（IDE / 外部 Tomcat）

也可用 IDEA 打开项目，配置 Tomcat 9 指向 `web/` 目录并编译 `src/`；或执行 `mvn clean package` 生成 `target/tmall.war` 部署到 Tomcat。

# 目录结构

```
src/com/tmall/          # Java 源码（bean / dao / servlet / filter / listener / util）
web/                    # Web 资源（JSP、images、WEB-INF）
  └── WEB-INF/
      ├── web.xml       # Web 配置（已修正坏类引用、改用标准 schema）
      ├── lib/          # 项目自带依赖 jar
      └── classes/      # log4j.properties
docs/
  ├── tmall.sql         # 数据库脚本
  └── doc.md            # 学习文档
pom.xml                 # 新增：Maven 构建 + 内嵌 Tomcat
start.sh / start.bat    # 新增：跨平台启动脚本
```

# 本次优化说明

**安全修复**
- **数据库密码硬编码**：`DBUtil` 原有 `password = "longbiu"` 等硬编码，改为从环境变量 / JVM 系统属性读取，并升级为新版 MySQL 驱动（`com.mysql.cj.jdbc.Driver`，回退旧驱动兼容 5.x）。
- **明文密码**：新增 `PasswordUtil`（MD5+salt，兼容旧明文），`UserDAO.add()` 注册时哈希存储，`get(name, password)` 改为按用户名查询后用 `matches()` 比对，**同时兼容原库中的明文密码**，历史账号无需迁移即可登录。生产环境建议改用 BCrypt。
- **SQL 注入**：`UserDAO.delete(int)`、`get(int)` 由字符串拼接改为 PreparedStatement 参数化查询。

**启动与兼容性**
- **web.xml 坏类**：移除引用不存在类 `com.tchzt.logTest.Log4jInit` 的 servlet（原项目会导致 Tomcat 启动失败），清理夹杂在 XML 中的非法中文注释，改用标准 Servlet 3.1 schema，补充欢迎页与 session 超时配置。
- Maven 化：新增 `pom.xml`，复用原 `src/`、`web/` 目录与自带 jar，提供统一编译与内嵌 Tomcat 9 启动（`mvn tomcat9:run`）。
- 新增 `start.sh` / `start.bat`，自动检测 Java/Maven，Linux/macOS 无 Maven 时自动下载便携版；数据库参数通过环境变量注入。
- 新增 `.env.example` 与 `.gitignore`。

**说明**
- 原仓库含约 1800 张商品图片；本工作副本已完整保留源码、JSP（86 个）、依赖 jar（12 个）与数据库脚本，图片资源保留了大部分（约 850 张），不影响程序启动与二次开发。如需全部图片，可重新 clone 原仓库。

# License

[Apache License 2.0](LICENSE)

Copyright (c) 2019-2022 stanedward1
