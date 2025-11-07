<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    // Kiểm tra session và quyền admin
    if (session == null || !"ADMIN".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/jsp/admin-login.jsp");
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
</head>
<body class="bg-light">
  <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
    <div class="container">
      <a class="navbar-brand" href="#"><i class="bi bi-book"></i> Thư viện - Trang Quản trị</a>
      <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
        <span class="navbar-toggler-icon"></span>
      </button>
      <div class="collapse navbar-collapse" id="navbarNav">
        <ul class="navbar-nav me-auto">
          <li class="nav-item">
            <a class="nav-link active" href="${pageContext.request.contextPath}/jsp/home.jsp">
              <i class="bi bi-house"></i> Dashboard
            </a>
          </li>
          <li class="nav-item">
            <a class="nav-link" href="${pageContext.request.contextPath}/book?action=list">
              <i class="bi bi-book"></i> Quản lý sách
            </a>
          </li>
          <li class="nav-item">
            <a class="nav-link" href="${pageContext.request.contextPath}/user?action=list">
              <i class="bi bi-people"></i> Quản lý người dùng
            </a>
          </li>
          <li class="nav-item">
            <a class="nav-link" href="#">
              <i class="bi bi-graph-up"></i> Thống kê
            </a>
          </li>
        </ul>
        <ul class="navbar-nav">
          <li class="nav-item dropdown">
            <a class="nav-link dropdown-toggle" href="#" id="adminDropdown" role="button" data-bs-toggle="dropdown">
              <i class="bi bi-person-circle"></i> <%= username %>
            </a>
            <ul class="dropdown-menu dropdown-menu-end">
              <li>
                <a class="dropdown-item" href="${pageContext.request.contextPath}/LogoutController">
                  <i class="bi bi-box-arrow-right"></i> Đăng xuất
                </a>
              </li>
            </ul>
          </li>
        </ul>
      </div>
    </div>
  </nav>

  <div class="container mt-4">
    <div class="row">
      <div class="col-md-8">
        <div class="card">
          <div class="card-body">
            <h5 class="card-title">Chào mừng Admin!</h5>
            <p class="card-text">Bạn có thể quản lý hệ thống thư viện với các chức năng:</p>
            <div class="row mt-4">
              <div class="col-md-6 mb-3">
                <a href="${pageContext.request.contextPath}/book?action=list" class="btn btn-outline-primary w-100">
                  <i class="bi bi-book h3"></i>
                  <br>Quản lý Sách
                </a>
              </div>
              <div class="col-md-6 mb-3">
                <a href="${pageContext.request.contextPath}/user?action=list" class="btn btn-outline-success w-100">
                  <i class="bi bi-people h3"></i>
                  <br>Quản lý Người dùng
                </a>
              </div>
              <div class="col-md-6 mb-3">
                <a href="#" class="btn btn-outline-info w-100">
                  <i class="bi bi-graph-up h3"></i>
                  <br>Thống kê
                </a>
              </div>
              <div class="col-md-6 mb-3">
                <a href="#" class="btn btn-outline-warning w-100">
                  <i class="bi bi-gear h3"></i>
                  <br>Cấu hình
                </a>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div class="col-md-4">
        <div class="card">
          <div class="card-body">
            <h5 class="card-title">Thông tin Admin</h5>
            <p><strong>Email:</strong> <%= email %></p>
            <p><strong>Vai trò:</strong> <%= role %></p>
          </div>
        </div>
      </div>
    </div>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
