<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Xác nhận mượn sách</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
</head>
<body class="bg-light">
    <div class="container mt-5">
        <div class="row justify-content-center">
            <div class="col-md-6">
                <div class="card shadow">
                    <div class="card-header bg-primary text-white">
                        <h5 class="mb-0"><i class="bi bi-journal-plus"></i> Xác nhận mượn sách</h5>
                    </div>
                    <div class="card-body">
                        <c:if test="${not empty book}">
                            <h6>Thông tin sách:</h6>
                            <ul class="list-group list-group-flush mb-4">
                                <li class="list-group-item">
                                    <strong>Tên sách:</strong> ${book.title}
                                </li>
                                <li class="list-group-item">
                                    <strong>Tác giả:</strong> ${book.author}
                                </li>
                                <li class="list-group-item">
                                    <strong>Nhà xuất bản:</strong> ${book.publisher}
                                </li>
                                <li class="list-group-item">
                                    <strong>Số lượng còn:</strong> ${book.availableQuantity}
                                </li>
                            </ul>

                            <form action="${pageContext.request.contextPath}/borrowings/borrow" method="post">
                                <input type="hidden" name="bookId" value="${book.id}">
                                
                                <div class="d-grid gap-2">
                                    <button type="submit" class="btn btn-success">
                                        <i class="bi bi-check-circle"></i> Xác nhận mượn sách
                                    </button>
                                    <a href="${pageContext.request.contextPath}/book?action=userList" class="btn btn-secondary">
                                        <i class="bi bi-x-circle"></i> Hủy
                                    </a>
                                </div>
                            </form>
                        </c:if>
                        
                        <c:if test="${empty book}">
                            <div class="alert alert-danger" role="alert">
                                <i class="bi bi-exclamation-triangle"></i> 
                                Không tìm thấy thông tin sách hoặc sách đã hết.
                            </div>
                            <div class="d-grid">
                                <a href="${pageContext.request.contextPath}/book?action=userList" class="btn btn-secondary">
                                    <i class="bi bi-arrow-left"></i> Quay lại danh sách sách
                                </a>
                            </div>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>