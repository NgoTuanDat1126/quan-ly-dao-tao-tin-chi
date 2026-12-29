# Quản lý đào tạo tín chỉ · Java Swing

Mở pom.xml trong NetBeans với JDK 26. Đặt JAVA_HOME và Maven trên PATH, chạy `mvn test-compile` rồi `mvn exec:java`. Xem [hướng dẫn](README-Swing.md) và [migration QA](../database/migrations/README.md).

## Biên nhận ngày 29/12/2026

- Maven biên dịch 5 lớp chính và 2 lớp test với JDK 26.0.2.1. Flyway 11.8.2 áp dụng 10 migration trên DB dùng một lần. JUnit 15/15 đạt, 0 lỗi, 0 bỏ qua trong 21,37 giây. SQL Server Express cục bộ, user QA không có login. Đã dọn DB. Chưa xác minh Docker/Testcontainers.
- Phiên JDBC ứng dụng riêng trên Benchmark có sysadmin=0, db_owner=0, role_ung_dung=1. Đọc view thành công, truy cập bảng tài khoản và DB chính bị từ chối. Đã kiểm tra 13 quyền EXECUTE.
- Ba vai trò đăng nhập BCrypt. Sáu luồng qua DAO/service đạt gồm xem lớp, đăng ký, hủy, ghi điểm, lập hóa đơn và thanh toán. Giao dịch thử đã rollback. Cửa sổ login đã mở và có ô mật khẩu, chưa kiểm tra cả sáu luồng bằng thao tác GUI.
- Bản lưu trong repo điều chỉnh đường dẫn, tham số launcher và loại định danh máy. Đã kiểm tra cú pháp PowerShell, chưa chạy lại toàn bộ gói sau điều chỉnh.

## Chạy cục bộ trên Windows

Chỉ dùng Run-Local.ps1 khi đã cấp login ứng dụng riêng và tệp bí mật mã hóa DPAPI CurrentUser theo cấu hình script. Đặt QLTTC_DB_USER trong môi trường tiến trình. Launcher dùng localhost, SQLEXPRESS, Benchmark và SQL auth với TLS mã hóa nhưng không xác minh chứng chỉ. Không dùng ngoại lệ này ngoài máy demo tin cậy. Không phân phối credential SQL chung. Show-Demo.ps1 cần tham số -Prefix và -Role, chỉ dành cho tài khoản Windows có tệp demo DPAPI tương ứng (dữ liệu gốc dạng byte ngẫu nhiên, mật khẩu demo là Base64). Không có tệp bí mật trong repo.
