package model;

public class Book {
    private int id;
    private String title;
    private String author;
    private String publisher;
    private int year;
    private String category;
    private double price;
    private int totalQuantity;
    private int availableQuantity;
    private int available; // 1: có sẵn, 0: hết sách
    
    public Book() {}
    
    public Book(int id, String title, String author, String publisher, int year, 
                String category, double price, int totalQuantity, int availableQuantity) {
        this.id = id;
        this.title = title;
        this.author = author;
        this.publisher = publisher;
        this.year = year;
        this.category = category;
        this.price = price;
        this.totalQuantity = totalQuantity;
        this.availableQuantity = availableQuantity;
        this.available = availableQuantity > 0 ? 1 : 0;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    
    public String getAuthor() { return author; }
    public void setAuthor(String author) { this.author = author; }
    
    public String getPublisher() { return publisher; }
    public void setPublisher(String publisher) { this.publisher = publisher; }
    
    public int getYear() { return year; }
    public void setYear(int year) { this.year = year; }
    
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    
    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }
    
    public int getTotalQuantity() { return totalQuantity; }
    public void setTotalQuantity(int totalQuantity) { 
        this.totalQuantity = totalQuantity;
    }
    
    public int getAvailableQuantity() { return availableQuantity; }
    public void setAvailableQuantity(int availableQuantity) { 
        this.availableQuantity = availableQuantity;
        this.available = availableQuantity > 0 ? 1 : 0;
    }
    
    public int getAvailable() { return available; }
    public void setAvailable(int available) { this.available = available; }
}