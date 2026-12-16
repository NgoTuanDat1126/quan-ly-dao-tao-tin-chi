# Rà soát tĩnh SQL – đợt 1

**Ngày rà soát:** 16/12/2026  
**Phạm vi:** đọc mã nguồn trên nhánh mặc định; chưa thực thi SQL trên SQL Server.  
**Trạng thái:** rà soát tĩnh; các điểm cần quyết định/kiểm thử được giữ mở.

## 1. Kết quả kiểm kê repository

- Đã tìm các đường dẫn `pom.xml`, `build.gradle`, `nbproject`, `src/main/java`, `DBConnection`, `TestConnection`, `MainFrame`: không có dự án Java/NetBeans trong repository hiện tại.
- Các script SQL chính đang có: schema 19 bảng, seed, 4 views, 2 functions, 4 procedures, 3 triggers, 7 indexes, 5 database roles, 22 truy vấn và 23 smoke assertions.
- Việc không tìm thấy mã Java trên GitHub không chứng minh máy người dùng không có dự án NetBeans cục bộ.

## 2. Các điểm cần xử lý trước khi gọi là hoàn thiện

### R1 – Ranh giới tin cậy của ứng dụng Swing/JDBC (ưu tiên cao)

Các procedure `sp_DangKyTinChi` và `sp_HuyDangKyTinChi` nhận `@MaTaiKhoan` từ tham số. `sp_LapHoaDonHocPhi` nhận `@MaSinhVien` và `@MaTaiKhoanLap`; hiện chỉ kiểm tra tài khoản lập tồn tại và đang hoạt động, chưa xác thực vai trò nghiệp vụ của tài khoản lập. Role `role_ung_dung` được cấp quyền EXECUTE cả bốn procedure.

Nếu ứng dụng Swing kết nối SQL Server trực tiếp bằng một tài khoản dùng chung, người dùng cuối có thể gọi procedure ngoài giao diện và tự thay tham số ID. Vì vậy, kiểm tra BCrypt/phân quyền chỉ ở mã giao diện không tạo được ranh giới bảo mật đáng tin cậy trước người dùng có thể sửa/chạy lại client.

**Hành động:** trước khi triển khai phân quyền thật, cần chốt mô hình triển khai:
- Có tầng dịch vụ trung gian đáng tin cậy giữ thông tin đăng nhập SQL; hoặc
- Mỗi người dùng có principal SQL riêng và quyền được giới hạn ở database; hoặc
- Chấp nhận đây là mô hình demo lớp học, ghi rõ giới hạn bảo mật và không dùng dữ liệu thật.

Không tự sửa quyền/procedure trước khi chốt vì lựa chọn này ảnh hưởng kiến trúc ứng dụng và cách triển khai.

### R2 – Danh tính người lập hóa đơn chưa được ràng buộc ở database (ưu tiên cao)

`sp_LapHoaDonHocPhi` kiểm tra `@MaTaiKhoanLap` tồn tại và hoạt động, nhưng không kiểm tra vai trò. Bảng `TaiKhoan` hiện có các vai trò `QUAN_TRI`, `SINH_VIEN`, `GIANG_VIEN`; chưa có vai trò riêng cho cán bộ đào tạo.

**Hành động:** xác nhận vai trò nào được phép lập hóa đơn (ví dụ QUAN_TRI hay cần bổ sung vai trò cán bộ đào tạo). Không tự gán vì đây là quy tắc nghiệp vụ.

### R3 – Phạm vi audit hiện chưa bao phủ thanh toán (ưu tiên trung bình)

Trigger audit hiện ghi INSERT/UPDATE/DELETE của `DangKyTinChi` vào SQL Server Audit. Trigger thanh toán kiểm tra thanh toán đủ một lần và khóa sửa/xóa, nhưng không ghi sự kiện thanh toán theo cùng cơ chế audit.

**Hành động:** xác nhận yêu cầu audit có cần ghi cả thanh toán/lập hóa đơn hay chỉ lịch sử đăng ký và điểm. Nếu cần, bổ sung sự kiện audit mà không thêm bảng thứ 20.

### R4 – Nội dung audit có giới hạn độ dài (ưu tiên trung bình)

Trigger đăng ký ghép payload JSON nhiều dòng vào `NVARCHAR(4000)` rồi dùng `LEFT(..., 4000)`. Một thao tác DML nhiều dòng có thể bị cắt payload; sự kiện audit vẫn có thể được ghi nhưng không đảm bảo đủ chi tiết tất cả dòng.

**Hành động:** kiểm thử DML nhiều dòng và cân nhắc ghi theo từng dòng/sự kiện hoặc thiết kế payload gọn hơn, sau khi xác nhận yêu cầu audit.

### R5 – Quyền đọc theo từng người dùng chưa được thể hiện trong database (ưu tiên cao khi dùng dữ liệu thật)

`role_sinh_vien` hiện chỉ được SELECT view tổng quan lớp tín chỉ; `role_giang_vien` cũng chỉ có view tổng quan. Chưa có view/procedure giới hạn theo đúng sinh viên/giảng viên đang đăng nhập để xem đăng ký, kết quả, hóa đơn hoặc danh sách lớp được phân công.

**Hành động:** cần cơ chế nhận diện người dùng đáng tin cậy trước khi cấp các quyền đọc cá nhân. Không cấp view toàn bộ danh sách đăng ký/chi tiết hóa đơn cho mọi sinh viên.

## 3. Điều đã kiểm tra và điều chưa thể kết luận

- Đã đọc procedure đăng ký/hủy, lập hóa đơn/thanh toán, trigger, audit setup, views, functions, role grants, schema, seed và cấu trúc repository.
- Chưa chạy parser/SQL Server; chưa xác nhận script compile hoặc runtime.
- Chưa xác minh SQL Server Audit ghi file, rollback, giao dịch đồng thời, quyền theo principal hoặc execution plan.
- Không đánh dấu các hạng mục trên là lỗi runtime; đây là rủi ro/điểm thiếu được phát hiện bằng đọc mã nguồn.

## 4. Bước tiếp theo

1. Chốt ranh giới tin cậy cho Java Swing/JDBC và vai trò được phép lập hóa đơn.
2. Khi có quyền truy cập dự án NetBeans thực tế, kiểm kê mã Java trước khi thiết kế tích hợp.
3. Chạy SQL trên database thử nghiệm theo `database/README.md`, lưu lỗi/kết quả và chỉ sửa sau khi có bằng chứng.
4. Sau khi quyết định nghiệp vụ được duyệt, cập nhật script và kiểm thử lại; giữ nguyên ERD 19 bảng trừ khi người dùng duyệt thay đổi.
