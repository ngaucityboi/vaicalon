<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session == null || session.getAttribute("userEmail") == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    String username = (String) session.getAttribute("username");
    String email = (String) session.getAttribute("userEmail");
    String role = (String) session.getAttribute("userRole");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Trang chủ thư viện</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
<body class="bg-light">
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="#">📚 Thư viện</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item">
                        <a class="nav-link active" href="${pageContext.request.contextPath}/jsp/user-home.jsp">
                            <i class="bi bi-house"></i> Trang chủ
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/book?action=list">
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
                        Xin chào, <b><%= username %></b>
                    </span>
                    <a href="${pageContext.request.contextPath}/LogoutController" class="btn btn-outline-light btn-sm">
                        <i class="bi bi-box-arrow-right"></i> Đăng xuất
                    </a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container mt-5 text-center">
        <h2>🎉 Chào mừng bạn đến với Hệ thống Quản lý Thư viện</h2>
        <p>Email của bạn: <b><%= email %></b></p>
        <p>Vai trò: <b><%= role %></b></p>

        <hr>
        <div class="mt-4">
            <a href="${pageContext.request.contextPath}/book?action=userList" class="btn btn-primary">📚 Mượn sách</a>
            <a href="${pageContext.request.contextPath}/borrowings/user" class="btn btn-info">📖 Sách đã mượn</a>
            <a href="${pageContext.request.contextPath}/book?action=userAvailable" class="btn btn-secondary">🔍 Tìm sách có sẵn</a>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>