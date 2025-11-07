<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Thư viện sách</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        .book-card {
            height: 100%;
            transition: transform 0.2s;
        }
        .book-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
        }
        .category-badge {
            position: absolute;
            top: 10px;
            right: 10px;
        }
    </style>
</head>
<body>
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
                                <a class="nav-link" href="${pageContext.request.contextPath}/book?action=list"><i class="bi bi-book"></i> Quản lý sách</a>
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
                                <a class="nav-link active" href="${pageContext.request.contextPath}/book?action=userLibrary"><i class="bi bi-journal-richtext"></i> Thư viện</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="${pageContext.request.contextPath}/book?action=userBorrow"><i class="bi bi-journal-plus"></i> Mượn sách</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="${pageContext.request.contextPath}/borrowings/user"><i class="bi bi-journal-check"></i> Sách đã mượn</a>
                            </li>
                        </c:otherwise>
                    </c:choose>
                </ul>
                <div class="navbar-text">
                    Xin chào, ${sessionScope.username}
                    <a href="${pageContext.request.contextPath}/LogoutController" class="btn btn-outline-light ms-3"><i class="bi bi-box-arrow-right"></i> Đăng xuất</a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <!-- Thanh tìm kiếm và lọc -->
        <div class="row mb-4">
            <div class="col-md-8">
                <form action="${pageContext.request.contextPath}/book" method="get" class="d-flex">
                    <input type="hidden" name="action" value="userLibrary">
                    <input type="text" name="keyword" class="form-control me-2" placeholder="Tìm kiếm sách..." value="${param.keyword}">
                    <button type="submit" class="btn btn-primary">
                        <i class="bi bi-search"></i> Tìm kiếm
                    </button>
                </form>
            </div>
            <div class="col-md-4">
                <select class="form-select" id="categoryFilter" onchange="filterByCategory(this.value)">
                    <option value="">Tất cả thể loại</option>
                    <c:forEach var="category" items="${categories}">
                        <option value="${category}">${category}</option>
                    </c:forEach>
                </select>
            </div>
        </div>

        <!-- Thông báo -->
        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                ${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                <c:remove var="message" scope="session" />
            </div>
        </c:if>

        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                ${sessionScope.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                <c:remove var="error" scope="session" />
            </div>
        </c:if>

        <!-- Danh sách sách -->
        <div class="row row-cols-1 row-cols-md-4 g-4">
            <c:forEach var="book" items="${books}">
                <div class="col book-item" data-category="${book.category}">
                    <div class="card book-card">
                        <div class="category-badge">
                            <span class="badge bg-primary">${book.category}</span>
                        </div>
                        <div class="card-body">
                            <h5 class="card-title">${book.title}</h5>
                            <p class="card-text">
                                <strong>Tác giả:</strong> ${book.author}<br>
                                <strong>Nhà xuất bản:</strong> ${book.publisher}<br>
                                <strong>Năm xuất bản:</strong> ${book.year}<br>
                                <strong>Số lượng còn:</strong> 
                                <c:choose>
                                    <c:when test="${book.availableQuantity > 0}">
                                        <span class="text-success">${book.availableQuantity}</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="text-danger">Hết sách</span>
                                    </c:otherwise>
                                </c:choose>
                            </p>
                            <p class="card-text">
                                <strong>Giá:</strong> 
                                <span class="text-primary fw-bold">
                                    <fmt:formatNumber value="${book.price}" type="currency" currencySymbol="đ" maxFractionDigits="0"/>
                                </span>
                            </p>
                            <div class="d-grid gap-2">
                                <c:if test="${book.availableQuantity > 0}">
                                    <a href="${pageContext.request.contextPath}/book?action=userBorrow" class="btn btn-primary">
                                        <i class="bi bi-journal-plus"></i> Mượn sách
                                    </a>
                                </c:if>
                                <button type="button" class="btn btn-outline-info" data-bs-toggle="modal" data-bs-target="#bookDetails${book.id}">
                                    <i class="bi bi-info-circle"></i> Chi tiết
                                </button>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Modal chi tiết sách -->
                <div class="modal fade" id="bookDetails${book.id}" tabindex="-1">
                    <div class="modal-dialog">
                        <div class="modal-content">
                            <div class="modal-header">
                                <h5 class="modal-title">Chi tiết sách</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <h4>${book.title}</h4>
                                <hr>
                                <p><strong>Tác giả:</strong> ${book.author}</p>
                                <p><strong>Nhà xuất bản:</strong> ${book.publisher}</p>
                                <p><strong>Thể loại:</strong> ${book.category}</p>
                                <p><strong>Năm xuất bản:</strong> ${book.year}</p>
                                <p><strong>Giá:</strong> 
                                    <fmt:formatNumber value="${book.price}" type="currency" currencySymbol="đ" maxFractionDigits="0"/>
                                </p>
                                <p><strong>Tình trạng:</strong> 
                                    <c:choose>
                                        <c:when test="${book.availableQuantity > 0}">
                                            <span class="badge bg-success">Còn ${book.availableQuantity} quyển</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-danger">Hết sách</span>
                                        </c:otherwise>
                                    </c:choose>
                                </p>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                                <c:if test="${book.availableQuantity > 0}">
                                    <a href="${pageContext.request.contextPath}/book?action=userBorrow" class="btn btn-primary">
                                        <i class="bi bi-journal-plus"></i> Mượn sách
                                    </a>
                                </c:if>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function filterByCategory(category) {
            const books = document.querySelectorAll('.book-item');
            books.forEach(book => {
                if (!category || book.dataset.category === category) {
                    book.style.display = 'block';
                } else {
                    book.style.display = 'none';
                }
            });
        }
    </script>
</body>
</html>