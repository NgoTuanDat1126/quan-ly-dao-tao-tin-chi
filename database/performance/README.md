# Đo hiệu năng truy vấn trước và sau khi tạo chỉ mục

**Trạng thái:** KỊCH BẢN ĐO ĐÃ SOẠN – CHƯA THỰC THI. Không có số liệu hiệu năng nào được giả định.

## Mục tiêu

Tạo quy trình đo lặp lại cho ba truy vấn đại diện:
- Q06: thống kê và xếp hạng sĩ số lớp tín chỉ.
- Q09: tổng tín chỉ đăng ký theo sinh viên trong học kỳ.
- Q11: danh sách hóa đơn chưa thanh toán.

Kịch bản nằm tại [01-benchmark-truoc-sau-index.sql](01-benchmark-truoc-sau-index.sql).

## Quy trình đo đúng

1. Tạo bản sao database thử nghiệm và nạp cùng một bộ dữ liệu cố định. Không đo trên dữ liệu production.
2. Chạy trên bản sao **chưa áp dụng** `06-indexes.sql`; bật Actual Execution Plan (Ctrl+M) và lưu kết quả `STATISTICS IO/TIME`.
3. Áp dụng `06-indexes.sql` trên chính bản sao đó.
4. Chạy lại đúng script, cùng tham số, cùng trạng thái cache có kiểm soát và cùng cấu hình máy; lưu Actual Execution Plan và IO/TIME.
5. Lặp mỗi truy vấn nhiều lần, tách lần chạy làm nóng cache khỏi các lần đo; so sánh logical reads, CPU time, elapsed time và plan.
6. Ghi nhận số dòng dữ liệu ở các bảng liên quan, phiên bản SQL Server, cấu hình máy và ngày đo.

## Quy tắc báo cáo

- Không kết luận truy vấn nhanh hơn chỉ dựa trên elapsed time của một lần chạy.
- Không so sánh hai database có số dòng hoặc phân bố dữ liệu khác nhau.
- Nếu execution plan không thay đổi hoặc logical reads tăng, ghi đúng kết quả; không ép kết luận chỉ mục có lợi.
- Giữ nguyên kết quả thô/ảnh chụp kế hoạch thực thi làm phụ lục.
- Kịch bản này không tự xóa hoặc tắt chỉ mục; việc tạo bản sao baseline là bước triển khai có chủ đích.

## Bảng ghi kết quả

| Truy vấn | Giai đoạn | Logical reads | CPU time (ms) | Elapsed time (ms) | Plan/ghi chú |
|---|---|---:|---:|---:|---|
| Q06 | Trước index | Chưa đo | Chưa đo | Chưa đo | Chờ SSMS |
| Q06 | Sau index | Chưa đo | Chưa đo | Chưa đo | Chờ SSMS |
| Q09 | Trước index | Chưa đo | Chưa đo | Chưa đo | Chờ SSMS |
| Q09 | Sau index | Chưa đo | Chưa đo | Chưa đo | Chờ SSMS |
| Q11 | Trước index | Chưa đo | Chưa đo | Chưa đo | Chờ SSMS |
| Q11 | Sau index | Chưa đo | Chưa đo | Chưa đo | Chờ SSMS |
