# Dựng sạch SQL Server cho QA

Chạy ./Run.ps1 từ PowerShell 7 trên Windows có SQLEXPRESS cục bộ, JAVA_HOME và mvn.cmd trên PATH. Dùng Windows Authentication cho quản trị triển khai. JDBC Flyway dùng TLS với trustServerCertificate=true chỉ cho localhost phát triển. Không dùng cấu hình này cho tài khoản ứng dụng hoặc môi trường thật.

Chỉ chạy qua Run.ps1. Script tạo database QLTTC_QA_Migrate_<GUID rút gọn>, chạy audit.sql bằng quyền quản trị trên DB mới với server audit Audit_QuanLyDaoTaoTinChi đang chạy, sau đó Flyway migrate hai lần và kiểm tra verify.sql sau mỗi lượt. Cuối cùng DROP đúng DB mới, không ép đóng kết nối. Không chạy Maven trực tiếp lên DB có sẵn. Flyway có thể tạo metadata trước khi chạy SQL. Cần Maven Central lần đầu.

Nguồn SQL 36d7c5b. V1 bảng dbo, V2–V6 view/hàm/procedure/trigger, V7 index, V8 role, V9 demo chỉ dành cho DB mới (ID danh mục bắt đầu từ 1). Không dùng demo để đăng nhập. Không chạy cap-nhat-nhom-hoc-phan.sql. Bộ benchmark riêng database/du-lieu-benchmark-100k-10k.sql không nằm trong quy trình này. Không chạy seed lớn khi trigger Audit đang bật.

## Biên nhận lịch sử V9 2026-12-29

Flyway Maven Plugin 11.8.2, flyway-sqlserver 11.8.2, JDBC 13.6.3.jre11.
Lượt 1 BUILD SUCCESS, áp dụng 9 migration trong 1,394 giây theo Flyway. Lượt 2 BUILD SUCCESS, schema migration up to date. Cả hai lượt đều PASS với 19 bảng dbo đúng danh sách, 19 PK, 26 FK, 3 trigger bật, audit spec bật, 5 role, 9 phiên bản SQL thành công trong migration.flyway_schema_history, 1 QA-SV, 1 đăng ký, 1 thanh toán 600000 khớp hóa đơn đã thanh toán. Sau dọn dẹp còn 0 DB thử. SQL Server có thể giữ bản ghi Audit. Không chạy lại 23 smoke test cũ.

## V10 — SQL cho Swing (chỉ QA)
V1–V9 giữ nguyên. V10 bổ sung bảy GRANT EXECUTE cụ thể, tổng 14 quyền trực tiếp role_ung_dung theo script. Không cấp truy cập bảng. Tầng Java tin cậy phải kiểm tra BCrypt, trạng thái và vai trò, lấy MaTaiKhoan từ phiên đăng nhập, không tin ID do người dùng gửi. Không phân phối credential SQL dùng chung. API lập hóa đơn và thanh toán cũ phải được Java giới hạn cho QUAN_TRI. V9 dùng giá trị giả không đăng nhập được. Run.ps1 kiểm tra 10 phiên bản, chạy verify-swing.sql bằng user tạm trong giao dịch hoàn tác rồi dọn DB.

V10 đã được dựng sạch thành công, chạy lại không pending. Xem [kết quả Java](../../app/README.md). Chạy Run.ps1 từ PowerShell 7, cần Maven trên PATH. Với JUnit dùng ../../app/Run-DataTests.ps1.

## V11 — tìm sinh viên thuận tiện trên giao diện

V1–V10 giữ nguyên. V11 ALTER duy nhất usp_TimSinhVien, vẫn kiểm tra tài khoản QUAN_TRI hoạt động và giữ quyền EXECUTE hiện có. Tìm chuỗi nguyên văn trong mã sinh viên hoặc tên tài khoản, sắp xếp kết quả khớp chính xác lên đầu, tối đa 50 dòng; đầu vào trống hiển thị danh sách giới hạn. Thêm cột TenDangNhap, không trả hash. verify.sql kiểm tra 11 migration, verify-swing.sql dùng đúng 4 cột. Dựng sạch 29/12: 11/11 (1,103 s theo Flyway), lần hai không pending, cả hai lượt PASS 19 bảng/19 PK/26 FK/3 trigger/5 role/Audit/seed nhỏ; xác minh V10/V11 PASS và dọn QA 0. Trên Benchmark chỉ ALTER incremental V11 qua guard; không chạy lại V1–V10.

## V12 — hồ sơ hiển thị và tùy chọn benchmark

V1–V11 giữ nguyên checksum. V12 ALTER usp_TraCuuDangNhap (thêm hai trường mã và tên cho giao diện; giữ sáu trường cũ), usp_TimSinhVien (tham số bit tùy chọn mặc định 0, không hiện SVSEED). Quyền EXECUTE và kiểm tra vai trò giữ nguyên. verify.sql kiểm tra 12 version, verify-swing.sql kiểm lookup 8 cột và benchmark mặc định/opt-in. Dựng sạch 30/12: 12/12 (0,865 s), lần hai up to date, QA dọn 0. Benchmark chỉ áp dụng hai ALTER incremental và riêng bộ fixture demo cục bộ, không replay migration.
