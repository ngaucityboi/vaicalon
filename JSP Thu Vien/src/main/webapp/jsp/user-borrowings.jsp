<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Chi tiết mượn sách - ${user.username}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        .table th { 
            background-color: #0046a7a2;
        }
        .table td {
            vertical-align: middle;
        }
    </style>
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
                    <li class="nav-item">
                        <a class="nav-link active" href="user?action=list">Quản lý người dùng</a>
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
        <!-- Hiển thị thông báo -->
        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                ${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("message"); %>
        </c:if>
        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                ${sessionScope.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("error"); %>
        </c:if>

        <nav aria-label="breadcrumb">
            <ol class="breadcrumb">
                <li class="breadcrumb-item"><a href="user?action=list">Quản lý người dùng</a></li>
                <li class="breadcrumb-item active">Chi tiết mượn sách</li>
            </ol>
        </nav>

        <div class="card mb-4">
            <div class="card-body">
                <h5 class="card-title">
                    <i class="bi bi-person me-2"></i>
                    Thông tin người dùng
                </h5>
                <div class="row mt-3">
                    <div class="col-md-4">
                        <p class="mb-1"><strong>Tên người dùng:</strong> ${user.username}</p>
                        <p class="mb-1"><strong>Email:</strong> ${user.email}</p>
                        <p class="mb-1">
                            <strong>Trạng thái:</strong>
                            <span class="badge ${user.status == 'active' ? 'bg-success' : 'bg-danger'}">
                                ${user.status == 'active' ? 'Đang hoạt động' : 'Đã khóa'}
                            </span>
                        </p>
                    </div>
                    <div class="col-md-4">
                        <p class="mb-1">
                            <strong>Số sách đang mượn:</strong>
                            <span class="badge bg-primary">${user.borrowedBooksCount} sách</span>
                        </p>
                    </div>
                </div>
            </div>
        </div>

        <!-- Hiển thị thông báo -->
        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                ${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("message"); %>
        </c:if>
        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                ${sessionScope.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("error"); %>
        </c:if>

        <!-- Sách đang mượn -->
        <div class="card mb-4">
            <div class="card-body">
                <h5 class="card-title">
                    <i class="bi bi-book me-2"></i>
                    Sách đang mượn
                </h5>
                <div class="table-responsive mt-3">
                    <table class="table table-bordered table-hover">
                        <thead class="table-primary">
                            <tr>
                                <th>ID Sách</th>
                                <th>Tên sách</th>
                                <th>Tác giả</th>
                                <th>Ngày mượn</th>
                                <th>Hạn trả</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="borrow" items="${borrowings}">
                                <c:if test="${empty borrow.returnDate}">
                                    <tr>
                                        <td>${borrow.bookId}</td>
                                        <td>${borrow.book.title}</td>
                                        <td>${borrow.book.author}</td>
                                        <td>
                                            <fmt:formatDate value="${borrow.borrowDate}" pattern="dd/MM/yyyy HH:mm"/>
                                        </td>
                                        <td>
                                            <fmt:formatDate value="${borrow.dueDate}" pattern="dd/MM/yyyy"/>
                                        </td>
                                        <td>
                                            <form action="${pageContext.request.contextPath}/borrowings/return" method="post" style="display: inline;">
                                                <input type="hidden" name="bookId" value="${borrow.bookId}"/>
                                                <button type="submit" class="btn btn-sm btn-warning">
                                                    <i class="bi bi-arrow-return-left"></i> Trả sách
                                                </button>
                                            </form>
                                        </td>
                                    </tr>
                                </c:if>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Lịch sử mượn sách -->
        <div class="card">
            <div class="card-body">
                <h5 class="card-title">
                    <i class="bi bi-clock-history me-2"></i>
                    Lịch sử mượn sách
                </h5>
                <div class="table-responsive mt-3">
                    <table class="table table-bordered table-hover">
                        <thead class="table-secondary">
                            <tr>
                                <th>ID Sách</th>
                                <th>Tên sách</th>
                                <th>Tác giả</th>
                                <th>Ngày mượn</th>
                                <th>Ngày trả</th>
                                <th>Trạng thái</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="borrow" items="${borrowings}">
                                <c:if test="${not empty borrow.returnDate}">
                                    <tr>
                                        <td>${borrow.bookId}</td>
                                        <td>${borrow.book.title}</td>
                                        <td>${borrow.book.author}</td>
                                        <td>
                                            <fmt:formatDate value="${borrow.borrowDate}" pattern="dd/MM/yyyy HH:mm"/>
                                        </td>
                                        <td>
                                            <fmt:formatDate value="${borrow.returnDate}" pattern="dd/MM/yyyy HH:mm"/>
                                        </td>
                                        <td>
                                            <span class="badge bg-success">Đã trả</span>
                                        </td>
                                    </tr>
                                </c:if>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>