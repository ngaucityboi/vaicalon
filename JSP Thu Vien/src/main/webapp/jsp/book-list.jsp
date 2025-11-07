<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Quản lý sách</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        .table th { 
            background-color: #0046a7a2;
        }
        .badge {
            font-size: 0.9em;
        }
        .btn-group .btn {
            margin-right: 5px;
        }
        .navbar {
            margin-bottom: 20px;
        }
        .table td {
            vertical-align: middle;
        }
    </style>
</head>
<body>
    <!-- Debug Session Info -->
    <c:if test="${sessionScope.userId == null}">
        <div class="alert alert-warning">
            Session không có userId. Vui lòng đăng nhập lại.
        </div>
    </c:if>

    <!-- Navbar -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
        <div class="container">
            <a class="navbar-brand" href="#"><i class="bi bi-book"></i> Thư viện</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <c:choose>
                        <c:when test="${sessionScope.userRole eq 'ADMIN'}">
                            <li class="nav-item">
                                <a class="nav-link" href="${pageContext.request.contextPath}/jsp/home.jsp"><i class="bi bi-house"></i> Dashboard</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link active" href="${pageContext.request.contextPath}/book?action=list"><i class="bi bi-book"></i> Quản lý sách</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="${pageContext.request.contextPath}/user?action=list"><i class="bi bi-people"></i> Quản lý người dùng</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="#"><i class="bi bi-graph-up"></i> Thống kê</a>
                            </li>
                        </c:when>
                        <c:otherwise>
                            <li class="nav-item">
                                <a class="nav-link" href="${pageContext.request.contextPath}/jsp/user-home.jsp"><i class="bi bi-house"></i> Trang chủ</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link active" href="${pageContext.request.contextPath}/book?action=userList"><i class="bi bi-book"></i> Danh sách sách</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="${pageContext.request.contextPath}/borrowings/user"><i class="bi bi-journal-check"></i> Sách đã mượn</a>
                            </li>
                        </c:otherwise>
                    </c:choose>
                </ul>
                <div class="d-flex align-items-center">
                    <span class="navbar-text text-white me-3">
                        Xin chào, ${sessionScope.username}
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

        <div class="mb-4">
            <div class="d-flex justify-content-between align-items-center">
                <div class="btn-group">
                    <c:choose>
                        <c:when test="${sessionScope.userRole eq 'ADMIN'}">
                            <a href="${pageContext.request.contextPath}/book?action=list" 
                               class="btn ${empty filterType ? 'btn-dark' : 'btn-outline-dark'}">
                                <i class="bi bi-list"></i> Tất cả sách
                            </a>
                            <a href="${pageContext.request.contextPath}/book?action=available" 
                               class="btn ${filterType == 'available' ? 'btn-success' : 'btn-outline-success'}">
                                <i class="bi bi-book"></i> Sách có sẵn
                            </a>
                            <a href="${pageContext.request.contextPath}/book?action=borrowed" 
                               class="btn ${filterType == 'borrowed' ? 'btn-info' : 'btn-outline-info'}">
                                <i class="bi bi-journal-check"></i> Sách đang mượn
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/book?action=userList" 
                               class="btn ${empty filterType ? 'btn-dark' : 'btn-outline-dark'}">
                                <i class="bi bi-list"></i> Tất cả sách
                            </a>
                            <a href="${pageContext.request.contextPath}/book?action=userAvailable" 
                               class="btn ${filterType == 'available' ? 'btn-success' : 'btn-outline-success'}">
                                <i class="bi bi-book"></i> Sách có sẵn
                            </a>
                        </c:otherwise>
                    </c:choose>
                </div>
                
                <c:if test="${sessionScope.userRole eq 'ADMIN'}">
                    <div>
                        <a href="${pageContext.request.contextPath}/book?action=new" class="btn btn-primary">
                            <i class="bi bi-plus-circle"></i> Thêm sách mới
                        </a>
                    </div>
                </c:if>
            </div>
        </div>
        
        <!-- Bảng danh sách sách -->
        <div class="table-responsive">
            <table class="table table-bordered table-hover">
                <thead class="table-dark">
                    <tr>
                        <th>ID</th>
                        <th>Tên sách</th>
                        <th>Tác giả</th>
                        <th>Nhà xuất bản</th>
                        <th>Thể loại</th>
                        <th>Năm XB</th>
                        <th>Giá</th>
                        <th>Tổng số</th>
                        <th>Có sẵn</th>
                        <th>Trạng thái</th>
                        <th>Thao tác</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="book" items="${books}">
                        <tr>
                            <td>${book.id}</td>
                            <td>${book.title}</td>
                            <td>${book.author}</td>
                            <td>${book.publisher}</td>
                            <td>${book.category}</td>
                            <td>${book.year}</td>
                            <td><fmt:formatNumber value="${book.price}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></td>
                            <td>${book.totalQuantity}</td>
                            <td>${book.availableQuantity}</td>
                            <td>
                                <span class="badge bg-${book.availableQuantity > 0 ? 'success' : 'danger'}">
                                    ${book.availableQuantity > 0 ? 'Có sẵn' : 'Hết sách'}
                                </span>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${sessionScope.userRole eq 'ADMIN'}">
                                        <div class="btn-group">
                                            <a href="${pageContext.request.contextPath}/book?action=edit&id=${book.id}" 
                                               class="btn btn-sm btn-primary">
                                                <i class="bi bi-pencil"></i> Sửa
                                            </a>
                                            <a href="${pageContext.request.contextPath}/book?action=delete&id=${book.id}" 
                                               class="btn btn-sm btn-danger" 
                                               onclick="return confirm('Bạn có chắc muốn xóa sách này?')">
                                                <i class="bi bi-trash"></i> Xóa
                                            </a>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <c:if test="${book.availableQuantity > 0}">
                                            <button type="button" class="btn btn-sm btn-success" 
                                                    data-bs-toggle="modal" data-bs-target="#borrowModal${book.id}">
                                                <i class="bi bi-journal-plus"></i> Mượn sách
                                            </button>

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
                                                            <form action="${pageContext.request.contextPath}/book" method="post">
                                                                <input type="hidden" name="action" value="borrow">
                                                                <input type="hidden" name="bookId" value="${book.id}">
                                                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                                                                <button type="submit" class="btn btn-success">Xác nhận mượn</button>
                                                            </form>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:if>
                                    </c:otherwise>
                                </c:choose>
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