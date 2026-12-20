package com.tmall.util;

import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;

/**
 * 密码哈希工具（优化版）
 * 新密码以 MD5(密码 + 盐) 存储，格式 {MD5+SALT}十六进制串；
 * matches() 同时兼容原项目遗留的明文密码，历史账号无需迁移即可登录。
 * 说明：MD5+salt 仅用于教学项目向后兼容，生产环境应改用 BCrypt。
 */
public final class PasswordUtil {
    private static final String PREFIX = "{MD5+SALT}";
    private static final String SALT = "tmall-longbiu-salt";

    private PasswordUtil() {}

    public static String encode(String raw) {
        return PREFIX + md5Hex(raw + SALT);
    }

    public static boolean matches(String raw, String stored) {
        if (raw == null || stored == null) return false;
        if (stored.startsWith(PREFIX)) {
            return constantTimeEquals(stored.substring(PREFIX.length()), md5Hex(raw + SALT));
        }
        return constantTimeEquals(stored, raw); // 兼容旧明文
    }

    private static String md5Hex(String input) {
        try {
            byte[] digest = MessageDigest.getInstance("MD5").digest(input.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(digest.length * 2);
            for (byte b : digest) sb.append(String.format("%02x", b & 0xff));
            return sb.toString();
        } catch (Exception e) {
            throw new IllegalStateException("MD5 不可用", e);
        }
    }

    private static boolean constantTimeEquals(String a, String b) {
        if (a == null || b == null) return false;
        byte[] ba = a.getBytes(StandardCharsets.UTF_8), bb = b.getBytes(StandardCharsets.UTF_8);
        if (ba.length != bb.length) return false;
        int diff = 0;
        for (int i = 0; i < ba.length; i++) diff |= ba[i] ^ bb[i];
        return diff == 0;
    }
}
