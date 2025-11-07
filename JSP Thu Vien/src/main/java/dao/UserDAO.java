package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Logger;

import org.mindrot.jbcrypt.BCrypt;

import model.Admin;
import model.BorrowInfo;
import model.User;
import utils.DBConnection;

public class UserDAO {
    private static final Logger LOGGER = Logger.getLogger(UserDAO.class.getName());

    // Lấy thông tin admin theo username và kiểm tra mật khẩu
    public Admin authenticateAdmin(String username, String password) {
        String sql = "SELECT id, email, username, password FROM admins WHERE username = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String hashedPassword = rs.getString("password");
                    if (BCrypt.checkpw(password, hashedPassword)) {
                        Admin admin = new Admin();
                        admin.setId(rs.getInt("id"));
                        admin.setEmail(rs.getString("email"));
                        admin.setUsername(rs.getString("username"));
                        admin.setPassword(hashedPassword); // Không cần thiết phải lưu mật khẩu trong session
                        return admin;
                    }
                }
            }
        } catch (SQLException e) {
            LOGGER.severe(() -> "Lỗi SQL khi xác thực admin: " + e.getMessage());
        }
        return null;
    }

    // Tạo user mới vào bảng users
    public boolean createUser(String email, String username, String plainPassword) {
        String hashed = BCrypt.hashpw(plainPassword, BCrypt.gensalt(12));
        String sql = "INSERT INTO users (email, username, password, status) VALUES (?, ?, ?, 'active')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, username);
            ps.setString(3, hashed);
            ps.executeUpdate();
            return true;
        } catch (SQLException e) {
            LOGGER.severe(() -> "Lỗi SQL khi tạo user: " + e.getMessage());
            return false;
        }
    }

    // Tạo admin mới vào bảng admins
    public boolean createAdmin(String email, String username, String plainPassword) {
        String hashed = BCrypt.hashpw(plainPassword, BCrypt.gensalt(12));
        String sql = "INSERT INTO admins (email, username, password) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, username);
            ps.setString(3, hashed);
            ps.executeUpdate();
            return true;
        } catch (SQLException e) {
            LOGGER.severe("Lỗi SQL khi tạo admin: " + e.getMessage());
            return false;
        }
    }

    // Kiểm tra login cho cả user và admin
    public User checkLogin(String email, String plainPassword) {
        // Kiểm tra trong bảng admin trước
        String adminSql = "SELECT id, email, username, password FROM admins WHERE email = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(adminSql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String hashed = rs.getString("password");
                    if (BCrypt.checkpw(plainPassword, hashed)) {
                        User u = new User();
                        u.setId(rs.getInt("id"));
                        u.setEmail(rs.getString("email"));
                        u.setUsername(rs.getString("username"));
                        u.setRole("admin");
                        return u;
                    }
                }
            }
        } catch (SQLException e) {
            LOGGER.severe(() -> "Lỗi SQL khi kiểm tra login admin: " + e.getMessage());
        }

        // Nếu không phải admin, kiểm tra trong bảng users
        String userSql = "SELECT id, email, username, password FROM users WHERE email = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(userSql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String hashed = rs.getString("password");
                    if (BCrypt.checkpw(plainPassword, hashed)) {
                        User u = new User();
                        u.setId(rs.getInt("id"));
                        u.setEmail(rs.getString("email"));
                        u.setUsername(rs.getString("username"));
                        u.setRole("user");
                        return u;
                    }
                }
            }
        } catch (SQLException e) {
            LOGGER.severe(() -> "Lỗi SQL khi kiểm tra login user: " + e.getMessage());
        }
        return null;
    }
    
    // Kiểm tra email tồn tại trong cả hai bảng
    public boolean emailExists(String email) {
        // Kiểm tra trong bảng admin
        String adminSql = "SELECT id FROM admins WHERE email = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(adminSql)) {
            ps.setString(1, email);
            if (ps.executeQuery().next()) {
                return true;
            }
        } catch (SQLException e) {
            LOGGER.severe(() -> "Lỗi SQL khi kiểm tra email admin: " + e.getMessage());
            return false;
        }

        // Kiểm tra trong bảng users
        String userSql = "SELECT id FROM users WHERE email = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(userSql)) {
            ps.setString(1, email);
            return ps.executeQuery().next();
        } catch (SQLException e) {
            LOGGER.severe(() -> "Lỗi SQL khi kiểm tra email user: " + e.getMessage());
            return false;
        }
    }

    // Tùy chọn: tạo user và admin mặc định nếu chưa có
    public void ensureDefaultUsers() {
        try (Connection conn = DBConnection.getConnection()) {
            // Kiểm tra admin
            String checkAdmin = "SELECT COUNT(*) FROM admins";
            try (PreparedStatement ps = conn.prepareStatement(checkAdmin);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next() && rs.getInt(1) == 0) {
                    createAdmin("admin@library.local", "admin", "12345678");
                }
            }

            // Kiểm tra users
            String checkUser = "SELECT COUNT(*) FROM users";
            try (PreparedStatement ps = conn.prepareStatement(checkUser);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next() && rs.getInt(1) == 0) {
                    createUser("reader1@library.local", "reader1", "12345678");
                }
            }
        } catch (SQLException e) {
            LOGGER.severe(() -> "Lỗi SQL khi đảm bảo user mặc định: " + e.getMessage());
        }
    }

    // Lấy danh sách tất cả người dùng
    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT id, email, username, status FROM users";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                User user = new User();
                user.setId(rs.getInt("id"));
                user.setEmail(rs.getString("email"));
                user.setUsername(rs.getString("username"));
                user.setStatus(rs.getString("status"));
                user.setRole("user");
                users.add(user);
            }
        } catch (SQLException e) {
            LOGGER.severe("Lỗi SQL khi lấy danh sách users: " + e.getMessage());
        }
        return users;
    }

    // Lấy danh sách người dùng theo trạng thái
    public List<User> getUsersByStatus(String status) {
        List<User> users = new ArrayList<>();
        String sql = "SELECT id, email, username, status FROM users WHERE status = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setEmail(rs.getString("email"));
                    user.setUsername(rs.getString("username"));
                    user.setStatus(rs.getString("status"));
                    user.setRole("user");
                    users.add(user);
                }
            }
        } catch (SQLException e) {
            LOGGER.severe("Lỗi SQL khi lấy danh sách users theo status: " + e.getMessage());
        }
        return users;
    }

    // Lấy thông tin một người dùng
    public User getUser(int id) {
        String sql = "SELECT id, email, username, status FROM users WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setEmail(rs.getString("email"));
                    user.setUsername(rs.getString("username"));
                    user.setStatus(rs.getString("status"));
                    user.setRole("user");
                    // Thêm số sách đang mượn
                    user.setBorrowedBooksCount(getBorrowedBooksCount(id));
                    return user;
                }
            }
        } catch (SQLException e) {
            LOGGER.severe("Lỗi SQL khi lấy thông tin user: " + e.getMessage());
        }
        return null;
    }

    // Cập nhật trạng thái người dùng
    public boolean updateUserStatus(int id, String status) {
        String sql = "UPDATE users SET status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.severe("Lỗi SQL khi cập nhật trạng thái user: " + e.getMessage());
            return false;
        }
    }

    // Xóa người dùng
    public boolean deleteUser(int id) {
        String sql = "DELETE FROM users WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.severe("Lỗi SQL khi xóa user: " + e.getMessage());
            return false;
        }
    }

    // Đếm số sách đang mượn của người dùng
    public int getBorrowedBooksCount(int userId) {
        String sql = "SELECT COUNT(*) FROM borrows WHERE reader_id = ? AND status = 'Đang mượn'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            LOGGER.severe("Lỗi SQL khi đếm sách đang mượn: " + e.getMessage());
        }
        return 0;
    }

    // Lấy danh sách sách đang mượn của người dùng
    public List<BorrowInfo> getUserBorrowings(int userId) {
        List<BorrowInfo> borrowings = new ArrayList<>();
        String sql = "SELECT b.*, br.borrow_date, br.return_date FROM books b " +
                    "JOIN borrows br ON b.id = br.book_id " +
                    "WHERE br.reader_id = ? ORDER BY br.borrow_date DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    BorrowInfo borrowInfo = new BorrowInfo();
                    borrowInfo.setBookId(rs.getInt("id"));
                    borrowInfo.setTitle(rs.getString("title"));
                    borrowInfo.setAuthor(rs.getString("author"));
                    borrowInfo.setBorrowDate(rs.getTimestamp("borrow_date"));
                    borrowInfo.setReturnDate(rs.getTimestamp("return_date"));
                    borrowings.add(borrowInfo);
                }
            }
        } catch (SQLException e) {
            LOGGER.severe("Lỗi SQL khi lấy danh sách sách đang mượn: " + e.getMessage());
        }
        return borrowings;
    }
}
