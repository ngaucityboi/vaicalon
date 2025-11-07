package controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.BorrowingDAO;
import dao.UserDAO;
import model.Borrowing;
import model.User;

@WebServlet("/borrowings/*")
public class BorrowingController extends HttpServlet {
    private BorrowingDAO borrowingDAO;
    private UserDAO userDAO;

    public void init() {
        borrowingDAO = new BorrowingDAO();
        userDAO = new UserDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getPathInfo();
        if (action == null) {
            action = "/";
        }

        switch (action) {
            case "/list":
                listBorrowings(request, response);
                break;
            case "/user":
                listUserBorrowings(request, response);
                break;
            default:
                response.sendRedirect(request.getContextPath() + "/borrowings/list");
                break;
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getPathInfo();
        if (action == null) {
            action = "/";
        }

        switch (action) {
            case "/borrow":
                borrowBook(request, response);
                break;
            case "/return":
                returnBook(request, response);
                break;
            default:
                response.sendRedirect(request.getContextPath() + "/borrowings/list");
                break;
        }
    }

    private void listBorrowings(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Borrowing> borrowings = borrowingDAO.getAllBorrowings();
        request.setAttribute("borrowings", borrowings);
        request.getRequestDispatcher("/jsp/borrowing-list.jsp").forward(request, response);
    }

    private void listUserBorrowings(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        
        if (userId != null) {
            User user = userDAO.getUser(userId);
            List<Borrowing> borrowings = borrowingDAO.getUserBorrowings(userId);
            request.setAttribute("user", user);
            request.setAttribute("borrowings", borrowings);
            request.getRequestDispatcher("/jsp/user-borrowings.jsp").forward(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/LoginController");
        }
    }

    private void borrowBook(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        String returnUrl = request.getContextPath() + "/borrowings/user"; // Chuyển hướng đến trang sách đã mượn
        
        try {
            // Kiểm tra đăng nhập
            if (userId == null) {
                session.setAttribute("error", "Vui lòng đăng nhập để mượn sách!");
                response.sendRedirect(request.getContextPath() + "/LoginController");
                return;
            }

            // Lấy và kiểm tra bookId
            String bookIdStr = request.getParameter("bookId");
            if (bookIdStr == null || bookIdStr.trim().isEmpty()) {
                session.setAttribute("error", "Thông tin sách không hợp lệ!");
                response.sendRedirect(returnUrl);
                return;
            }

            int bookId = Integer.parseInt(bookIdStr);
            
            // Kiểm tra xem đã mượn sách này chưa
            if (borrowingDAO.isBookCurrentlyBorrowed(userId, bookId)) {
                session.setAttribute("error", "Bạn đã mượn quyển sách này rồi!");
                response.sendRedirect(returnUrl);
                return;
            }

            // Thực hiện mượn sách
            boolean success = borrowingDAO.borrowBook(userId, bookId);
            if (success) {
                session.setAttribute("message", "Mượn sách thành công!");
                // Chuyển hướng đến trang danh sách sách đã mượn
                response.sendRedirect(request.getContextPath() + "/borrowings?action=user");
                return;
            } else {
                session.setAttribute("error", "Không thể mượn sách. Vui lòng thử lại!");
                response.sendRedirect(returnUrl);
            }

        } catch (NumberFormatException e) {
            session.setAttribute("error", "Thông tin sách không hợp lệ!");
            response.sendRedirect(returnUrl);
        } catch (Exception e) {
            session.setAttribute("error", "Có lỗi xảy ra: " + e.getMessage());
            response.sendRedirect(returnUrl);
        }
    }

    private void returnBook(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        String returnUrl = request.getContextPath() + "/borrowings/user";
        
        try {
            // Kiểm tra đăng nhập
            if (userId == null) {
                session.setAttribute("error", "Vui lòng đăng nhập để trả sách!");
                response.sendRedirect(request.getContextPath() + "/LoginController");
                return;
            }

            // Lấy và kiểm tra bookId
            String bookIdStr = request.getParameter("bookId");
            if (bookIdStr == null || bookIdStr.trim().isEmpty()) {
                session.setAttribute("error", "Thông tin sách không hợp lệ!");
                response.sendRedirect(returnUrl);
                return;
            }

            int bookId = Integer.parseInt(bookIdStr);
            
            // Kiểm tra xem có đang mượn sách này không
            if (!borrowingDAO.isBookCurrentlyBorrowed(userId, bookId)) {
                session.setAttribute("error", "Bạn không mượn quyển sách này!");
                response.sendRedirect(returnUrl);
                return;
            }

            // Thực hiện trả sách
            boolean success = borrowingDAO.returnBook(userId, bookId);
            if (success) {
                session.setAttribute("message", "Trả sách thành công!");
            } else {
                session.setAttribute("error", "Không thể trả sách. Vui lòng thử lại!");
            }

        } catch (NumberFormatException e) {
            session.setAttribute("error", "Thông tin sách không hợp lệ!");
        } catch (Exception e) {
            session.setAttribute("error", "Có lỗi xảy ra: " + e.getMessage());
        }
        
        response.sendRedirect(returnUrl);
    }
}