package com.aurelia.jewellery.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Manages the JDBC HikariCP connection pool for MySQL 8.
 */
public final class DBConnection {

    private static volatile HikariDataSource dataSource;

    private DBConnection() {
    }

    private static synchronized void initDataSource() {
        if (dataSource != null && !dataSource.isClosed()) {
            return;
        }

        Properties props = new Properties();
        try (InputStream in = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                props.load(in);
            }
        } catch (IOException e) {
            throw new IllegalStateException("Failed to load db.properties", e);
        }

        String addonHost = System.getenv("MYSQL_ADDON_HOST");
        String defaultUrl = props.getProperty("db.url",
                "jdbc:mysql://localhost:3306/jewellery_shop?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC");
        String defaultUser = props.getProperty("db.username", "root");
        String defaultPass = props.getProperty("db.password", "");

        // Clever Cloud MySQL add-on variables (used when JEWELLERY_DB_* are not set)
        if (addonHost != null && !addonHost.isBlank()) {
            String port = resolve("MYSQL_ADDON_PORT", "3306");
            String db = resolve("MYSQL_ADDON_DB", "jewellery_shop");
            defaultUrl = "jdbc:mysql://" + addonHost.trim() + ":" + port + "/" + db
                    + "?useSSL=true&requireSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
                    + "&useUnicode=true&characterEncoding=UTF-8";
            defaultUser = resolve("MYSQL_ADDON_USER", defaultUser);
            defaultPass = resolve("MYSQL_ADDON_PASSWORD", defaultPass);
        }

        String url = resolve("JEWELLERY_DB_URL", defaultUrl);
        String user = resolve("JEWELLERY_DB_USER", defaultUser);
        String password = resolve("JEWELLERY_DB_PASSWORD", defaultPass);
        int maxPool = Integer.parseInt(props.getProperty("db.pool.max", "15"));
        int minIdle = Integer.parseInt(props.getProperty("db.pool.min", "3"));

        HikariConfig config = new HikariConfig();
        config.setDriverClassName("com.mysql.cj.jdbc.Driver");
        config.setJdbcUrl(url);
        config.setUsername(user);
        config.setPassword(password);
        config.setMaximumPoolSize(maxPool);
        config.setMinimumIdle(minIdle);
        config.setConnectionTimeout(10000);
        config.setIdleTimeout(300000);
        config.setMaxLifetime(1200000);
        config.addDataSourceProperty("cachePrepStmts", "true");
        config.addDataSourceProperty("prepStmtCacheSize", "250");
        config.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");

        dataSource = new HikariDataSource(config);
    }

    private static String resolve(String envKey, String fallback) {
        String envVal = System.getenv(envKey);
        return (envVal != null && !envVal.isBlank()) ? envVal.trim() : fallback;
    }

    public static Connection getConnection() throws SQLException {
        if (dataSource == null || dataSource.isClosed()) {
            try {
                initDataSource();
            } catch (RuntimeException e) {
                // HikariCP throws unchecked PoolInitializationException when the DB is unreachable.
                // Convert it so callers' SQLException handling keeps the app alive (no 404/500 crash).
                throw new SQLException("Database not reachable: " + e.getMessage(), e);
            }
        }
        return dataSource.getConnection();
    }

    public static void shutdown() {
        if (dataSource != null && !dataSource.isClosed()) {
            dataSource.close();
        }
    }
}
