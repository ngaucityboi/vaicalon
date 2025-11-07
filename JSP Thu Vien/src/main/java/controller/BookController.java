package controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import dao.BookDAO;
import dao.BorrowingDAO;
import model.Book;

public class BookController extends HttpServlet {
    private BookDAO bookDAO;
    private BorrowingDAO borrowingDAO;
    
    @Override
    public void init() throws ServletException {
        bookDAO = new BookDAO();
        borrowingDAO = new BorrowingDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }
        
        String userRole = (String) request.getSession().getAttribute("userRole");
        boolean isAdmin = "ADMIN".equals(userRole);

        switch (action) {
            case "new":
                if (isAdmin) showNewForm(request, response);
                else response.sendRedirect(request.getContextPath() + "/book?action=userLibrary");
                break;
            case "edit":
                if (isAdmin) showEditForm(request, response);
                else response.sendRedirect(request.getContextPath() + "/book?action=userLibrary");
                break;
            case "delete":
                if (isAdmin) deleteBook(request, response);
                else response.sendRedirect(request.getContextPath() + "/book?action=userLibrary");
                break;
            case "available":
                if (isAdmin) listAvailableBooks(request, response);
                else listAvailableBooksForUser(request, response);
                break;
            case "borrowed":
                if (isAdmin) listBorrowedBooks(request, response);
                else response.sendRedirect(request.getContextPath() + "/book?action=userLibrary");
                break;
            case "userAvailable":
                listAvailableBooksForUser(request, response);
                break;
            case "userList":
                listBooksForUser(request, response);
                break;
            case "userBorrow":
                listBooksForBorrowing(request, response);
                break;
            case "userLibrary":
                showUserLibrary(request, response);
                break;
            case "search":
            case "userSearch":
                searchBooks(request, response);
                break;
            default:
                if (isAdmin) listBooks(request, response);
                else showUserLibrary(request, response);
                break;
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        System.out.println("BookController.doPost() called");
        System.out.println("Request URI: " + request.getRequestURI());
        System.out.println("Context Path: " + request.getContextPath());
        System.out.println("Session ID: " + request.getSession().getId());
        
        String action = request.getParameter("action");
        String userRole = (String) request.getSession().getAttribute("userRole");
        
        System.out.println("Action: " + action);
        System.out.println("User Role: " + userRole);
        System.out.println("User ID: " + request.getSession().getAttribute("userId"));
        
        switch (action) {
            case "add":
                if ("ADMIN".equals(userRole)) {
                    addBook(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/book?action=userList");
                }
                break;
            case "update":
                if ("ADMIN".equals(userRole)) {
                    updateBook(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/book?action=userList");
                }
                break;
            case "borrow":
                handleBorrow(request, response);
                break;
        }
    }
    
    private void listBooks(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Book> books = bookDAO.getAllBooks();
        request.setAttribute("books", books);
        request.setAttribute("pageTitle", "Tất cả sách");
        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-list.jsp");
        dispatcher.forward(request, response);
    }
    
    private void listAvailableBooks(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Book> books = bookDAO.getAllBooks();
        // Lọc sách có sẵn (có số lượng > 0)
        List<Book> availableBooks = new ArrayList<>();
        for (Book book : books) {
            if (book.getAvailableQuantity() > 0) {
                availableBooks.add(book);
            }
        }
        request.setAttribute("books", availableBooks);
        request.setAttribute("pageTitle", "Sách có thể mượn");
        request.setAttribute("filterType", "available");
        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-list.jsp");
        dispatcher.forward(request, response);
    }
    
    private void listBorrowedBooks(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Book> books = bookDAO.getBorrowedBooks();
        request.setAttribute("books", books);
        request.setAttribute("filterType", "borrowed");
        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-list.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showNewForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-form.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        Book book = bookDAO.getBookById(id);
        request.setAttribute("book", book);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-form.jsp");
        dispatcher.forward(request, response);
    }
    
    private void addBook(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        
        try {
            String title = request.getParameter("title");
            String author = request.getParameter("author");
            String publisher = request.getParameter("publisher");
            String category = request.getParameter("category");
            int year = Integer.parseInt(request.getParameter("year"));
            double price = Double.parseDouble(request.getParameter("price"));
            int totalQuantity = Integer.parseInt(request.getParameter("totalQuantity"));
            
            if (title == null || title.trim().isEmpty() ||
                author == null || author.trim().isEmpty() ||
                publisher == null || publisher.trim().isEmpty() ||
                category == null || category.trim().isEmpty()) {
                throw new IllegalArgumentException("Vui lòng điền đầy đủ thông tin sách.");
            }
            
            if (year < 1900 || year > 2025) {
                throw new IllegalArgumentException("Năm xuất bản không hợp lệ.");
            }
            
            if (price < 0) {
                throw new IllegalArgumentException("Giá sách không thể âm.");
            }
            
            if (totalQuantity < 0) {
                throw new IllegalArgumentException("Số lượng sách không thể âm.");
            }
            
            Book book = new Book();
            book.setTitle(title.trim());
            book.setAuthor(author.trim());
            book.setPublisher(publisher.trim());
            book.setCategory(category.trim());
            book.setYear(year);
            book.setPrice(price);
            book.setTotalQuantity(totalQuantity);
            book.setAvailableQuantity(totalQuantity);
            
            boolean success = bookDAO.addBook(book);
            
            if (success) {
                request.getSession().setAttribute("message", "Thêm sách thành công!");
                response.sendRedirect(request.getContextPath() + "/book?action=list");
            } else {
                request.setAttribute("error", "Không thể thêm sách. Vui lòng thử lại.");
                request.setAttribute("book", book);
                RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-form.jsp");
                dispatcher.forward(request, response);
            }
            
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Vui lòng nhập đúng định dạng số.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-form.jsp");
            dispatcher.forward(request, response);
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
            RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-form.jsp");
            dispatcher.forward(request, response);
        }
    }
    
    private void updateBook(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        Book book = null;
        
        try {
            String idStr = request.getParameter("id");
            if (idStr == null || idStr.trim().isEmpty()) {
                throw new IllegalArgumentException("ID sách không hợp lệ");
            }
            
            int id = Integer.parseInt(idStr.trim());
            book = bookDAO.getBookById(id);
            if (book == null) {
                throw new IllegalArgumentException("Không tìm thấy sách cần cập nhật");
            }
            
            String title = request.getParameter("title");
            String author = request.getParameter("author");
            String publisher = request.getParameter("publisher");
            String category = request.getParameter("category");
            
            if (title == null || title.trim().isEmpty()) {
                throw new IllegalArgumentException("Vui lòng nhập tên sách");
            }
            if (author == null || author.trim().isEmpty()) {
                throw new IllegalArgumentException("Vui lòng nhập tên tác giả");
            }
            if (publisher == null || publisher.trim().isEmpty()) {
                throw new IllegalArgumentException("Vui lòng nhập nhà xuất bản");
            }
            if (category == null || category.trim().isEmpty()) {
                throw new IllegalArgumentException("Vui lòng nhập thể loại");
            }
            
            int year = Integer.parseInt(request.getParameter("year"));
            if (year < 1900 || year > 2025) {
                throw new IllegalArgumentException("Năm xuất bản phải từ 1900 đến 2025");
            }
            
            double price = Double.parseDouble(request.getParameter("price"));
            if (price < 0) {
                throw new IllegalArgumentException("Giá sách không thể âm");
            }
            
            int totalQuantity = Integer.parseInt(request.getParameter("totalQuantity"));
            if (totalQuantity < 0) {
                throw new IllegalArgumentException("Tổng số lượng không thể âm");
            }
            
            int availableQuantity = Integer.parseInt(request.getParameter("availableQuantity"));
            if (availableQuantity < 0) {
                throw new IllegalArgumentException("Số lượng có sẵn không thể âm");
            }
            if (availableQuantity > totalQuantity) {
                throw new IllegalArgumentException("Số lượng có sẵn không thể lớn hơn tổng số lượng");
            }
            
            book.setTitle(title.trim());
            book.setAuthor(author.trim());
            book.setPublisher(publisher.trim());
            book.setCategory(category.trim());
            book.setYear(year);
            book.setPrice(price);
            book.setTotalQuantity(totalQuantity);
            book.setAvailableQuantity(availableQuantity);
            
            boolean success = bookDAO.updateBook(book);
            
            if (success) {
                request.getSession().setAttribute("message", "Cập nhật sách thành công!");
                response.sendRedirect(request.getContextPath() + "/book?action=list");
            } else {
                throw new IllegalArgumentException("Không thể cập nhật sách. Vui lòng thử lại.");
            }
            
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
            request.setAttribute("book", book);
            RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-form.jsp");
            dispatcher.forward(request, response);
        }
    }
    
    private void deleteBook(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        boolean success = bookDAO.deleteBook(id);
        if (success) {
            request.getSession().setAttribute("message", "Xóa sách thành công!");
        } else {
            request.getSession().setAttribute("error", "Không thể xóa sách. Có thể sách đang được mượn.");
        }
        response.sendRedirect(request.getContextPath() + "/book?action=list");
    }

    private void listBooksForUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Book> books = bookDAO.getAllBooks();
        request.setAttribute("books", books);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-list.jsp");
        dispatcher.forward(request, response);
    }

    private void listAvailableBooksForUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Book> books = bookDAO.getAllBooks();
        List<Book> availableBooks = new ArrayList<>();
        for (Book book : books) {
            if (book.getAvailableQuantity() > 0) {
                availableBooks.add(book);
            }
        }
        request.setAttribute("books", availableBooks);
        request.setAttribute("filterType", "available");
        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-list.jsp");
        dispatcher.forward(request, response);
    }
    
