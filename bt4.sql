/*
1. HƯỚNG TIẾP CẬN 1 (BAD PRACTICE - LỌC TRỄ)

Ý tưởng:
- Không dùng WHERE để lọc dữ liệu
- Gom TẤT CẢ đơn hàng (kể cả CANCELLED / FAILED)
- Sau đó dùng HAVING để kiểm tra điều kiện

Vấn đề:
- GROUP BY phải xử lý toàn bộ dữ liệu rác
- Tốn CPU + RAM + I/O rất lớn
*/

SELECT
    hotel_id,
    COUNT(*) AS total_orders,
    AVG(total_price) AS avg_price
FROM Bookings
GROUP BY hotel_id
HAVING
    SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) >= 50
    AND AVG(total_price) > 3000000;


/*
2. HƯỚNG TIẾP CẬN 2 (BEST PRACTICE - LỌC SỚM)

Ý tưởng:
- Loại bỏ dữ liệu không hợp lệ ngay từ đầu bằng WHERE
- Chỉ giữ đơn COMPLETED
- Sau đó mới GROUP BY và tính toán

Ưu điểm:
- Giảm số dòng dữ liệu trước khi aggregate
- Tối ưu CPU + RAM + tốc độ query
*/

SELECT
    hotel_id
FROM Bookings
WHERE status = 'COMPLETED'
GROUP BY hotel_id
HAVING
    COUNT(*) >= 50
    AND AVG(total_price) > 3000000;

/*
3. SO SÁNH HIỆU NĂNG (TRADE-OFF)
CÁCH 1 (BAD):
- GROUP BY trên toàn bộ dữ liệu (kể cả rác)
- CPU phải xử lý nhiều dòng không cần thiết
- RAM tăng do giữ nhiều group trung gian
- I/O cao (scan full table)

=> Chậm, dễ nghẽn hệ thống khi dữ liệu lớn

CÁCH 2 (GOOD):
- WHERE loại bỏ dữ liệu ngay từ đầu
- Giảm kích thước dataset trước khi GROUP BY
- CPU chỉ xử lý dữ liệu cần thiết
- RAM nhẹ hơn nhiều

=> Tối ưu cho hệ thống lớn (scalable)

KẾT LUẬN:
WHERE = giảm tải sớm (best practice)
HAVING = chỉ dùng để lọc sau aggregation
*/