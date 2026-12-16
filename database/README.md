# Database scripts

## Thứ tự triển khai trên database thử nghiệm

**Trước khi chạy:** backup database hiện tại. Các script mới chưa được xác minh thực thi trên instance SQL Server của bạn.

1. `quan-ly-dao-tao-tin-chi.sql` — tạo database và 19 bảng. Chỉ chạy lần đầu trên database đích trống; không chạy lại trên database đã có các bảng này.
2. `du-lieu-mau.sql` — thêm dữ liệu minh họa. Script có kiểm tra mã tồn tại để hạn chế chèn trùng.
3. `security/02-sql-server-audit-setup.sql` — cấu hình server/database audit. Trước khi chạy, tạo thư mục audit trên máy chủ và sửa biến `@AuditFilePath` thành đường dẫn mà tài khoản dịch vụ SQL Server có quyền ghi.
4. `programmability/01-views.sql` — 4 view, trong đó có view danh sách sinh viên đã loại bỏ trường thông tin liên lạc cá nhân.
5. `programmability/02-functions.sql` — 2 hàm tính tín chỉ đăng ký và học phí dự kiến.
6. `programmability/05-triggers.sql` — 3 trigger: audit đăng ký, khóa/sync thanh toán và kiểm tra/đồng bộ chi tiết hóa đơn. Trigger audit yêu cầu bước 3 đã bật `USER_DEFINED_AUDIT_GROUP`.
7. `programmability/03-procedures-dang-ky-hoc-phi.sql` — đăng ký/hủy đăng ký có transaction và khóa đồng bộ.
8. `programmability/04-procedures-hoa-don-thanh-toan.sql` — lập hóa đơn snapshot và thanh toán đủ một lần; trigger ở bước 6 tự chuyển trạng thái hóa đơn sau thanh toán.
9. `programmability/06-indexes.sql` — 7 chỉ mục phục vụ các mẫu truy vấn đã xác định.
10. `security/01-roles-permissions.sql` — tạo 5 database roles và cấp quyền tối thiểu. Chưa tự tạo database users hoặc gán thành viên; cần xác định principal thật.
11. `diagnostics/01-kiem-tra-toan-ven-du-lieu.sql` — truy vấn chẩn đoán chỉ đọc.
12. `queries/01-truy-van-nghiep-vu.sql` — 22 truy vấn nghiệp vụ minh họa. Các biến ID mẫu cần đổi sang ID đang có.
13. `tests/01-kiem-tra-cau-truc-va-toan-ven.sql` — 23 smoke assertions về cấu trúc và tính toàn vẹn; chỉ ghi vào bảng tạm, không sửa dữ liệu nghiệp vụ.

### Script cần kiểm tra riêng

- `cap-nhat-nhom-hoc-phan.sql` là script cập nhật dữ liệu/cấu trúc theo một thay đổi trước đây. Không đưa vào thứ tự chạy mặc định; đọc nội dung và backup trước khi quyết định chạy trên database đã có dữ liệu.

## Các quy tắc an toàn

- Thực hiện lần đầu trên database thử nghiệm, không chạy trực tiếp trên dữ liệu thật.
- Seed hiện tại là dữ liệu giả lập phục vụ demo, không phải dữ liệu của nhà trường.
- Các truy vấn trong `diagnostics/` chỉ đọc; kết quả bất thường cần được kiểm tra, không tự động sửa.
- Không commit mật khẩu, token, chuỗi kết nối có bí mật hoặc dữ liệu cá nhân nhạy cảm.
- Không chạy DDL tạo bảng lần thứ hai trên database đã tồn tại.
- SQL Audit cần đường dẫn file hợp lệ và quyền ghi của tài khoản dịch vụ SQL Server. `sp_audit_write` chỉ ghi sự kiện vào audit log khi `USER_DEFINED_AUDIT_GROUP` đã được bật. Xem [Microsoft Learn – sp_audit_write](https://learn.microsoft.com/sql/relational-databases/system-stored-procedures/sp-audit-write-transact-sql).

## Trạng thái thực hiện

| Hạng mục | Mức độ |
|---|---|
| Schema 19 bảng và seed nhỏ | Người dùng đã xác nhận chạy thành công ở phiên làm việc trước |
| Views (4), functions (2), procedures (4), triggers (3), indexes (7), roles (5) | Đã viết và lưu; chưa có bằng chứng chạy trên SQL Server ở phiên hiện tại |
| 22 truy vấn nghiệp vụ | Đã viết; chưa chạy đối chiếu kết quả |
| SQL smoke assertions (23 checks) | Đã viết; chưa chạy đối chiếu kết quả | `tests/01-kiem-tra-cau-truc-va-toan-ven.sql`; không thay thế 15 automated tests Java/Testcontainers |
| Diagnostics | Đã viết; chưa chạy đối chiếu kết quả |
| Concurrency, dữ liệu lớn, hiệu năng, backup/restore | Chưa thực hiện kiểm chứng |

## Các giới hạn đã biết

- Procedure đăng ký chưa kiểm tra học phần tiên quyết vì ngưỡng điểm đạt chưa được xác định.
- Hóa đơn tổng tiền 0 bị từ chối bởi logic hiện tại và CHECK thanh toán; chính sách miễn phí/miễn giảm cần được xác nhận.
- Role `role_ung_dung` dành cho principal ứng dụng đáng tin cậy; ứng dụng phải xác thực BCrypt và kiểm tra quyền người dùng. Không cấp thông tin đăng nhập SQL của ứng dụng cho sinh viên/giảng viên để tự kết nối trực tiếp.
- Danh sách lớp của giảng viên và đăng ký/hóa đơn riêng của sinh viên cần view/procedure lọc theo danh tính người dùng trước khi cấp quyền đọc trực tiếp.
- Trigger audit ghi vào SQL Server Audit file, không thêm bảng nghiệp vụ thứ 20.
- Việc thêm trigger audit không thay thế kiểm thử thực tế về quyền tạo audit, đường dẫn file, sự kiện ghi và khôi phục log.


## Cảnh báo trước khi dùng
- Tất cả script mới trong programmability, security, queries và diagnostics mới chỉ được lưu và rà soát tĩnh; chưa có kết quả chạy trên SQL Server ở đợt này.
- Trigger bảo vệ hóa đơn không thay thế kiểm thử transaction/concurrency. Trigger audit chưa tạo vì thiết kế 19 bảng hiện không có bảng nhật ký; cần duyệt riêng việc thêm bảng audit hoặc chọn phương án audit khác.
- Role `role_QuanTriHeThong` là role đặc quyền, không gán cho tài khoản ứng dụng thường. Role giảng viên/sinh viên hiện chỉ có quyền đọc view tổng quan lớp; chưa cấp quyền xem danh sách sinh viên/điểm toàn trường do chưa có cơ chế lọc theo danh tính.
- Các procedure đăng ký/hủy/lập hóa đơn hiện nhận ID tài khoản qua tham số. Không cấp EXECUTE cho người dùng cuối trước khi bổ sung xác thực danh tính tin cậy ở tầng ứng dụng/SQL session.
- Các index bổ sung cần so sánh execution plan và chi phí ghi dữ liệu trước khi áp dụng trên môi trường thật.
