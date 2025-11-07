package model;

public class User {
    private int id;
    private String email;
    private String username;
    private String role;
    private String status = "active"; // active or banned
    private int borrowedBooksCount = 0;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int getBorrowedBooksCount() { return borrowedBooksCount; }
    public void setBorrowedBooksCount(int borrowedBooksCount) { this.borrowedBooksCount = borrowedBooksCount; }
}
