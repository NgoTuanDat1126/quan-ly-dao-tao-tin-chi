# Hệ thống quản lý đào tạo theo tín chỉ

Đồ án Cơ sở dữ liệu – hệ thống quản lý chương trình đào tạo, học phần, lớp tín chỉ, đăng ký học, kết quả học tập và học phí.

> Đề tài số 7 theo danh sách đề tài riêng của lớp, đã được nhóm xác nhận phân công. Không đồng nhất với mã DT07 trong slide danh mục mẫu; các tiêu chí riêng và cách đối chiếu Swing/JDBC với ORM/OpenAPI cần xác nhận theo yêu cầu giảng viên.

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

## Trạng thái dự án (29/12/2026)

- [x] Phân tích nghiệp vụ bản đã duyệt: 3 tác nhân, 21 Use Case, 16 quy tắc nghiệp vụ.
- [x] ERD 19 bảng đã được người dùng duyệt; có tài liệu chuẩn hóa và phụ thuộc hàm.
- [x] Đã triển khai 19 bảng, 26 FK và 3 filtered unique index; có dữ liệu mẫu cơ sở.
- [x] Dữ liệu benchmark: 100.000 sinh viên, 10.000 đăng ký và 286 lớp tín chỉ; số liệu kiểm đếm tổng 100.003 SV, 10.005 đăng ký, 290 lớp.
- [x] Đã kiểm kê thực tế 4 views, 2 functions, 4 procedures, 3 triggers và 7 indexes; 22 truy vấn nghiệp vụ có mã nguồn.
- [x] Benchmark: 5 role, 96 quyền, 55/55 kiểm tra quyền, 23/23 SQL smoke checks.
- [x] Kiểm thử procedure/trigger 11/11, tiên quyết 14/14, trùng lịch 6/6; hai phiên tranh chỗ cuối đạt 1/1 sau xử lý, Audit có 6 sự kiện thực tế.
- [x] Demo sao lưu và phục hồi fixture nhỏ 1 → 0 → 1, CHECKDB không báo lỗi. Chưa phục hồi toàn bộ DB đồ án; wrapper tái lập chưa chạy lại độc lập.
- [x] Q09 thử nghiệm CTE giảm logical reads 98,87%, 0 sai khác; Q06/Q11 chưa cải thiện. Chưa đủ minh chứng actual plan cho tối thiểu ba truy vấn chậm.
- [x] Bản thảo báo cáo 0.2 chương 1–6 và phụ lục từ điển dữ liệu 116 cột đã biên tập; ERD/DDL/catalog khớp 116/116, CHỜ DUYỆT.
- [ ] Hoàn thiện ảnh ERD, migration, cách dựng sạch và Docker Compose.
- [x] Nền tảng Maven/JDK 26 tại `app/`: build offline và kết nối JDBC tới Benchmark thành công; tách cấu hình kết nối qua biến môi trường, không lưu mật khẩu.
- [ ] Giao diện Java Swing, BCrypt, principal tối thiểu quyền, 6 nghiệp vụ đầu-cuối và ≥15 test tự động. Profile Windows dev có quyền sysadmin/db_owner; ngày 29/12 đã xác minh Mixed Mode, sa tắt, nhưng chứng chỉ TLS chưa được tin cậy và chưa tạo principal ứng dụng.
- [ ] Báo cáo cuối 30–50 trang, phụ lục phân công/khai báo AI, slide, video và tag final.

Các kiểm thử có ghi dữ liệu và cập nhật tiên quyết/phân quyền thực hiện trên `QuanLyDaoTaoTinChi_Benchmark`; chưa triển khai bản tiên quyết mới và 5 role lên database chính. Số ca đạt ở từng nhóm không phải tỷ lệ hoàn thành toàn đồ án. Dữ liệu là giả lập, không phải dữ liệu thực tế của nhà trường.

## Tài liệu dự án

- [Toàn bộ hướng dẫn database và thứ tự thực thi](database/README.md)
- [22 truy vấn nghiệp vụ](database/queries/01-truy-van-nghiep-vu.sql)
- [Views, functions, procedures, triggers và indexes](database/programmability/)
- [Database roles và phân quyền](database/security/01-roles-permissions.sql)
- [Cấu hình SQL Server Audit](database/security/02-sql-server-audit-setup.sql)

- [Script kiểm tra toàn vẹn dữ liệu (chỉ đọc)](database/diagnostics/01-kiem-tra-toan-ven-du-lieu.sql)

- [Danh mục tài liệu và quy tắc phân loại](docs/README.md) — phân biệt tài liệu báo cáo, kỹ thuật và ghi chú nội bộ.
- [Tài liệu báo cáo](docs/bao-cao/README.md)
- [Mã nguồn Maven và hướng dẫn Java](app/README.md) — nền tảng kết nối, chưa có GUI chức năng.
- [Bản thảo báo cáo 0.2](docs/bao-cao/ban-thao-noi-dung-co-the-hoan-thien-truoc.md) và [phụ lục từ điển dữ liệu](docs/bao-cao/phu-luc-a-tu-dien-du-lieu.md)
- [Kết quả kiểm thử SQL ngày 28/12](docs/bao-cao/ket-qua-kiem-thu-sql-2026-12-28.md)
- [Kịch bản backup/restore fixture](database/backup/01-demo-sao-luu-phuc-hoi.sql)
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
