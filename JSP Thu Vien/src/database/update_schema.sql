-- 1. Tắt kiểm tra foreign key để có thể thêm mới
SET FOREIGN_KEY_CHECKS=0;

-- 2. Thêm foreign key mới cho cột user_id với tên mới
ALTER TABLE `borrows` ADD CONSTRAINT `fk_borrows_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

-- 3. Bật lại kiểm tra foreign key
SET FOREIGN_KEY_CHECKS=1;

-- 3. Thêm cột available_quantity nếu chưa có (dùng cách an toàn hơn)
SET @dbname = 'library_db';
SET @tablename = 'books';
SET @columnname = 'available_quantity';
SET @preparedStatement = (SELECT IF(
  (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE
      (TABLE_SCHEMA = @dbname)
      AND (TABLE_NAME = @tablename)
      AND (COLUMN_NAME = @columnname)
  ) > 0,
  "SELECT 1",
  CONCAT("ALTER TABLE ", @tablename, " ADD COLUMN ", @columnname, " INT DEFAULT 0")
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- 4. Thêm cột due_date vào bảng borrows (dùng cách an toàn hơn)
SET @tablename = 'borrows';
SET @columnname = 'due_date';
SET @preparedStatement = (SELECT IF(
  (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE
      (TABLE_SCHEMA = @dbname)
      AND (TABLE_NAME = @tablename)
      AND (COLUMN_NAME = @columnname)
  ) > 0,
  "SELECT 1",
  CONCAT("ALTER TABLE ", @tablename, " ADD COLUMN ", @columnname, " DATE")
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- 5. Cập nhật due_date cho các bản ghi hiện tại
UPDATE `borrows` SET `due_date` = DATE_ADD(`borrow_date`, INTERVAL 14 DAY) WHERE `due_date` IS NULL;

-- 6. Cập nhật trạng thái từ tiếng Việt sang ENUM tiếng Anh
UPDATE `borrows` SET `status` = 'BORROWING' WHERE `status` = 'Đang mượn';
UPDATE `borrows` SET `status` = 'RETURNED' WHERE `status` = 'Đã trả';

-- 7. Sửa cột status thành ENUM
ALTER TABLE `borrows` MODIFY COLUMN `status` ENUM('BORROWING', 'RETURNED') NOT NULL;