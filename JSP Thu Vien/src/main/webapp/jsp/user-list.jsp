<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Quản lý người dùng</title>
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
        <c:if test="${not empty sessionScope.successMessage}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                ${sessionScope.successMessage}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("successMessage"); %>
        </c:if>

        <div class="d-flex justify-content-between align-items-center mb-4">
            <h2>Quản lý người dùng</h2>
            <div class="btn-group">
                <a href="user?action=list" class="btn ${filterType == null ? 'btn-dark' : 'btn-outline-dark'}">
                    <i class="bi bi-people"></i> Tất cả người dùng
                </a>
                <a href="user?action=active" class="btn ${filterType == 'active' ? 'btn-success' : 'btn-outline-success'}">
                    <i class="bi bi-person-check"></i> Đang hoạt động
                </a>
                <a href="user?action=inactive" class="btn ${filterType == 'inactive' ? 'btn-danger' : 'btn-outline-danger'}">
                    <i class="bi bi-person-x"></i> Đã khóa
                </a>
            </div>
        </div>

        <!-- Tiêu đề và số lượng -->
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 class="mb-0">
                <i class="bi bi-people me-2"></i>
                ${pageTitle} 
                <span class="badge bg-secondary">${users.size()} người dùng</span>
            </h5>
            
            <c:if test="${filterType != null}">
                <a href="user?action=list" class="btn btn-sm btn-outline-secondary">
                    <i class="bi bi-x"></i> Bỏ lọc
                </a>
            </c:if>
        </div>

        <div class="table-responsive">
            <table class="table table-bordered table-hover">
                <thead class="table-dark">
                    <tr>
                        <th>ID</th>
                        <th>Tên người dùng</th>
                        <th>Email</th>
                        <th>Vai trò</th>
                        <th>Số sách đang mượn</th>
                        <th>Trạng thái</th>
                        <th>Thao tác</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="user" items="${users}">
                        <tr>
                            <td>${user.id}</td>
                            <td>${user.username}</td>
                            <td>${user.email}</td>
                            <td>
                                <span class="badge ${user.role == 'admin' ? 'bg-danger' : 'bg-primary'}">
                                    ${user.role == 'admin' ? 'Admin' : 'Người dùng'}
                                </span>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${user.borrowedBooksCount > 0}">
                                        <a href="user?action=borrowings&id=${user.id}" class="badge bg-info text-decoration-none">
                                            ${user.borrowedBooksCount} sách <i class="bi bi-info-circle"></i>
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-secondary">0 sách</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <span class="badge ${user.status == 'active' ? 'bg-success' : 'bg-danger'}">
                                    ${user.status == 'active' ? 'Đang hoạt động' : 'Đã khóa'}
                                </span>
                            </td>
                            <td>
                                <div class="btn-group">
                                    <c:if test="${user.role != 'admin'}">
                                        <c:choose>
                                            <c:when test="${user.status == 'active'}">
                                                <a href="user?action=block&id=${user.id}" 
                                                   class="btn btn-sm btn-warning"
                                                   onclick="return confirm('Bạn có chắc muốn khóa người dùng này?')">
                                                    <i class="bi bi-lock"></i> Khóa
                                                </a>
                                            </c:when>
                                            <c:otherwise>
                                                <a href="user?action=unblock&id=${user.id}" 
                                                   class="btn btn-sm btn-success"
                                                   onclick="return confirm('Bạn có chắc muốn mở khóa cho người dùng này?')">
                                                    <i class="bi bi-unlock"></i> Mở khóa
                                                </a>
                                            </c:otherwise>
                                        </c:choose>
                                        <a href="user?action=delete&id=${user.id}" 
                                           class="btn btn-sm btn-danger"
                                           onclick="return confirm('Bạn có chắc muốn xóa người dùng này?')">
                                            <i class="bi bi-trash"></i> Xóa
                                        </a>
                                    </c:if>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Tự động đóng alert sau 3 giây
        document.addEventListener('DOMContentLoaded', function() {
            var alerts = document.querySelectorAll('.alert');
            alerts.forEach(function(alert) {
                setTimeout(function() {
                    var bsAlert = new bootstrap.Alert(alert);
                    bsAlert.close();
                }, 3000);
            });
        });
    </script>
</body>
</html>