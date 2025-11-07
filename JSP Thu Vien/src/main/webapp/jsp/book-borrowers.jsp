<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Danh sách người mượn - ${book.title}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body>
    <!-- Navbar -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
        <div class="container">
            <a class="navbar-brand" href="#">Thư viện</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="jsp/home.jsp">Trang chủ</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="book?action=list">Quản lý sách</a>
                    </li>
                </ul>
                <div class="navbar-text">
                    Xin chào, ${sessionScope.username}
                    <a href="LogoutController" class="btn btn-outline-light ms-3">Đăng xuất</a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="card">
            <div class="card-header">
                <h4 class="mb-0">Danh sách người mượn sách "${book.title}"</h4>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table table-striped">
                        <thead>
                            <tr>
                                <th>Người mượn</th>
                                <th>Email</th>
                                <th>Ngày mượn</th>
                                <th>Hạn trả</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="borrower" items="${borrowers}">
                                <tr>
                                    <td>${borrower.username}</td>
                                    <td>${borrower.email}</td>
                                    <td>${borrower.borrowDate}</td>
                                    <td>
                                        <span class="badge ${borrower.dueDate lt now ? 'bg-danger' : 'bg-success'}">
                                            ${borrower.dueDate}
                                        </span>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
                
                <div class="mt-3">
                    <a href="book?action=list" class="btn btn-secondary">
                        <i class="bi bi-arrow-left"></i> Quay lại danh sách sách
                    </a>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>