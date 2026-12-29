# Database scripts

**Mục tiêu:** hướng dẫn chạy và kiểm tra SQL theo thứ tự. Tất cả script mới cần chạy trên database thử nghiệm trước; kết quả đã xác minh ngày 28/12/2026 được ghi tại [tiến độ](../docs/00-tien-do-do-an.md) và [bảng kết quả kiểm thử](../docs/bao-cao/ket-qua-kiem-thu-sql-2026-12-28.md).

## 1. Thứ tự triển khai

**Dựng sạch mới:** ưu tiên [Flyway V1–V12](migrations/README.md) và script QA tương ứng đã kiểm chứng dựng sạch và chạy lại ngày 30/12. Thứ tự thủ công bên dưới chỉ giữ làm tài liệu lịch sử/tham khảo; không replay toàn bộ vào DB đã có dữ liệu.

1. `quan-ly-dao-tao-tin-chi.sql` — tạo database `QuanLyDaoTaoTinChi` và 19 bảng. Chỉ chạy lần đầu trên database đích trống; không chạy lại trên database đã có các bảng.
2. `du-lieu-mau.sql` — thêm dữ liệu giả lập minh họa. Không phải dữ liệu thực tế của nhà trường.
3. `du-lieu-benchmark-100k-10k.sql` — sinh bổ sung 100.000 sinh viên mẫu và 10.000 đăng ký tín chỉ benchmark (286 lớp, tối đa 35 SV/lớp). Chạy trên database thử nghiệm đã backup; script không xóa dữ liệu cũ và có truy vấn kiểm đếm cuối file. BẮT BUỘC ưu tiên chạy trước khi cài `programmability/05-triggers.sql`. Nếu trigger audit đã được cài, dừng và rà soát cấu hình audit/payload trước khi chạy; không tự ý disable trigger.
4. `security/02-sql-server-audit-setup.sql` — cấu hình SQL Server Audit. Trước khi chạy:
   - Tạo thư mục audit trên máy chủ SQL Server.
   - Sửa `@AuditFilePath` thành đường dẫn thật.
   - Cấp quyền ghi cho tài khoản dịch vụ SQL Server.
   - Chạy bằng tài khoản có quyền quản trị SQL Server phù hợp.
5. `programmability/01-views.sql` — tạo 4 view, gồm view thông tin sinh viên đã loại bỏ thông tin liên lạc cá nhân.
6. `programmability/02-functions.sql` — tạo 2 function tính tổng tín chỉ đăng ký và học phí dự kiến.
7. `programmability/03-procedures-dang-ky-hoc-phi.sql` — tạo procedure đăng ký/hủy đăng ký có transaction và khóa đồng bộ.
8. `programmability/04-procedures-hoa-don-thanh-toan.sql` — tạo procedure lập hóa đơn snapshot và thanh toán đủ một lần.
9. `programmability/05-triggers.sql` — tạo 3 trigger: audit đăng ký, khóa/sync thanh toán và kiểm tra/đồng bộ chi tiết hóa đơn. Trigger audit yêu cầu bước 4 đã bật `USER_DEFINED_AUDIT_GROUP`.
10. `programmability/06-indexes.sql` — tạo 7 nonclustered indexes ứng viên.
11. `security/01-roles-permissions.sql` — tạo 5 database roles và cấp quyền theo nguyên tắc tối thiểu. Script không tự tạo LOGIN/USER hoặc gán thành viên.
12. `diagnostics/01-kiem-tra-toan-ven-du-lieu.sql` — chạy các truy vấn chẩn đoán chỉ đọc.
13. `queries/01-truy-van-nghiep-vu.sql` — chạy 22 truy vấn minh họa. Thay các biến ID ví dụ bằng ID tồn tại trong database.
14. `tests/01-kiem-tra-cau-truc-va-toan-ven.sql` — chạy 23 smoke assertions. Script chỉ tạo bảng tạm trong session và đọc dữ liệu nghiệp vụ.

### Script cần kiểm tra riêng

`cap-nhat-nhom-hoc-phan.sql` là script cập nhật từ một thay đổi trước đây. Không đưa vào thứ tự chạy mặc định. Đọc kỹ nội dung, backup và xác định trạng thái dữ liệu trước khi quyết định chạy.

15. `performance/README.md` và `performance/01-benchmark-truoc-sau-index.sql` — chỉ dùng trên database thử nghiệm có cùng bộ dữ liệu; đo Q06, Q09, Q11 trước/sau index. Phải thu thập baseline trước khi áp dụng index; không có số liệu mẫu được điền sẵn.

## 2. Quy tắc an toàn

