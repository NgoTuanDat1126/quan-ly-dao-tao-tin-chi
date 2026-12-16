# Ghi chú về trigger audit

**Phân loại:** GHI CHÚ NỘI BỘ  
**Trạng thái:** Đã chọn phương án giữ nguyên ERD 19 bảng; mã nguồn audit đã có, chờ chạy xác minh trên SQL Server.

## Quyết định kỹ thuật hiện tại

Không thêm bảng thứ 20 vào ERD đã duyệt. Trigger `dbo.trg_DangKyTinChi_Audit` trong `database/programmability/05-triggers.sql` gọi `sys.sp_audit_write` để ghi sự kiện vào SQL Server Audit file.

Trigger ghi nhận thao tác INSERT/UPDATE/DELETE trên `DangKyTinChi`, gồm ID bản ghi, ID sinh viên, ID lớp tín chỉ, trạng thái và điểm trước/sau; không ghi họ tên, email hoặc số điện thoại.

## Điều kiện để hoạt động

1. Tạo thư mục audit trên máy chủ SQL Server.
2. Cấp quyền ghi thư mục cho tài khoản dịch vụ SQL Server.
3. Sửa `@AuditFilePath` trong `database/security/02-sql-server-audit-setup.sql`.
4. Chạy script audit bằng tài khoản có quyền quản trị phù hợp.
5. Chạy trigger script sau khi cấu hình `USER_DEFINED_AUDIT_GROUP`.
6. Thực hiện một thao tác đăng ký thử và xác minh sự kiện trong audit file.

Nếu audit chưa được bật, trigger chủ động THROW để không ghi thay đổi đăng ký mà thiếu nhật ký.

## Giới hạn và cách trình bày

- Đây là DML trigger ghi sự kiện vào SQL Server Audit, không phải bảng nhật ký nghiệp vụ thứ 20.
- Không khẳng định đã audit thành công cho tới khi xác minh được sự kiện trong file `.sqlaudit`.
- Khi báo cáo, mô tả đây là giải pháp audit tích hợp SQL Server nhằm giữ nguyên mô hình 19 bảng; nêu rõ yêu cầu quyền và cấu hình máy chủ.
- Tham khảo: [Microsoft Learn – sp_audit_write](https://learn.microsoft.com/sql/relational-databases/system-stored-procedures/sp-audit-write-transact-sql).
