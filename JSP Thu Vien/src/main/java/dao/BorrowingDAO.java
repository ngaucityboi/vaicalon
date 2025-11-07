package dao;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Logger;

import model.Book;
import model.Borrowing;
import model.User;
import utils.DBConnection;

public class BorrowingDAO {
    private static final Logger LOGGER = Logger.getLogger(BorrowingDAO.class.getName());
    private BookDAO bookDAO = new BookDAO();
    private UserDAO userDAO = new UserDAO();

    public boolean borrowBook(int userId, int bookId) {
        Connection conn = null;
        PreparedStatement ps = null;
        PreparedStatement updatePs = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Bắt đầu transaction
            
            // Kiểm tra và cập nhật số lượng sách
            String checkSql = "SELECT available_quantity FROM books WHERE id = ? FOR UPDATE";
            System.out.println("Executing SQL: " + checkSql);
            ps = conn.prepareStatement(checkSql);
            ps.setInt(1, bookId);
            rs = ps.executeQuery();
            
            if (rs.next() && rs.getInt("available_quantity") > 0) {
                // Set thời gian mượn
                Date borrowDate = new Date(System.currentTimeMillis());

                // Thêm bản ghi mượn sách
                // Calculate due_date as 14 days from borrow_date
                Date dueDate = new Date(borrowDate.getTime() + 14L * 24 * 60 * 60 * 1000);
                String insertSql = "INSERT INTO borrows (user_id, book_id, borrow_date, status, due_date) " +
                                 "VALUES (?, ?, ?, 'BORROWING', ?)";
                System.out.println("Executing SQL: " + insertSql);
                System.out.println("Executing SQL: " + insertSql);
                ps = conn.prepareStatement(insertSql);
                ps.setInt(1, userId);
                ps.setInt(2, bookId);
                ps.setDate(3, borrowDate);
                ps.setDate(4, dueDate);
                
                if (ps.executeUpdate() > 0) {
                    // Cập nhật số lượng sách
                    String updateSql = "UPDATE books SET available_quantity = available_quantity - 1, " +
                                     "available = CASE WHEN available_quantity - 1 <= 0 THEN 0 ELSE 1 END " +
                                     "WHERE id = ?";
                    System.out.println("Executing SQL: " + updateSql);
                    updatePs = conn.prepareStatement(updateSql);
                    updatePs.setInt(1, bookId);
                    
                    if (updatePs.executeUpdate() > 0) {
                        conn.commit();
                        return true;
                    }
                }
            }
            
            conn.rollback();
            return false;
            
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    LOGGER.severe(String.format("Lỗi khi rollback transaction: %s", ex.getMessage()));
                }
            }
            LOGGER.severe(String.format("Lỗi SQL khi mượn sách: %s", e.getMessage()));
            return false;
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) { }
            if (ps != null) try { ps.close(); } catch (SQLException e) { }
            if (updatePs != null) try { updatePs.close(); } catch (SQLException e) { }
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) { }
            }
        }
    }

    public boolean returnBook(int userId, int bookId) {
        Connection conn = null;
        PreparedStatement ps = null;
        PreparedStatement updatePs = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Bắt đầu transaction
            
            // Lấy borrow_id từ userId và bookId
            String getBorrowIdSql = "SELECT id FROM borrows WHERE user_id = ? AND book_id = ? AND status = 'BORROWING'";
            System.out.println("Executing SQL: " + getBorrowIdSql);
            ps = conn.prepareStatement(getBorrowIdSql);
            ps.setInt(1, userId);
            ps.setInt(2, bookId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                int borrowId = rs.getInt("id");
                return returnBook(borrowId);
            }
            
            return false;
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    LOGGER.severe(String.format("Lỗi khi rollback transaction: %s", ex.getMessage()));
                }
            }
            LOGGER.severe(String.format("Lỗi SQL khi trả sách: %s", e.getMessage()));
            return false;
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) { }
            if (ps != null) try { ps.close(); } catch (SQLException e) { }
            if (updatePs != null) try { updatePs.close(); } catch (SQLException e) { }
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) { }
            }
        }
    }

    private boolean returnBook(int borrowingId) {
        Connection conn = null;
        PreparedStatement ps = null;
        PreparedStatement updatePs = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Bắt đầu transaction
            
            // Cập nhật trạng thái mượn sách
            String sql = "UPDATE borrows SET status = 'RETURNED', return_date = ? WHERE id = ?";
            System.out.println("Executing SQL: " + sql);
            ps = conn.prepareStatement(sql);
            Date returnDate = new Date(System.currentTimeMillis());
            ps.setDate(1, returnDate);
            ps.setInt(2, borrowingId);
            
            if (ps.executeUpdate() > 0) {
                // Lấy book_id từ bản ghi mượn
                String getBookIdSql = "SELECT book_id FROM borrows WHERE id = ?";
                ps = conn.prepareStatement(getBookIdSql);
                ps.setInt(1, borrowingId);
                rs = ps.executeQuery();
                
                if (rs.next()) {
                    int bookId = rs.getInt("book_id");
                    // Cập nhật số lượng và trạng thái sách
                    String updateBookSql = "UPDATE books SET available_quantity = available_quantity + 1, " +
                                         "available = 1 WHERE id = ?";
                    System.out.println("Executing SQL: " + updateBookSql);
                    updatePs = conn.prepareStatement(updateBookSql);
                    updatePs.setInt(1, bookId);
                    
                    if (updatePs.executeUpdate() > 0) {
                        conn.commit();
                        return true;
                    }
                }
            }
            
            conn.rollback();
            return false;
            
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    LOGGER.severe(String.format("Lỗi khi rollback transaction: %s", ex.getMessage()));
                }
            }
            LOGGER.severe(String.format("Lỗi SQL khi trả sách: %s", e.getMessage()));
            return false;
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) { }
            if (ps != null) try { ps.close(); } catch (SQLException e) { }
            if (updatePs != null) try { updatePs.close(); } catch (SQLException e) { }
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) { }
            }
        }
    }

    public List<Borrowing> getUserBorrowings(int userId) {
        List<Borrowing> borrowings = new ArrayList<>();
        String sql = "SELECT b.*, bk.* FROM borrows b " +
                    "JOIN books bk ON b.book_id = bk.id " +
                    "WHERE b.user_id = ? ORDER BY b.borrow_date DESC";
        System.out.println("Executing SQL: " + sql);
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                Borrowing borrowing = new Borrowing();
                borrowing.setId(rs.getInt("id"));
                borrowing.setUserId(rs.getInt("user_id"));
                borrowing.setBookId(rs.getInt("book_id"));
                borrowing.setBorrowDate(rs.getDate("borrow_date"));
                borrowing.setReturnDate(rs.getDate("return_date"));
                borrowing.setStatus(rs.getString("status"));
                borrowing.setDueDate(rs.getDate("due_date"));
                
                // Set book information
                Book book = new Book();
                book.setId(rs.getInt("book_id"));
                book.setTitle(rs.getString("title"));
                book.setAuthor(rs.getString("author"));
                book.setPublisher(rs.getString("publisher"));
                book.setYear(rs.getInt("year"));
                book.setCategory(rs.getString("category"));
                book.setAvailable(rs.getInt("available"));
                book.setPrice(rs.getDouble("price"));
                book.setTotalQuantity(rs.getInt("total_quantity"));
                book.setAvailableQuantity(rs.getInt("available_quantity"));
                borrowing.setBook(book);
                
                borrowings.add(borrowing);
            }
        } catch (SQLException e) {
            LOGGER.severe(String.format("Lỗi SQL khi lấy danh sách mượn sách: %s", e.getMessage()));
        }
        return borrowings;
    }

    public int countCurrentBorrowings(int userId) {
        String sql = "SELECT COUNT(*) FROM borrows WHERE user_id = ? AND status = 'BORROWING'";
        System.out.println("Executing SQL: " + sql);
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            LOGGER.severe(String.format("Lỗi SQL khi đếm số sách đang mượn: %s", e.getMessage()));
        }
        return 0;
    }

    public boolean isBookCurrentlyBorrowed(int userId, int bookId) {
        String sql = "SELECT COUNT(*) FROM borrows WHERE user_id = ? AND book_id = ? AND status = 'BORROWING'";
        System.out.println("Executing SQL: " + sql);
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ps.setInt(2, bookId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            LOGGER.severe(String.format("Lỗi SQL khi kiểm tra sách đang mượn: %s", e.getMessage()));
        }
        return false;
    }

    public List<Borrowing> getAllBorrowings() {
        List<Borrowing> borrowings = new ArrayList<>();
        String sql = "SELECT b.*, bk.title, bk.author, u.username FROM borrows b " +
                    "JOIN books bk ON b.book_id = bk.id " +
                    "JOIN users u ON b.user_id = u.id " +
                    "ORDER BY b.borrow_date DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                Borrowing borrowing = new Borrowing();
                borrowing.setId(rs.getInt("id"));
                borrowing.setUserId(rs.getInt("user_id"));
                borrowing.setBookId(rs.getInt("book_id"));
                borrowing.setBorrowDate(rs.getDate("borrow_date"));
                borrowing.setReturnDate(rs.getDate("return_date"));
                borrowing.setStatus(rs.getString("status"));
                
                // Set book information
                Book book = new Book();
                book.setId(rs.getInt("book_id"));
                book.setTitle(rs.getString("title"));
                book.setAuthor(rs.getString("author"));
                borrowing.setBook(book);
                
                // Set user information
                User user = new User();
                user.setId(rs.getInt("user_id"));
                user.setUsername(rs.getString("username"));
                borrowing.setUser(user);
                
                borrowings.add(borrowing);
            }
        } catch (SQLException e) {
            LOGGER.severe(String.format("Lỗi SQL khi lấy tất cả các mượn sách: %s", e.getMessage()));
        }
        return borrowings;
    }
}