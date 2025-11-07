<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${book != null ? "Sửa thông tin sách" : "Thêm sách mới"}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-5">
        <h1>${book != null ? "Sửa thông tin sách" : "Thêm sách mới"}</h1>
        
        <!-- Hiển thị thông báo lỗi nếu có -->
        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                ${errorMessage}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        
        <form method="post" action="book">
            <input type="hidden" name="action" value="${book != null ? 'update' : 'add'}">
            <c:if test="${book != null}">
                <input type="hidden" name="id" value="${book.id}">
            </c:if>
            
            <div class="mb-3">
                <label class="form-label">Tên sách:</label>
                <input type="text" name="title" class="form-control" required value="${book != null ? book.title : ''}">
            </div>
            
            <div class="mb-3">
                <label class="form-label">Tác giả:</label>
                <input type="text" name="author" class="form-control" required value="${book != null ? book.author : ''}">
            </div>
            
            <div class="mb-3">
                <label class="form-label">Nhà xuất bản:</label>
                <input type="text" name="publisher" class="form-control" required value="${book != null ? book.publisher : ''}">
            </div>
            
            <div class="mb-3">
                <label class="form-label">Thể loại:</label>
                <input type="text" name="category" class="form-control" required value="${book != null ? book.category : ''}">
            </div>
            
            <div class="mb-3">
                <label class="form-label">Năm xuất bản:</label>
                <input type="number" name="year" class="form-control" required min="1900" max="2025" value="${book != null ? book.year : '2023'}">
            </div>
            
            <div class="mb-3">
                <label class="form-label">Giá sách (VNĐ):</label>
                <div class="input-group">
                    <input type="number" name="price" class="form-control" required min="0" step="1000" 
                           value="${book != null ? book.price : '0'}" 
                           oninput="this.value = Math.abs(this.value)">
                    <span class="input-group-text">đ</span>
                </div>
                <div class="form-text" id="pricePreview"></div>
            </div>
            
            <script>
                // Hàm định dạng số tiền
                function formatCurrency(number) {
                    return new Intl.NumberFormat('vi-VN', {
                        style: 'currency',
                        currency: 'VND'
                    }).format(number);
                }
                
                // Cập nhật preview giá tiền khi nhập
                document.querySelector('input[name="price"]').addEventListener('input', function(e) {
                    const price = parseInt(this.value) || 0;
                    document.getElementById('pricePreview').textContent = 'Giá tiền: ' + formatCurrency(price);
                });
            </script>

            <div class="mb-3">
                <label class="form-label">Số lượng:</label>
                <input type="number" name="totalQuantity" class="form-control" required min="0" value="${book != null ? book.totalQuantity : '1'}">
            </div>
            
            <!-- Luôn thêm trường availableQuantity, nhưng chỉ hiển thị khi sửa -->
            <input type="hidden" name="availableQuantity" value="${book != null ? book.availableQuantity : '0'}" />
            
            <c:if test="${book != null}">
                <div class="mb-3">
                    <label class="form-label">Số lượng có sẵn:</label>
                    <input type="number" id="availableQuantityInput" class="form-control" required min="0" 
                           max="${book.totalQuantity}" value="${book.availableQuantity}"
                           onchange="updateAvailableQuantity(this.value)">
                </div>

                <div class="mb-3">
                    <label class="form-label">Tình trạng:</label>
                    <input type="text" id="statusDisplay" class="form-control" readonly 
                           value="${book.availableQuantity > 0 ? 'Có sẵn' : 'Hết sách'}">
                </div>
            </c:if>

            <script>
                function updateAvailableQuantity(value) {
                    // Cập nhật cả input ẩn và hiển thị trạng thái
                    document.querySelector('input[name="availableQuantity"]').value = value;
                    if (document.getElementById('statusDisplay')) {
                        document.getElementById('statusDisplay').value = value > 0 ? 'Có sẵn' : 'Hết sách';
                    }
                }

                // Khi thay đổi tổng số lượng
                document.querySelector('input[name="totalQuantity"]').addEventListener('change', function(e) {
                    const totalQuantity = parseInt(this.value) || 0;
                    const availableInput = document.getElementById('availableQuantityInput');
                    
                    if (availableInput) {
                        availableInput.max = totalQuantity;
                        const currentAvailable = parseInt(availableInput.value) || 0;
                        
                        if (currentAvailable > totalQuantity) {
                            availableInput.value = totalQuantity;
                            updateAvailableQuantity(totalQuantity);
                        }
                    } else {
                        // Nếu đang thêm mới, cập nhật giá trị ẩn
                        document.querySelector('input[name="availableQuantity"]').value = totalQuantity;
                    }
                });

                // Khởi tạo giá trị ban đầu cho preview giá
                if (document.querySelector('input[name="price"]')) {
                    const initialPrice = parseInt(document.querySelector('input[name="price"]').value) || 0;
                    document.getElementById('pricePreview').textContent = 'Giá tiền: ' + formatCurrency(initialPrice);
                }
            </script>
            
            <button type="submit" class="btn btn-primary">Lưu</button>
            <a href="book?action=list" class="btn btn-secondary">Hủy</a>
        </form>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>