-- Drop các foreign key constraints cũ nếu tồn tại
ALTER TABLE `borrows` DROP FOREIGN KEY IF EXISTS `borrows_ibfk_1`;

-- Sửa lại foreign key để trỏ tới users
ALTER TABLE `borrows` 
    DROP COLUMN IF EXISTS `reader_id`,
    ADD COLUMN IF NOT EXISTS `user_id` INT NOT NULL AFTER `id`,
    ADD CONSTRAINT `borrows_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

-- Sửa cột availableQuantity thành available_quantity trong bảng books
ALTER TABLE books CHANGE COLUMN availableQuantity available_quantity INT;

-- Thêm cột due_date vào bảng borrows nếu chưa có
ALTER TABLE borrows ADD COLUMN IF NOT EXISTS due_date DATE;

-- Cập nhật due_date cho các bản ghi hiện tại (14 ngày sau ngày mượn)
UPDATE borrows SET due_date = DATE_ADD(borrow_date, INTERVAL 14 DAY) WHERE due_date IS NULL;

-- Cập nhật trạng thái từ tiếng Việt sang ENUM tiếng Anh
UPDATE borrows SET status = 'BORROWING' WHERE status = 'Đang mượn';
UPDATE borrows SET status = 'RETURNED' WHERE status = 'Đã trả';

-- Sửa cột status thành ENUM
ALTER TABLE borrows MODIFY COLUMN status ENUM('BORROWING', 'RETURNED') NOT NULL;