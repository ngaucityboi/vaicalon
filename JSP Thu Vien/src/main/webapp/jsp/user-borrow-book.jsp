<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Mượn sách - Thư viện</title>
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
                        <a class="nav-link" href="${pageContext.request.contextPath}/jsp/user-home.jsp">Trang chủ</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active" href="${pageContext.request.contextPath}/book?action=userBorrow">Mượn sách</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/borrowings/user">Sách đã mượn</a>
                    </li>
                </ul>
                <div class="navbar-text">
                    Xin chào, ${sessionScope.username}
                    <a href="${pageContext.request.contextPath}/LogoutController" class="btn btn-outline-light ms-3">Đăng xuất</a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="row">
            <!-- Thanh tìm kiếm -->
            <div class="col-md-12 mb-4">
                <form action="${pageContext.request.contextPath}/book" method="get" class="d-flex">
                    <input type="hidden" name="action" value="userSearch">
                    <input type="text" name="keyword" class="form-control me-2" placeholder="Tìm kiếm sách..." value="${param.keyword}">
                    <button type="submit" class="btn btn-primary">
                        <i class="bi bi-search"></i> Tìm kiếm
                    </button>
                </form>
            </div>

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
            <div class="col-md-12">
                <div class="row row-cols-1 row-cols-md-3 g-4">
                    <c:forEach var="book" items="${books}">
                        <div class="col">
                            <div class="card h-100">
                                <div class="card-body">
                                    <h5 class="card-title">${book.title}</h5>
                                    <p class="card-text">
                                        <strong>Tác giả:</strong> ${book.author}<br>
                                        <strong>Nhà xuất bản:</strong> ${book.publisher}<br>
                                        <strong>Số lượng còn:</strong> ${book.availableQuantity}<br>
                                        <strong>Giá:</strong> <fmt:formatNumber value="${book.price}" type="currency" currencySymbol="đ" maxFractionDigits="0"/>
                                    </p>
                                    <c:if test="${book.availableQuantity > 0}">
                                        <button type="button" class="btn btn-primary w-100" 
                                                data-bs-toggle="modal" data-bs-target="#borrowModal${book.id}">
                                            <i class="bi bi-journal-plus"></i> Mượn sách
                                        </button>
                                    </c:if>
                                </div>
                            </div>
                        </div>

                        <!-- Modal xác nhận mượn sách -->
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
                                            <li>Giá: <fmt:formatNumber value="${book.price}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></li>
                                        </ul>
                                        <div class="alert alert-info">
                                            <i class="bi bi-info-circle"></i> Lưu ý:
                                            <ul class="mb-0">
                                                <li>Không thể mượn cùng một quyển sách 2 lần</li>
                                                <li>Vui lòng trả sách đúng hạn</li>
                                            </ul>
                                        </div>
                                    </div>
                                    <div class="modal-footer">
                                        <form action="${pageContext.request.contextPath}/borrowings/borrow" method="post">
                                            <input type="hidden" name="bookId" value="${book.id}">
                                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                                            <button type="submit" class="btn btn-success">
                                                <i class="bi bi-check-circle"></i> Xác nhận mượn
                                            </button>
                                        </form>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>