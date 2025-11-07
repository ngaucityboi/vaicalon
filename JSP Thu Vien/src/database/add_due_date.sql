-- 1. Thêm cột due_date vào bảng borrows nếu chưa có
ALTER TABLE borrows ADD COLUMN due_date DATE;

-- 2. Cập nhật thông tin cho các bản ghi hiện có
UPDATE borrows SET due_date = DATE_ADD(borrow_date, INTERVAL 14 DAY);

-- 3. Sửa lại BorrowingDAO để chứa thêm thông tin due_date
CREATE OR REPLACE VIEW borrowing_details AS
SELECT 
    b.*,
    bk.title,
    bk.author,
    u.username,
    bk.available_quantity
FROM 
    borrows b
    JOIN books bk ON b.book_id = bk.id
    JOIN users u ON b.user_id = u.id;