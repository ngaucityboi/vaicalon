<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Hệ thống Quản lý Thư viện</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        .login-option {
            transition: transform 0.2s;
        }
        .login-option:hover {
            transform: translateY(-5px);
        }
    </style>
</head>
<body class="bg-light">
    <div class="container vh-100 d-flex flex-column justify-content-center align-items-center">
        <h1 class="mb-5 text-center">Hệ thống Quản lý Thư viện</h1>
        
        <div class="row justify-content-center gap-4">
            <!-- Admin Login Option -->
            <div class="col-md-5 login-option">
                <div class="card shadow-sm">
                    <div class="card-body text-center p-4">
                        <i class="bi bi-shield-lock display-1 text-primary mb-3"></i>
                        <h3>Đăng nhập Admin</h3>
                        <p class="text-muted">Dành cho quản trị viên hệ thống</p>
                        <a href="${pageContext.request.contextPath}/jsp/admin-login.jsp" 
                           class="btn btn-primary">
                            <i class="bi bi-arrow-right-circle"></i> Truy cập
                        </a>
                    </div>
                </div>
            </div>

            <!-- User Login Option -->
            <div class="col-md-5 login-option">
                <div class="card shadow-sm">
                    <div class="card-body text-center p-4">
                        <i class="bi bi-person-circle display-1 text-success mb-3"></i>
                        <h3>Đăng nhập Người dùng</h3>
                        <p class="text-muted">Dành cho bạn đọc thư viện</p>
                        <a href="${pageContext.request.contextPath}/jsp/login.jsp" 
                           class="btn btn-success">
                            <i class="bi bi-arrow-right-circle"></i> Truy cập
                        </a>
                    </div>
                </div>
            </div>
        </div>

        <div class="mt-5 text-center">
            <p class="text-muted">
                <i class="bi bi-info-circle"></i> 
                Chưa có tài khoản? 
                <a href="${pageContext.request.contextPath}/jsp/register.jsp" class="text-decoration-none">Đăng ký ngay</a>
            </p>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
