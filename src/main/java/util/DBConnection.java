package util;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Single source of truth for the JDBC connection.
 *
 * Values are resolved in this order (first non-blank wins):
 *   1. JVM system properties  (-Dcinema.db.url=...)
 *   2. Environment variables  (CINEMA_DB_URL, CINEMA_DB_USER, CINEMA_DB_PASSWORD)
 *   3. WEB-INF/classes/db.properties
 *   4. Built-in defaults (local MySQL on 3306)
 *
 * Never hard-code credentials in DAO classes again.
 */
public final class DBConnection {

    private static final Properties CONFIG = new Properties();

    private static final String URL;
    private static final String USER;
    private static final String PASSWORD;
    private static final String DRIVER;

    static {
        try (InputStream in = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                CONFIG.load(in);
            }
        } catch (Exception e) {
            // A missing config file is fine - defaults are used below.
            System.err.println("[DBConnection] Could not read db.properties: " + e.getMessage());
        }

        URL = firstNonBlank(
                System.getProperty("cinema.db.url"),
                System.getenv("CINEMA_DB_URL"),
                CONFIG.getProperty("db.url"),
                "jdbc:mysql://localhost:3306/cinema_db"
                        + "?useUnicode=true&characterEncoding=UTF-8"
                        + "&serverTimezone=UTC&useSSL=false&allowPublicKeyRetrieval=true");

        USER = firstNonBlank(
                System.getProperty("cinema.db.user"),
                System.getenv("CINEMA_DB_USER"),
                CONFIG.getProperty("db.user"),
                "root");

        PASSWORD = firstNonBlank(
                System.getProperty("cinema.db.password"),
                System.getenv("CINEMA_DB_PASSWORD"),
                CONFIG.getProperty("db.password"),
                "");

        DRIVER = firstNonBlank(
                System.getProperty("cinema.db.driver"),
                System.getenv("CINEMA_DB_DRIVER"),
                CONFIG.getProperty("db.driver"),
                "com.mysql.cj.jdbc.Driver");

        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError(
                    "MySQL JDBC driver not found (" + DRIVER + "). "
                    + "Put mysql-connector-j-8.x.jar in WEB-INF/lib.");
        }
    }

    private DBConnection() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    public static String getUrl() {
        return URL;
    }

    /** Safe connection test used by health checks. */
    public static boolean testConnection() {
        try (Connection c = getConnection()) {
            return c != null && c.isValid(3);
        } catch (SQLException e) {
            System.err.println("[DBConnection] Connection failed: " + e.getMessage());
            return false;
        }
    }

    private static String firstNonBlank(String... values) {
        for (String value : values) {
            if (value != null && !value.trim().isEmpty()) {
                return value.trim();
            }
        }
        return "";
    }
}
