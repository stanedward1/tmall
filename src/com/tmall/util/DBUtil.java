package com.tmall.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * 数据库连接工具（优化版）
 * 优化点：
 * 1. 数据库地址/账号/密码改由环境变量或 JVM 系统属性提供，不再硬编码；
 * 2. 使用新版 MySQL 驱动 com.mysql.cj.jdbc.Driver，兼容 MySQL 8；
 * 3. 保留旧驱动回退，兼容自带的 mysql-connector 5.x。
 *
 * 环境变量：TMALL_DB_HOST / TMALL_DB_PORT / TMALL_DB_NAME / TMALL_DB_USER / TMALL_DB_PASSWORD
 */
public class DBUtil {
    static String ip = env("TMALL_DB_HOST", "127.0.0.1");
    static int port = intEnv("TMALL_DB_PORT", 3306);
    static String database = env("TMALL_DB_NAME", "tmall");
    static String encoding = "UTF-8";
    static String loginName = env("TMALL_DB_USER", "root");
    static String password = env("TMALL_DB_PASSWORD", "root");

    private static String env(String key, String def) {
        String v = System.getProperty(key, System.getenv(key));
        return (v == null || v.trim().isEmpty()) ? def : v.trim();
    }

    private static int intEnv(String key, int def) {
        try {
            return Integer.parseInt(env(key, String.valueOf(def)));
        } catch (NumberFormatException e) {
            return def;
        }
    }

    static {
        // 新版驱动优先，回退旧驱动，兼容不同 MySQL Connector 版本
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            try {
                Class.forName("com.mysql.jdbc.Driver");
            } catch (ClassNotFoundException e2) {
                System.err.println("[WARN] 未找到 MySQL JDBC 驱动，请检查 WEB-INF/lib 或 Maven 依赖");
            }
        }
    }

    public static Connection getConnection() throws SQLException {
        String url = String.format(
            "jdbc:mysql://%s:%d/%s?characterEncoding=%s&useUnicode=true&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true&useSSL=false",
            ip, port, database, encoding);
        return DriverManager.getConnection(url, loginName, password);
    }

    public static void main(String[] args) throws SQLException {
        System.out.println(getConnection());
    }
}
