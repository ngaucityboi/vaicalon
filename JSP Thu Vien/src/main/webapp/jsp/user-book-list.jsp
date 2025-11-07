<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Danh sách sách</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        .book-card {
            height: 100%;
            transition: transform 0.2s;
        }
        .book-card:hover {
            transform: translateY(-5px);
        }
        .book-status {
            position: absolute;
            top: 10px;
            right: 10px;
        }
    </style>
</head>
<body class="bg-light">
    <!-- Navbar -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="#"><i class="bi bi-book"></i> Thư viện</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/jsp/user-home.jsp">
                            <i class="bi bi-house"></i> Trang chủ
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active" href="${pageContext.request.contextPath}/book?action=userList">
                            <i class="bi bi-book"></i> Danh sách sách
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/borrowings/user">
                            <i class="bi bi-journal-check"></i> Sách đã mượn
                        </a>
                    </li>
                </ul>
                <div class="d-flex align-items-center">
                    <span class="navbar-text text-white me-3">
                        Xin chào, <b>${sessionScope.username}</b>
                    </span>
                    <a href="${pageContext.request.contextPath}/LogoutController" class="btn btn-outline-light btn-sm">
                        <i class="bi bi-box-arrow-right"></i> Đăng xuất
                    </a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <!-- Thông báo -->
        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                ${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="message" scope="session" />
        </c:if>
        
        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                ${sessionScope.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="error" scope="session" />
        </c:if>

        <!-- Bộ lọc -->
        <div class="row mb-4">
            <div class="col">
                <div class="btn-group">
                    <a href="${pageContext.request.contextPath}/book?action=userList" 
                       class="btn ${empty filterType ? 'btn-primary' : 'btn-outline-primary'}">
                        <i class="bi bi-grid"></i> Tất cả sách
                    </a>
                    <a href="${pageContext.request.contextPath}/book?action=userAvailable" 
                       class="btn ${filterType == 'available' ? 'btn-primary' : 'btn-outline-primary'}">
                        <i class="bi bi-book"></i> Sách có sẵn
                    </a>
                </div>
            </div>
            <div class="col-md-4">
                <form class="d-flex" action="${pageContext.request.contextPath}/book" method="get">
                    <input type="hidden" name="action" value="userSearch">
                    <input type="text" name="keyword" class="form-control me-2" placeholder="Tìm kiếm sách...">
                    <button type="submit" class="btn btn-outline-primary">
                        <i class="bi bi-search"></i>
                    </button>
                </form>
            </div>
        </div>

        <!-- Danh sách sách -->
        <div class="row row-cols-1 row-cols-md-3 g-4">
            <c:forEach var="book" items="${books}">
                <div class="col">
                    <div class="card book-card">
                        <div class="book-status">
                            <c:choose>
                                <c:when test="${book.availableQuantity > 0}">
                                    <span class="badge bg-success">Có sẵn</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge bg-danger">Hết sách</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div class="card-body">
                            <h5 class="card-title">${book.title}</h5>
                            <p class="card-text">
                                <strong><i class="bi bi-person"></i> Tác giả:</strong> ${book.author}<br>
                                <strong><i class="bi bi-building"></i> NXB:</strong> ${book.publisher}<br>
                                <strong><i class="bi bi-calendar"></i> Năm:</strong> ${book.year}<br>
                                <strong><i class="bi bi-tag"></i> Thể loại:</strong> ${book.category}<br>
                                <strong><i class="bi bi-graph-up"></i> Còn lại:</strong> ${book.availableQuantity}/${book.totalQuantity}
                            </p>
                            <div class="d-flex justify-content-between align-items-end">
                                <span class="text-primary fw-bold">
                                    <fmt:formatNumber value="${book.price}" type="currency" currencySymbol="đ" maxFractionDigits="0"/>
                                </span>
                                <c:if test="${book.availableQuantity > 0}">
                                    <button type="button" class="btn btn-primary btn-sm" 
                                            data-bs-toggle="modal" data-bs-target="#borrowModal${book.id}">
                                        <i class="bi bi-journal-plus"></i> Mượn sách
                                    </button>
                                </c:if>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Modal mượn sách -->
                    <div class="modal fade" id="borrowModal${book.id}" tabindex="-1">
                        <div class="modal-dialog">
                            <div class="modal-content">
                                <div class="modal-header">
                                    <h5 class="modal-title">Xác nhận mượn sách</h5>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                </div>
                                <div class="modal-body">
                                    <p>Bạn muốn mượn sách: <strong>${book.title}</strong>?</p>
                                    <p>Thông tin sách:</p>
                                    <ul>
                                        <li>Tác giả: ${book.author}</li>
                                        <li>Nhà xuất bản: ${book.publisher}</li>
                                        <li>Số lượng còn: ${book.availableQuantity}</li>
                                    </ul>
                                </div>
                                <div class="modal-footer">
                                    <form action="${pageContext.request.contextPath}/borrowings" method="post" style="display: inline;">
                                        <input type="hidden" name="action" value="borrow">
                                        <input type="hidden" name="bookId" value="${book.id}">
                                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                                        <button type="submit" class="btn btn-primary">Xác nhận mượn</button>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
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