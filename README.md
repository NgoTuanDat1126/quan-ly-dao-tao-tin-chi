# Hệ thống quản lý đào tạo theo tín chỉ

Đồ án Cơ sở dữ liệu – hệ thống quản lý chương trình đào tạo, học phần, lớp tín chỉ, đăng ký học, kết quả học tập và học phí.

> Mã đề tài chính thức cần đối chiếu lại với phân công/slide của giảng viên. Không suy đoán mã đề tài từ tên repository.

## Công nghệ đã thống nhất
- Ngôn ngữ: Java.
- Giao diện: Java Swing.
- IDE: Apache NetBeans.
- Kết nối: JDBC với Microsoft SQL Server JDBC Driver.
- Hệ quản trị CSDL: Microsoft SQL Server.
- Công cụ quản trị: SQL Server Management Studio (SSMS) 22.

> SSMS 22 là công cụ quản lý; máy chạy ứng dụng cần cài Microsoft SQL Server Database Engine.

## Kiến trúc ứng dụng dự kiến
- **View:** giao diện Java Swing.
- **Controller/Service:** điều phối sự kiện và nghiệp vụ.
- **Model:** đối tượng nghiệp vụ.
- **DAO:** truy vấn/thao tác dữ liệu bằng JDBC, ưu tiên PreparedStatement và gọi stored procedure.
- **Database:** Microsoft SQL Server.

## Trạng thái dự án
- [x] Phân tích nghiệp vụ bản đã duyệt: 3 tác nhân, 21 Use Case, 16 quy tắc nghiệp vụ.
- [x] ERD 19 bảng đã được người dùng duyệt.
- [x] Có script SQL tạo 19 bảng, 26 khóa ngoại và 3 filtered unique index.
- [x] Có script dữ liệu mẫu.
- [x] Đã xác nhận kết nối JDBC SQL Server thành công trong quá trình làm việc trước.
- [x] Có tài liệu phân tích phụ thuộc hàm và chuẩn hóa 3NF phiên bản 0.1.
- [x] Có checklist triển khai SSMS 22 và Java Swing để tiến tới nhập dữ liệu thực tế.
- [x] Đã viết bản đầu: 4 views, 2 functions, 4 procedures, 3 triggers, 7 indexes, 5 database roles và 22 truy vấn nghiệp vụ; chưa chạy xác minh trên SQL Server.
- [ ] Dữ liệu lớn theo yêu cầu đồ án và kiểm thử đồng thời.
- [ ] Ứng dụng Java Swing hoàn chỉnh, kiểm thử trên database thật.
- [ ] Backup/restore, đóng gói và minh chứng demo.
- [ ] Báo cáo cuối 30–50 trang, slide và video demo.

Chỉ đánh dấu hạng mục hoàn thành khi đã chạy và có minh chứng. Dữ liệu seed hiện tại là dữ liệu minh họa, không phải dữ liệu thực tế của nhà trường.

## Tài liệu dự án

- [Toàn bộ hướng dẫn database và thứ tự thực thi](database/README.md)
- [22 truy vấn nghiệp vụ](database/queries/01-truy-van-nghiep-vu.sql)
- [Views, functions, procedures, triggers và indexes](database/programmability/)
- [Database roles và phân quyền](database/security/01-roles-permissions.sql)
- [Cấu hình SQL Server Audit](database/security/02-sql-server-audit-setup.sql)

- [Script kiểm tra toàn vẹn dữ liệu (chỉ đọc)](database/diagnostics/01-kiem-tra-toan-ven-du-lieu.sql)

- [Danh mục tài liệu và quy tắc phân loại](docs/README.md) — phân biệt tài liệu báo cáo, kỹ thuật và ghi chú nội bộ.
- [Tài liệu báo cáo](docs/bao-cao/README.md)
- [Tài liệu kỹ thuật](docs/ky-thuat/README.md)
- [Ghi chú nội bộ](docs/noi-bo/README.md)
- [Theo dõi tiến độ](docs/00-tien-do-do-an.md)
- [Yêu cầu đồ án từ slide](docs/00-yeu-cau-do-an.md)
- [Phân tích nghiệp vụ](docs/01-phan-tich-nghiep-vu.md)
- [Thiết kế ERD 19 bảng](docs/02-thiet-ke-ERD.md)
- [Phân tích chuẩn hóa và phụ thuộc hàm 3NF](docs/03-phan-tich-chuan-hoa-3nf.md)
- [Kế hoạch triển khai SSMS 22 và Java Swing](docs/04-ke-hoach-ssms22-java-swing-du-lieu-thuc-te.md)

## Quy trình làm việc
1. Rà soát hiện trạng repository và môi trường.
2. Hoàn thiện SQL và kiểm thử trên database thử nghiệm.
3. Hoàn thiện Java Swing theo các nghiệp vụ đã thống nhất.
4. Sinh/nạp dữ liệu thử nghiệm, sau đó mới chuẩn bị quy trình nhập dữ liệu được phép sử dụng.
5. Kiểm thử, backup/restore, hoàn thiện báo cáo và minh chứng.

Mỗi mốc được cập nhật tài liệu và mã nguồn lên GitHub, sau đó kiểm tra lại. Không đưa mật khẩu, token, chuỗi kết nối có bí mật hoặc dữ liệu cá nhân nhạy cảm lên repository.
