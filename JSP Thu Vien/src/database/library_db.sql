
-- Bảng admins
CREATE TABLE `admins` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng users
CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `status` enum('active','banned') NOT NULL DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng books
CREATE TABLE `books` (
  `id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `author` varchar(255) NOT NULL,
  `publisher` varchar(255) NOT NULL,
  `year` int NOT NULL,
  `category` varchar(100) NOT NULL,
  `available` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `price` decimal(10,2) NOT NULL DEFAULT '0.00',
  `total_quantity` int NOT NULL DEFAULT '0',
  `available_quantity` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bảng borrows
CREATE TABLE `borrows` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `book_id` int NOT NULL,
  `borrow_date` date NOT NULL,
  `return_date` date DEFAULT NULL,
  `status` enum('Đang mượn','Đã trả') NOT NULL DEFAULT 'Đang mượn',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `book_id` (`book_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `borrows_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `borrows_ibfk_2` FOREIGN KEY (`book_id`) REFERENCES `books` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Thêm admin mặc định
-- Password: 12345678 (đã hash)
INSERT INTO `admins` (`username`, `email`, `password`) VALUES
('admin', 'admin@library.com', '$2a$12$3UmB8PZrVnhZxr1D7FMRUuhkxkY0m8RoRnky7jqD5Iz1BWLD1Szsq');

-- Thêm user mẫu
-- Password: 12345678 (đã hash)
INSERT INTO `users` (`username`, `email`, `password`, `status`) VALUES
('user1', 'user1@gmail.com', '$2a$12$3UmB8PZrVnhZxr1D7FMRUuhkxkY0m8RoRnky7jqD5Iz1BWLD1Szsq', 'active');

-- Thêm sách mẫu
INSERT INTO `books` (`title`, `author`, `publisher`, `year`, `category`, `price`, `total_quantity`, `available_quantity`) VALUES
('Dế Mèn Phiêu Lưu Ký', 'Tô Hoài', 'NXB Kim Đồng', 2020, 'Văn học thiếu nhi', 75000.00, 10, 10),
('Số Đỏ', 'Vũ Trọng Phụng', 'NXB Văn Học', 2019, 'Văn học Việt Nam', 85000.00, 5, 5),
('Nhà Giả Kim', 'Paulo Coelho', 'NXB Văn Học', 2020, 'Văn học nước ngoài', 90000.00, 8, 8),
('Clean Code', 'Robert C. Martin', 'Pearson', 2008, 'Công nghệ thông tin', 450000.00, 3, 3),
('Sách Giáo Khoa Toán 12', 'Bộ Giáo Dục', 'NXB Giáo Dục', 2023, 'Giáo khoa', 25000.00, 20, 20);