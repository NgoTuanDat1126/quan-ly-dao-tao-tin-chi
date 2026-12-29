package com.qlttc.quanlydaotaotinchi.util;

import com.microsoft.sqlserver.jdbc.SQLServerDataSource;
import java.sql.Connection;
import java.sql.SQLException;

public final class DBConnection {
    public static final String BENCHMARK = "QuanLyDaoTaoTinChi_Benchmark";

    private DBConnection() {}

    private static String env(String key, String fallback) {
        String value = System.getenv(key);
        return value == null ? fallback : value.trim();
    }

    public static Connection getConnection() throws SQLException {
        String server = env("QLTTC_DB_SERVER", "localhost");
        String instance = env("QLTTC_DB_INSTANCE", "SQLEXPRESS");
        String database = env("QLTTC_DB_NAME", BENCHMARK);
        String auth = env("QLTTC_DB_AUTH", "windows");
        String profile = env("QLTTC_DB_PROFILE", "strict");
        if (server.isBlank() || database.isBlank()
                || !(profile.equals("local") || profile.equals("strict"))) {
            throw new SQLException("Invalid database configuration");
        }

        SQLServerDataSource ds = new SQLServerDataSource();
        ds.setServerName(server);
        if (!instance.isEmpty()) ds.setInstanceName(instance);
        ds.setDatabaseName(database);
        ds.setLoginTimeout(10);
        ds.setSocketTimeout(30000);
        ds.setEncrypt("true");
        ds.setTrustServerCertificate(profile.equals("local")
                && server.equalsIgnoreCase("localhost")
                && instance.equalsIgnoreCase("SQLEXPRESS")
                && (auth.equals("windows") || (auth.equals("sql") && BENCHMARK.equals(database))));

        switch (auth) {
            case "windows" -> ds.setIntegratedSecurity(true);
            case "sql" -> {
                String user = env("QLTTC_DB_USER", "");
                String password = System.getenv("QLTTC_DB_PASSWORD");
                if (user.isBlank() || password == null || password.isBlank()) {
                    throw new SQLException("Missing SQL credentials");
                }
                ds.setUser(user);
                ds.setPassword(password);
            }
            default -> throw new SQLException("Invalid authentication mode");
        }
        return ds.getConnection();
    }
}


