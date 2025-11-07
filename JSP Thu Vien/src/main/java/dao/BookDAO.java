package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import model.Book;
import model.BorrowInfo;
import utils.DBConnection;

public class BookDAO {
    
    // Thêm sách mới
    public boolean addBook(Book book) {
        String sql = "INSERT INTO books (title, author, publisher, year, category, price, total_quantity, available_quantity, available) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try {
            // Kiểm tra kết nối
            Connection conn = DBConnection.getConnection();
            if (conn == null) {
                System.out.println("Lỗi: Không thể kết nối đến database");
                return false;
            }

            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                // Đặt các tham số với kiểm tra null
                pstmt.setString(1, book.getTitle());
                pstmt.setString(2, book.getAuthor());
                pstmt.setString(3, book.getPublisher());
                pstmt.setInt(4, book.getYear());
                pstmt.setString(5, book.getCategory());
                pstmt.setDouble(6, book.getPrice());
                pstmt.setInt(7, book.getTotalQuantity());
                pstmt.setInt(8, book.getAvailableQuantity());
                pstmt.setInt(9, book.getAvailableQuantity() > 0 ? 1 : 0);
                
                // Thực thi câu lệnh SQL và kiểm tra kết quả
                int rowsAffected = pstmt.executeUpdate();
                System.out.println("Số dòng được thêm: " + rowsAffected);
                return rowsAffected > 0;
            }
        } catch (SQLException e) {
            System.out.println("Lỗi SQL khi thêm sách: " + e.getMessage());
            System.out.println("SQL State: " + e.getSQLState());
            System.out.println("Error Code: " + e.getErrorCode());
            e.printStackTrace();
            return false;
        } catch (Exception e) {
            System.out.println("Lỗi không mong đợi khi thêm sách: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    // Cập nhật thông tin sách
    public boolean updateBook(Book book) {
        String sql = "UPDATE books SET title=?, author=?, publisher=?, year=?, category=?, price=?, total_quantity=?, available_quantity=?, available=? WHERE id=?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, book.getTitle());
            pstmt.setString(2, book.getAuthor());
            pstmt.setString(3, book.getPublisher());
            pstmt.setInt(4, book.getYear());
            pstmt.setString(5, book.getCategory());
            pstmt.setDouble(6, book.getPrice());
            pstmt.setInt(7, book.getTotalQuantity());
            pstmt.setInt(8, book.getAvailableQuantity());
            pstmt.setInt(9, book.getAvailableQuantity() > 0 ? 1 : 0);
            pstmt.setInt(10, book.getId());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Xóa sách
    public boolean deleteBook(int bookId) {
        String sql = "DELETE FROM books WHERE id=?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, bookId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Lấy danh sách tất cả sách
    public List<Book> getAllBooks() {
        List<Book> books = new ArrayList<>();
        String sql = "SELECT * FROM books";
        
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                Book book = new Book();
                book.setId(rs.getInt("id"));
                book.setTitle(rs.getString("title"));
                book.setAuthor(rs.getString("author"));
                book.setPublisher(rs.getString("publisher"));
                book.setYear(rs.getInt("year"));
                book.setCategory(rs.getString("category"));
                book.setPrice(rs.getDouble("price"));
                book.setTotalQuantity(rs.getInt("total_quantity"));
                book.setAvailableQuantity(rs.getInt("available_quantity"));
                book.setAvailable(rs.getInt("available"));
                books.add(book);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return books;
    }
    
    // Lấy danh sách sách có sẵn để mượn
    public List<Book> getAvailableBooks() {
        List<Book> books = new ArrayList<>();
        String sql = "SELECT * FROM books WHERE available_quantity > 0 ORDER BY id";
        
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                Book book = new Book();
                book.setId(rs.getInt("id"));
                book.setTitle(rs.getString("title"));
                book.setAuthor(rs.getString("author"));
                book.setPublisher(rs.getString("publisher"));
                book.setYear(rs.getInt("year"));
                book.setCategory(rs.getString("category"));
                book.setPrice(rs.getDouble("price"));
                book.setTotalQuantity(rs.getInt("total_quantity"));
                book.setAvailableQuantity(rs.getInt("available_quantity"));
                book.setAvailable(rs.getInt("available"));
                books.add(book);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return books;
    }
    
    // Lấy danh sách sách đang được mượn (số lượng có sẵn nhỏ hơn tổng số)
    public List<Book> getBorrowedBooks() {
        List<Book> books = new ArrayList<>();
        String sql = "SELECT * FROM books WHERE available_quantity < total_quantity ORDER BY (total_quantity - available_quantity) DESC";
        
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                Book book = new Book();
                book.setId(rs.getInt("id"));
                book.setTitle(rs.getString("title"));
                book.setAuthor(rs.getString("author"));
                book.setPublisher(rs.getString("publisher"));
                book.setYear(rs.getInt("year"));
                book.setCategory(rs.getString("category"));
                book.setPrice(rs.getDouble("price"));
                book.setTotalQuantity(rs.getInt("total_quantity"));
                book.setAvailableQuantity(rs.getInt("available_quantity"));
                book.setAvailable(rs.getInt("available"));
                books.add(book);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return books;
    }
    
    // Lấy số lượng sách đang được mượn
    public int getBorrowedCount(int bookId) {
        String sql = "SELECT COUNT(*) FROM borrows WHERE book_id = ? AND status = 'Đang mượn'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, bookId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Lấy danh sách người mượn của một cuốn sách
    public List<BorrowInfo> getBorrowers(int bookId) {
        List<BorrowInfo> borrowers = new ArrayList<>();
        String sql = "SELECT u.username, u.email, b.borrow_date, b.return_date " +
                    "FROM borrows b " +
                    "JOIN users u ON b.reader_id = u.id " +
                    "WHERE b.book_id = ? AND b.status = 'Đang mượn' " +
                    "ORDER BY b.borrow_date DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, bookId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                BorrowInfo info = new BorrowInfo();
                info.setUsername(rs.getString("username"));
                info.setEmail(rs.getString("email"));
                info.setBorrowDate(rs.getTimestamp("borrow_date"));
                info.setReturnDate(rs.getTimestamp("return_date"));
                borrowers.add(info);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return borrowers;
    }

    // Lấy thông tin một cuốn sách theo ID
    public Book getBookById(int id) {
        String sql = "SELECT * FROM books WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                Book book = new Book();
                book.setId(rs.getInt("id"));
                book.setTitle(rs.getString("title"));
                book.setAuthor(rs.getString("author"));
                book.setPublisher(rs.getString("publisher"));
                book.setYear(rs.getInt("year"));
                book.setCategory(rs.getString("category"));
                book.setPrice(rs.getDouble("price"));
                book.setTotalQuantity(rs.getInt("total_quantity"));
                book.setAvailableQuantity(rs.getInt("available_quantity"));
                book.setAvailable(rs.getInt("available"));
                return book;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
}