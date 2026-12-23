package dao;

import model.User;
import util.DBConnection;
import util.PasswordUtil;
import util.Validation;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    public static Connection getConnection() throws SQLException {
        return DBConnection.getConnection();
    }

    /** Registers a normal user. The password is hashed here, never stored raw. */
    public boolean register(User user) {
        if (user == null || Validation.isBlank(user.getEmail())
                || Validation.isBlank(user.getPasswordHash())
                || Validation.isBlank(user.getFullName())) {
            return false;
        }
        String sql = "INSERT INTO users (email, password_hash, full_name, phone, role) "
                + "VALUES (?, ?, ?, ?, 'user')";
        String email = user.getEmail().trim().toLowerCase();
        String hash = PasswordUtil.isHashed(user.getPasswordHash())
                ? user.getPasswordHash()
                : PasswordUtil.hash(user.getPasswordHash());

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, hash);
            ps.setString(3, user.getFullName().trim());
            ps.setString(4, Validation.trim(user.getPhone()));
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            // 1062 = duplicate key (email already registered)
            if (e.getErrorCode() != 1062) {
                e.printStackTrace();
            }
            return false;
        }
    }

    /**
     * Authenticates a normal user (never an admin).
     * Legacy plain-text passwords are upgraded to PBKDF2 after a successful login.
     */
    public User authenticateUser(String email, String password) {
        if (Validation.isBlank(email) || Validation.isBlank(password)) {
            return null;
        }
        String sql = "SELECT id, email, password_hash, full_name, phone, role, created_at "
                + "FROM users WHERE email = ? LIMIT 1";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                String stored = rs.getString("password_hash");
                if (!PasswordUtil.verify(password, stored)) {
                    return null;
                }
                User user = mapRow(rs);
                if (!PasswordUtil.isHashed(stored)) {
                    upgradePassword(user.getId(), password);
                }
                return user;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    private void upgradePassword(int userId, String rawPassword) {
        String sql = "UPDATE users SET password_hash = ? WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, PasswordUtil.hash(rawPassword));
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[UserDAO] Could not upgrade password hash: " + e.getMessage());
        }
    }

    public User getById(int id) {
        String sql = "SELECT id, email, password_hash, full_name, phone, role, created_at "
                + "FROM users WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT id, email, password_hash, full_name, phone, role, created_at "
                + "FROM users ORDER BY created_at DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                users.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return users;
    }

    public int getTotalUsers() {
        return count("SELECT COUNT(*) FROM users WHERE role = 'user'");
    }

    public boolean emailExists(String email) {
        if (Validation.isBlank(email)) {
            return false;
        }
        String sql = "SELECT 1 FROM users WHERE email = ? UNION ALL "
                + "SELECT 1 FROM admins WHERE email = ? LIMIT 1";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            ps.setString(2, email.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private int count(String sql) {
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        }
    }

    private User mapRow(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getInt("id"));
        user.setEmail(rs.getString("email"));
        user.setPasswordHash(rs.getString("password_hash"));
        user.setFullName(rs.getString("full_name"));
        user.setPhone(rs.getString("phone"));
        user.setRole(rs.getString("role"));
        user.setCreatedAt(rs.getTimestamp("created_at"));
        return user;
    }
}
