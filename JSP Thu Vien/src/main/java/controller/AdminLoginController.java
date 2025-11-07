package controller;

import java.io.IOException;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.UserDAO;
import model.Admin;
@WebServlet("/AdminLoginController")
public class AdminLoginController extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;
    
    @Override
    public void init() {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && "ADMIN".equals(session.getAttribute("userRole"))) {
            // Chuyển hướng admin đến trang chủ admin
            response.sendRedirect(request.getContextPath() + "/jsp/admin-home.jsp");
        } else {
            // Nếu chưa đăng nhập, hiển thị trang đăng nhập admin
            RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/admin-login.jsp");
            dispatcher.forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        
        try {
            // Xác thực admin
            Admin admin = userDAO.authenticateAdmin(username, password);
            
            if (admin != null) {
                // Tạo session mới để tránh session fixation
                HttpSession oldSession = request.getSession(false);
                if (oldSession != null) {
                    oldSession.invalidate();
                }
                
                HttpSession newSession = request.getSession(true);
                newSession.setAttribute("userId", admin.getId());
                newSession.setAttribute("username", admin.getUsername());
                newSession.setAttribute("userRole", "ADMIN");
                
                // Chuyển hướng đến trang chủ admin
                response.sendRedirect(request.getContextPath() + "/jsp/admin-home.jsp");
            } else {
                request.setAttribute("error", "Tên đăng nhập hoặc mật khẩu Admin không đúng!");
                RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/admin-login.jsp");
                dispatcher.forward(request, response);
            }
        } catch (Exception e) {
            request.setAttribute("error", "Lỗi hệ thống, vui lòng thử lại sau.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/admin-login.jsp");
            dispatcher.forward(request, response);
        }
    }
}