- Backup database trước mọi thay đổi cấu trúc hoặc dữ liệu.
- Chạy lần đầu trên database thử nghiệm; không chạy trực tiếp trên dữ liệu thật.
- Không chạy DDL tạo 19 bảng lần thứ hai trên database đã tồn tại.
- Seed dùng dữ liệu giả lập; theo yêu cầu K75, không dùng hồ sơ sinh viên thật trong đồ án. Việc nhập dữ liệu thật không thuộc phạm vi minh chứng/nộp hiện tại.
- Không đưa mật khẩu, token, chuỗi kết nối có bí mật hoặc dữ liệu cá nhân nhạy cảm lên GitHub.
- SQL Audit cần đường dẫn file hợp lệ và quyền ghi của tài khoản dịch vụ SQL Server. Trigger gọi `sys.sp_audit_write`; sự kiện chỉ được ghi khi `USER_DEFINED_AUDIT_GROUP` đã bật. Tham khảo [Microsoft Learn – sp_audit_write](https://learn.microsoft.com/sql/relational-databases/system-stored-procedures/sp-audit-write-transact-sql).
- Role `role_ung_dung` chỉ dành cho principal ứng dụng Java đáng tin cậy. Không cấp thông tin đăng nhập SQL của ứng dụng cho sinh viên/giảng viên kết nối trực tiếp.
- Procedure đăng ký/hủy nhận `@MaTaiKhoan` qua tham số; shared SQL login không tự chứng minh người gọi sở hữu ID đó. Chỉ gọi từ tầng ứng dụng tin cậy đã xác thực BCrypt và kiểm tra vai trò; không cấp quyền gọi trực tiếp cho người dùng cuối.
- View danh sách đăng ký/chi tiết hóa đơn chỉ cấp cho vai trò nghiệp vụ phù hợp; cần kiểm thử quyền bằng các principal riêng trước khi demo.

## 3. Trạng thái kiểm chứng (28–29/12/2026)

| Hạng mục | Đã có | Chưa có |
|---|---|---|
| Schema và seed | 19 bảng, 116 cột, 26 FK; Flyway 10/10 dựng sạch QA và chạy lại không pending/trùng | Benchmark seed lớn không phải seed mặc định trong clean QA |
| Views | 4 views; đã kiểm tra quyền theo role trên Benchmark | Chưa kiểm chứng toàn bộ kết quả nghiệp vụ của mọi view |
| Functions | 2 functions | Chưa chạy xác minh |
| Stored procedures | 4 procedure gốc + 7 V10; kiểm thử SQL nghiệp vụ, tiên quyết/trùng lịch, V10 và DAO/service | Chưa phủ toàn bộ nhánh và chưa triển khai V10 lên database chính |
| Triggers | 3 trigger bật; 6 sự kiện Audit thực tế, đã kiểm tra một số nghiệp vụ thanh toán và bất biến | Chưa xác minh rollback khi Audit không khả dụng hoặc mọi nhánh trigger |
| Indexes | 7 nonclustered indexes, Q09/Q10/Q22 đo có 6 actual plan và 0 sai khác | Không khái quát sang production; Q06/Q11 không cải thiện |
| Security | 5 roles, 55/55 quyền ngày 28/12, V10 bổ sung 7 EXECUTE; JDBC principal thật 0/0 sysadmin/db_owner | DB chính chưa cập nhật 5 role; strict TLS cần chứng chỉ tin cậy khi triển khai thật |
| Queries | 22 truy vấn nghiệp vụ | Chưa chạy đối chiếu kết quả |
| Diagnostics | Script chẩn đoán chỉ đọc | Chưa chạy trên database thử nghiệm |
| Smoke tests | 23/23 SQL PASS; 15/15 JUnit trên SQL Server QA thật | Chưa chạy Testcontainers |
| Concurrency, dữ liệu lớn, backup/restore | Đã kiểm đếm 100.000 SV benchmark + 10.000 đăng ký, kiểm tra hai phiên và demo restore fixture | Xem kết quả 28/12; chưa backup/restore toàn bộ DB đồ án |

## 4. Giới hạn nghiệp vụ đang chờ xác nhận

- Procedure đăng ký hiện kiểm tra mọi tiên quyết trực tiếp, ngưỡng mô phỏng 4,00/10, học kỳ trước đã hoàn thành và đăng ký không hủy; thiếu điều kiện trả 51010. Đã kiểm thử 14/14 ca trên Benchmark. Bản cập nhật chưa triển khai trên database chính. Khi chạy trên Benchmark, không giữ USE cố định trỏ sang database chính; kiểm tra DB_NAME() trước khi ALTER.
- Hóa đơn tổng tiền 0 hiện bị từ chối; cần xác nhận chính sách miễn phí/miễn giảm trước khi thay đổi.
- Quy tắc giới hạn tín chỉ, học lại/cải thiện điểm và ngoại lệ hủy đăng ký chưa được tự đặt.
- Trigger audit ghi vào SQL Server Audit file, không thêm bảng nghiệp vụ thứ 20 để giữ ERD 19 bảng đã duyệt.
- Việc viết script không đồng nghĩa đã chạy thành công. Chỉ chuyển trạng thái sang **ĐÃ KIỂM CHỨNG** khi có kết quả SSMS, log hoặc ảnh minh chứng.

## Demo sao lưu và phục hồi

- [01-demo-sao-luu-phuc-hoi.sql](backup/01-demo-sao-luu-phuc-hoi.sql): tái lập quy trình trên một DB fixture độc lập; yêu cầu xác nhận đường dẫn/dung lượng, không dùng DB chính, không dùng REPLACE.
- Thực nghiệm 28/12 đã chứng minh 1 → 0 → 1 và CHECKDB không báo lỗi. Wrapper mới được soạn theo các bước thực tế, chưa chạy lại như một file độc lập; không chạy lại một cách mù quáng trên máy có ổ gần đầy.
- Xem [bảng kết quả SQL](../docs/bao-cao/ket-qua-kiem-thu-sql-2026-12-28.md) mục 9. File .bak trong lần thực nghiệm đã dọn sạch; nếu chạy script mới, chỉ dọn đúng bản backup do chính lần chạy tạo.
