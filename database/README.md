# Database scripts

## Thứ tự chạy hiện tại

1. `quan-ly-dao-tao-tin-chi.sql` — tạo database và 19 bảng.
2. `cap-nhat-nhom-hoc-phan.sql` — chỉ chạy nếu cần cập nhật nhóm học phần theo đúng mục đích script; kiểm tra nội dung trước khi chạy trên database đã có dữ liệu.
3. `du-lieu-mau.sql` — seed dữ liệu minh họa, chạy sau khi schema sẵn sàng.
4. `programmability/02-functions.sql` — hai hàm tính tín chỉ đăng ký và học phí dự kiến.\n5. `programmability/01-views.sql` — ba view tổng quan lớp, danh sách đăng ký và chi tiết hóa đơn.\n6. `programmability/03-procedures-dang-ky-hoc-phi.sql` — đăng ký/hủy đăng ký có transaction và khóa đồng bộ.\n7. `programmability/04-procedures-hoa-don-thanh-toan.sql` — lập hóa đơn snapshot và thanh toán đủ một lần.\n8. `diagnostics/01-kiem-tra-toan-ven-du-lieu.sql` — các truy vấn kiểm tra chỉ đọc.

## Quy tắc an toàn

- Sao lưu database trước mọi thay đổi cấu trúc hoặc dữ liệu.
- Chạy lần đầu trên database thử nghiệm, không chạy trực tiếp trên dữ liệu thật.
- Dữ liệu trong seed là dữ liệu giả lập phục vụ demo, không phải dữ liệu nhà trường.
- Script diagnostics không tự sửa dữ liệu. Các dòng kết quả trả về cần được phân tích trước khi xử lý.
- Không lưu mật khẩu, token, chuỗi kết nối có bí mật hoặc dữ liệu cá nhân nhạy cảm trong repository.

## Trạng thái

- Schema và seed nhỏ: người dùng đã xác nhận chạy thành công ở phiên làm việc trước.
- Views (3), functions (2), procedures (4): đã có bản đầu; **chưa có bằng chứng chạy trên SQL Server trong đợt hiện tại**. View phân quyền, triggers, indexes và database roles còn thiếu.\n- Diagnostics: đã viết và lưu; **chưa có bằng chứng chạy trên SQL Server trong đợt hiện tại**.\n- Procedure hiện chưa kiểm tra học phần tiên quyết vì chưa có ngưỡng điểm đạt được duyệt. Hóa đơn tổng tiền 0 bị từ chối do bảng ThanhToan hiện yêu cầu SoTien > 0; chính sách miễn phí cần xác nhận.
- Stored procedures, functions, views, triggers, security roles, migrations và dữ liệu lớn: đang chờ triển khai/kiểm thử.