    private void listBooksForBorrowing(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Book> books = bookDAO.getAllBooks();
        List<Book> availableBooks = new ArrayList<>();
        for (Book book : books) {
            if (book.getAvailableQuantity() > 0) {
                availableBooks.add(book);
            }
        }
        request.setAttribute("books", availableBooks);
        request.setAttribute("filterType", "available");
        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/user-borrow-book.jsp");
        dispatcher.forward(request, response);
    }
    
    private void searchBooks(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        List<Book> books = bookDAO.getAllBooks();
        List<Book> searchResults = new ArrayList<>();
        
        if (keyword != null && !keyword.trim().isEmpty()) {
            keyword = keyword.toLowerCase();
            for (Book book : books) {
                if (book.getTitle().toLowerCase().contains(keyword) ||
                    book.getAuthor().toLowerCase().contains(keyword) ||
                    book.getCategory().toLowerCase().contains(keyword)) {
                    searchResults.add(book);
                }
            }
        }
        
        request.setAttribute("books", searchResults);
        request.setAttribute("filterType", "search");
        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/book-list.jsp");
        dispatcher.forward(request, response);
    }
    
    private void handleBorrow(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/book?action=userBorrow");
    }

    private void showUserLibrary(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Book> books = bookDAO.getAllBooks();
        // Lấy danh sách các thể loại sách
        List<String> categories = new ArrayList<>();
        for (Book book : books) {
            if (!categories.contains(book.getCategory())) {
                categories.add(book.getCategory());
            }
        }
        request.setAttribute("books", books);
        request.setAttribute("categories", categories);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/user-library.jsp");
        dispatcher.forward(request, response);
    }
}