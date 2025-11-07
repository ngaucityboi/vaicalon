package controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.UserDAO;
import model.BorrowInfo;
import model.User;

public class UserController extends HttpServlet {
    private UserDAO userDAO;

    @Override
    public void init() {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        try {
            switch (action) {
                case "list":
                    listUsers(request, response, null);
                    break;
                case "active":
                    listUsers(request, response, 1);
                    break;
                case "inactive":
                    listUsers(request, response, 0);
                    break;
                case "block":
                    blockUser(request, response);
                    break;
                case "unblock":
                    unblockUser(request, response);
                    break;
                case "delete":
                    deleteUser(request, response);
                    break;
                case "borrowings":
                    viewUserBorrowings(request, response);
                    break;
                default:
                    listUsers(request, response, null);
            }
        } catch (Exception ex) {
            throw new ServletException(ex);
        }
    }

    private void listUsers(HttpServletRequest request, HttpServletResponse response, Integer status)
            throws ServletException, IOException {
        List<User> users;
        String pageTitle;
        String filterType = null;

        if (status == null) {
            users = userDAO.getAllUsers();
            pageTitle = "Tất cả người dùng";
        } else if (status == 1) {
            users = userDAO.getUsersByStatus("active");
            pageTitle = "Người dùng đang hoạt động";
            filterType = "active";
        } else {
            users = userDAO.getUsersByStatus("banned");
            pageTitle = "Người dùng đã bị khóa";
            filterType = "inactive";
        }

        // Cập nhật số sách đang mượn cho mỗi người dùng
        for (User user : users) {
            int borrowedCount = userDAO.getBorrowedBooksCount(user.getId());
            user.setBorrowedBooksCount(borrowedCount);
        }

        request.setAttribute("users", users);
        request.setAttribute("pageTitle", pageTitle);
        request.setAttribute("filterType", filterType);
        request.getRequestDispatcher("/jsp/user-list.jsp").forward(request, response);
    }

    private void blockUser(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        userDAO.updateUserStatus(id, "banned");
        setSuccessMessage(request, "Đã khóa người dùng thành công");
        response.sendRedirect("user?action=list");
    }

    private void unblockUser(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        userDAO.updateUserStatus(id, "active");
        setSuccessMessage(request, "Đã mở khóa người dùng thành công");
        response.sendRedirect("user?action=list");
    }

    private void deleteUser(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        if (userDAO.getBorrowedBooksCount(id) > 0) {
            setErrorMessage(request, "Không thể xóa người dùng đang mượn sách");
        } else {
            userDAO.deleteUser(id);
            setSuccessMessage(request, "Đã xóa người dùng thành công");
        }
        response.sendRedirect("user?action=list");
    }

    private void viewUserBorrowings(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int userId = Integer.parseInt(request.getParameter("id"));
        User user = userDAO.getUser(userId);
        List<BorrowInfo> borrowings = userDAO.getUserBorrowings(userId);
        
        request.setAttribute("user", user);
        request.setAttribute("borrowings", borrowings);
        request.getRequestDispatcher("/jsp/user-borrowings.jsp").forward(request, response);
    }

    private void setSuccessMessage(HttpServletRequest request, String message) {
        HttpSession session = request.getSession();
        session.setAttribute("successMessage", message);
    }

    private void setErrorMessage(HttpServletRequest request, String message) {
        HttpSession session = request.getSession();
        session.setAttribute("errorMessage", message);
    }
}