# Hệ thống quản lý đào tạo theo tín chỉ

Đồ án Cơ sở dữ liệu – hệ thống quản lý chương trình đào tạo, học phần, lớp tín chỉ, đăng ký học, kết quả học tập và học phí.

> Đề tài số 7 theo danh sách đề tài riêng của lớp, đã được nhóm xác nhận phân công. Không đồng nhất với mã DT07 trong slide danh mục mẫu; các tiêu chí đề tài riêng cần xác nhận. Theo xác nhận của thành viên nhóm ngày 30/12/2026, giảng viên chấp thuận Java Swing/JDBC thay cho ORM và OpenAPI/Swagger.

## Công nghệ đã thống nhất
- Ngôn ngữ: Java.
- Giao diện: Java Swing.
- IDE: Apache NetBeans.
- Kết nối: JDBC với Microsoft SQL Server JDBC Driver.
- Hệ quản trị CSDL: Microsoft SQL Server.
- Công cụ quản trị: SQL Server Management Studio (SSMS) 22.

> SSMS 22 là công cụ quản lý; máy chạy ứng dụng cần cài Microsoft SQL Server Database Engine.

## Kiến trúc ứng dụng
- **View:** giao diện Java Swing.
- **Controller/Service:** điều phối sự kiện và nghiệp vụ.
- **Model:** đối tượng nghiệp vụ.
- **DAO:** truy vấn/thao tác dữ liệu bằng JDBC, ưu tiên PreparedStatement và gọi stored procedure.
- **Database:** Microsoft SQL Server.

## Trạng thái dự án (29/12/2026)

- [x] Phân tích nghiệp vụ: 3 tác nhân, 21 Use Case, 16 quy tắc; đã có [sơ đồ và giải thích](docs/bao-cao/so-do-use-case-va-giai-thich.md).
- [x] ERD 19 bảng đã được người dùng duyệt; có tài liệu chuẩn hóa và phụ thuộc hàm.
- [x] Đã triển khai 19 bảng, 26 FK và 3 filtered unique index; có dữ liệu mẫu cơ sở.
- [x] Dữ liệu benchmark: 100.000 sinh viên, 10.000 đăng ký và 286 lớp tín chỉ sinh thêm; tại phép đo 29/12 có 100.003 SV, 10.005 đăng ký. Sau đó thêm bộ demo nhỏ riêng.
- [x] 4 views, 2 functions, 4 procedure gốc + 7 procedure V10 cho Swing, 3 triggers và 7 indexes trên Benchmark; 22 truy vấn nghiệp vụ có mã nguồn.
- [x] Benchmark: 5 role, 55/55 kiểm tra quyền và 23/23 SQL smoke checks ngày 28/12; V10 thêm 7 EXECUTE grants cho role_ung_dung (14 trực tiếp).
- [x] Kiểm thử procedure/trigger 11/11, tiên quyết 14/14, trùng lịch 6/6; hai phiên tranh chỗ cuối đạt 1/1 sau xử lý, Audit có 6 sự kiện thực tế.
- [x] Demo sao lưu và phục hồi fixture nhỏ 1 → 0 → 1, CHECKDB không báo lỗi. Chưa phục hồi toàn bộ DB đồ án; wrapper tái lập chưa chạy lại độc lập.
- [x] Tối ưu 3 truy vấn Q09/Q10/Q22 trên cùng dữ liệu, 6 Actual Execution Plan và 0 sai khác; Q22 giảm elapsed nhưng IO tăng. [Minh chứng](database/performance/README.md).
- [x] Bản thảo báo cáo 0.3 đủ 8 chương theo số liệu kiểm chứng và phụ lục 116 cột, CHỜ DUYỆT; chưa dàn trang Word/PDF.
- [x] Flyway V1–V12 dựng sạch 19 bảng, chạy lại không có migration pending và không trùng seed.
- [ ] Hoàn thiện ảnh ERD cuối và Docker Compose/Testcontainers.
- [x] Java Swing Maven/JDK 26 build PASS, màn hình login mở; BCrypt, DAO tham số hóa và cấu hình qua env. V12 hiển thị mã/tên, lọc lớp và sinh viên benchmark, tự tải roster, định dạng dữ liệu tiếng Việt; 9 điều kiện kiểm tra qua JDBC đều đạt.
- [x] 15/15 JUnit SQL Server thật, 6/6 luồng chính qua DAO/service với JDBC principal riêng; sysadmin/db_owner 0/0; đọc TaiKhoan và DB chính bị từ chối.
- [x] Đối chiếu kết quả ghi dữ liệu của diễn tập Swing V11; giảng viên chấp thuận Swing/JDBC thay ORM/OpenAPI theo xác nhận của nhóm.
- [ ] Lưu ảnh/video thao tác GUI, chạy Testcontainers và Docker Compose.
- [ ] Báo cáo cuối 30–50 trang, phụ lục phân công/khai báo AI, slide, video và tag final.

Các kiểm thử nghiệp vụ thực hiện trên Benchmark hoặc database QA độc lập. Cập nhật tiên quyết, 5 role và V10 chưa áp dụng lên database chính; Benchmark có bộ demo riêng. Số ca đạt ở từng nhóm không phải tỷ lệ hoàn thành toàn đồ án. Dữ liệu là giả lập, không phải dữ liệu thực tế của nhà trường.

## Tài liệu dự án

- [Toàn bộ hướng dẫn database và thứ tự thực thi](database/README.md)
- [22 truy vấn nghiệp vụ](database/queries/01-truy-van-nghiep-vu.sql)
- [Views, functions, procedures, triggers và indexes](database/programmability/)
- [Database roles và phân quyền](database/security/01-roles-permissions.sql)
- [Cấu hình SQL Server Audit](database/security/02-sql-server-audit-setup.sql)

- [Script kiểm tra toàn vẹn dữ liệu (chỉ đọc)](database/diagnostics/01-kiem-tra-toan-ven-du-lieu.sql)

- [Danh mục tài liệu và quy tắc phân loại](docs/README.md) — phân biệt tài liệu báo cáo, kỹ thuật và ghi chú nội bộ.
- [Tài liệu báo cáo](docs/bao-cao/README.md)
- [Mã nguồn Maven và hướng dẫn Java](app/README.md) — Swing, hướng dẫn kết nối và kiểm thử.
- [Bản thảo báo cáo 0.3](docs/bao-cao/ban-thao-noi-dung-co-the-hoan-thien-truoc.md) và [phụ lục từ điển dữ liệu](docs/bao-cao/phu-luc-a-tu-dien-du-lieu.md)
- [Kết quả kiểm thử SQL ngày 28/12](docs/bao-cao/ket-qua-kiem-thu-sql-2026-12-28.md)
- [Kết quả dựng sạch và Java ngày 29/12](docs/bao-cao/ket-qua-kiem-thu-ung-dung-2026-12-29.md)
- [Flyway migration](database/migrations/README.md) và [minh chứng 3 truy vấn](database/performance/README.md)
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
4. Sinh/nạp dữ liệu giả lập để thử nghiệm và minh chứng; không dùng hồ sơ cá nhân thật.
5. Kiểm thử, backup/restore, hoàn thiện báo cáo và minh chứng.

Mỗi mốc được cập nhật tài liệu và mã nguồn lên GitHub, sau đó kiểm tra lại. Không đưa mật khẩu, token, chuỗi kết nối có bí mật hoặc dữ liệu cá nhân nhạy cảm lên repository.
