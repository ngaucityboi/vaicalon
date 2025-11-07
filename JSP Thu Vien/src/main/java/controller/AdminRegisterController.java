package controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import dao.UserDAO;

public class AdminRegisterController extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        // Cho phép truy cập trực tiếp trang đăng ký admin, việc bảo mật sẽ được kiểm soát bởi mã bảo mật
        req.getRequestDispatcher("/jsp/admin-register.jsp").forward(req, res);
    }

    // Mã bảo mật cố định cho việc đăng ký admin - trong thực tế nên lưu trong config hoặc database
    private static final String ADMIN_SECURITY_CODE = "Admin@2025#Security";
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        res.setCharacterEncoding("UTF-8");
        
        // Kiểm tra mã bảo mật trước khi cho phép đăng ký
        String securityCode = req.getParameter("securityCode");
        if (securityCode == null || !ADMIN_SECURITY_CODE.equals(securityCode.trim())) {
            req.setAttribute("error", "Mã bảo mật không chính xác.");
            req.getRequestDispatcher("/jsp/admin-register.jsp").forward(req, res);
            return;
        }

        String email = req.getParameter("email") != null ? req.getParameter("email").trim() : "";
        String username = req.getParameter("username") != null ? req.getParameter("username").trim() : "";
        String password = req.getParameter("password") != null ? req.getParameter("password").trim() : "";
        String confirmPassword = req.getParameter("confirmPassword") != null ? req.getParameter("confirmPassword").trim() : "";

        if (email.isEmpty() || username.isEmpty() || password.isEmpty() || confirmPassword.isEmpty()) {
            req.setAttribute("error", "Vui lòng điền đầy đủ thông tin.");
            req.getRequestDispatcher("/jsp/admin-register.jsp").forward(req, res);
            return;
        }

        if (!email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {
            req.setAttribute("error", "Email không hợp lệ.");
            req.getRequestDispatcher("/jsp/admin-register.jsp").forward(req, res);
            return;
        }

        if (!password.equals(confirmPassword)) {
            req.setAttribute("error", "Mật khẩu nhập lại không khớp.");
            req.getRequestDispatcher("/jsp/admin-register.jsp").forward(req, res);
            return;
        }

        UserDAO dao = new UserDAO();
        if (dao.emailExists(email)) {
            req.setAttribute("error", "Email đã tồn tại.");
            req.getRequestDispatcher("/jsp/admin-register.jsp").forward(req, res);
            return;
        }

        boolean success = dao.createAdmin(email, username, password);
        if (success) {
            // Hiển thị thông báo thành công và chuyển về trang đăng nhập
            // Chuyển hướng về trang login với thông báo thành công
            res.sendRedirect(req.getContextPath() + "/login?message=admin_register_success");
        } else {
            req.setAttribute("error", "Tạo admin thất bại, thử lại sau.");
            req.getRequestDispatcher("/jsp/admin-register.jsp").forward(req, res);
        }
    }
}
