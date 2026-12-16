# Tài liệu kỹ thuật triển khai

Khu vực này dành cho người cài đặt, phát triển và vận hành. Có thể trích một phần làm phụ lục hướng dẫn, nhưng không thay thế chương phân tích/kết quả trong báo cáo.

## Phạm vi

- Cài đặt SQL Server Database Engine và SSMS 22.
- Cấu hình database thử nghiệm, backup trước khi thay đổi.
- Chạy script theo đúng thứ tự, migration và seed.
- Cấu hình Apache NetBeans, JDK, Maven và SQL Server JDBC Driver.
- Cấu hình kết nối an toàn, không commit thông tin bí mật.
- Cách chạy ứng dụng, kiểm thử, chẩn đoán lỗi và phục hồi dữ liệu.

## Tài liệu kỹ thuật đang có

- [Hướng dẫn database và thứ tự chạy SQL](../../database/README.md) — runbook cho schema, seed, audit, programmable objects, roles, truy vấn và smoke tests.
- [Script cấu hình SQL Server Audit](../../database/security/02-sql-server-audit-setup.sql) — cần thay đường dẫn file và quyền ghi trước khi chạy.
- [Kế hoạch triển khai SSMS 22 và Java Swing](../04-ke-hoach-ssms22-java-swing-du-lieu-thuc-te.md) — CHECKLIST/KẾ HOẠCH, không phải minh chứng hoàn thành.

## Trạng thái triển khai

Các script SQL đã được lưu trong repository nhưng chưa có kết quả chạy xác minh trên SQL Server ở phiên hiện tại. Dự án Java Swing chưa được đồng bộ vào repository; không sử dụng tài liệu kế hoạch thay cho mã nguồn hoặc bằng chứng chạy ứng dụng.

Khi các script và ứng dụng được triển khai, bổ sung hướng dẫn chạy tương ứng với đúng phiên bản đã kiểm thử. Ghi rõ môi trường, phiên bản SQL Server/JDK/driver, lệnh chạy, đầu vào và kết quả mong đợi.
