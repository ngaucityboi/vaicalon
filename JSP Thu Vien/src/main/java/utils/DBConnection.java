package utils;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    public static Connection getConnection() {
        Connection conn = null;
        try {
            // Kiểm tra driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Kết nối đến cơ sở dữ liệu
            conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/library_db?useUnicode=true&characterEncoding=utf8", "root", "");
        } catch (ClassNotFoundException | SQLException e) {
            System.err.println("❌ Lỗi khi kết nối đến cơ sở dữ liệu: " + e.getMessage());
        }

        if (conn == null) {
            System.err.println("❌ Kết nối cơ sở dữ liệu thất bại. Vui lòng kiểm tra thông tin kết nối.");
        }

        return conn;
    }

    // Test main
    public static void main(String[] args) {
        try {
            Connection conn = getConnection();
            if (conn != null)
                System.out.println("✅ Kết nối MySQL thành công!");
            else
                System.out.println("❌ Kết nối thất bại!");
        } catch (Exception e) {
            System.err.println("❌ Đã xảy ra lỗi: " + e.getMessage());
        }
    }
}
