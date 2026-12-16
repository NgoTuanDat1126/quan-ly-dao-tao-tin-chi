# Database scripts

## Thứ tự chạy hiện tại

1. `quan-ly-dao-tao-tin-chi.sql` — tạo database và 19 bảng.
2. `cap-nhat-nhom-hoc-phan.sql` — chỉ chạy nếu cần cập nhật nhóm học phần theo đúng mục đích script; kiểm tra nội dung trước khi chạy trên database đã có dữ liệu.
3. `du-lieu-mau.sql` — seed dữ liệu minh họa, chạy sau khi schema sẵn sàng.
4. `diagnostics/01-kiem-tra-toan-ven-du-lieu.sql` — các truy vấn kiểm tra chỉ đọc.

## Quy tắc an toàn

- Sao lưu database trước mọi thay đổi cấu trúc hoặc dữ liệu.
- Chạy lần đầu trên database thử nghiệm, không chạy trực tiếp trên dữ liệu thật.
- Dữ liệu trong seed là dữ liệu giả lập phục vụ demo, không phải dữ liệu nhà trường.
- Script diagnostics không tự sửa dữ liệu. Các dòng kết quả trả về cần được phân tích trước khi xử lý.
- Không lưu mật khẩu, token, chuỗi kết nối có bí mật hoặc dữ liệu cá nhân nhạy cảm trong repository.

## Trạng thái

- Schema và seed nhỏ: người dùng đã xác nhận chạy thành công ở phiên làm việc trước.
- Diagnostics: đã viết và lưu; **chưa có bằng chứng chạy trên SQL Server trong đợt hiện tại**.
- Stored procedures, functions, views, triggers, security roles, migrations và dữ liệu lớn: đang chờ triển khai/kiểm thử.
