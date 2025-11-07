package controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.UserDAO;
import model.User;

public class LoginController extends HttpServlet {
    private static final int SESSION_TIMEOUT_SECONDS = 30 * 60; // 30 phút

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        try {
            req.setCharacterEncoding("UTF-8"); // Xử lý tiếng Việt
            String email = req.getParameter("email");
            String password = req.getParameter("password");

            // Kiểm tra dữ liệu đầu vào
            if (email == null || email.trim().isEmpty() || 
                password == null || password.trim().isEmpty()) {
                req.setAttribute("error", "Vui lòng nhập đầy đủ email và mật khẩu.");
                req.getRequestDispatcher("/jsp/login.jsp").forward(req, resp);
                return;
            }

            UserDAO dao = new UserDAO();
            User user = dao.checkLogin(email.trim(), password);

            if (user != null) {
                // Kiểm tra xem có phải là admin không
                if ("admin".equals(user.getRole())) {
                    // Nếu là admin, từ chối đăng nhập và yêu cầu sử dụng trang đăng nhập admin
                    req.setAttribute("error", "Tài khoản admin vui lòng đăng nhập tại trang đăng nhập dành cho admin");
                    req.getRequestDispatcher("/jsp/login.jsp").forward(req, resp);
                    return;
                }
                
                // Prevent session fixation: invalidate old session and create new one
                HttpSession oldSession = req.getSession(false);
                if (oldSession != null) {
                    oldSession.invalidate();
                }
                
                HttpSession newSession = req.getSession(true);
                newSession.setMaxInactiveInterval(SESSION_TIMEOUT_SECONDS);

                // Store user info in session
                newSession.setAttribute("userId", user.getId());
                newSession.setAttribute("readerId", user.getId());
                newSession.setAttribute("userEmail", user.getEmail());
                newSession.setAttribute("userRole", "USER");
                newSession.setAttribute("username", user.getUsername());

                // Set secure session cookie
                Cookie sessionCookie = new Cookie("JSESSIONID", newSession.getId());
                sessionCookie.setHttpOnly(true);
                sessionCookie.setPath(req.getContextPath());
                
                resp.addCookie(sessionCookie);

                // Chuyển hướng người dùng đến trang chủ user
                resp.sendRedirect(req.getContextPath() + "/jsp/user-home.jsp");
            } else {
                req.setAttribute("error", "Email hoặc mật khẩu không đúng.");
                req.setAttribute("email", email); // Giữ lại email đã nhập
                req.getRequestDispatcher("/jsp/login.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            // Log error
            e.printStackTrace();
            
            // Show user-friendly error message
            req.setAttribute("error", "Có lỗi xảy ra. Vui lòng thử lại sau.");
            req.getRequestDispatcher("/jsp/login.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Kiểm tra nếu người dùng đã đăng nhập
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("userId") != null) {
            String userRole = (String) session.getAttribute("userRole");
            // Chuyển hướng đến trang chủ user nếu đã đăng nhập
            if ("USER".equals(userRole)) {
                resp.sendRedirect(req.getContextPath() + "/jsp/user-home.jsp");
                return;
            }
            // Nếu là admin, yêu cầu đăng nhập lại tại trang admin
            if ("ADMIN".equals(userRole)) {
                resp.sendRedirect(req.getContextPath() + "/AdminLoginController");
                return;
            }
        }
        
        // Kiểm tra thông báo từ admin register
        String message = req.getParameter("message");
        if ("admin_register_success".equals(message)) {
            req.setAttribute("message", "Tạo tài khoản admin thành công! Vui lòng đăng nhập.");
        }
        
        // Hiển thị form login
        req.getRequestDispatcher("/jsp/login.jsp").forward(req, resp);
    }
}
