# Theo dõi tiến độ đồ án – Quản lý đào tạo tín chỉ

Đối chiếu tiêu chí gốc tại [00-yeu-cau-do-an.md](00-yeu-cau-do-an.md). Trạng thái chỉ đổi sang “Hoàn thành” khi có minh chứng.

> **Mốc mới nhất 28/12/2026:** xem mục 15–22 bên dưới. Các mục lịch sử bên dưới được giữ để truy vết; kết quả mới nhất được ưu tiên khi có khác biệt.

## 1. Thông tin dự án
- Đề tài: Quản lý đào tạo tín chỉ.
- Nhóm: 4 thành viên.
- Stack đã thống nhất: Java Swing, Apache NetBeans, Microsoft SQL Server, JDBC. SSMS 22 là công cụ quản trị, không phải hệ QTCSDL.
- Repository: https://github.com/NgoTuanDat1126/quan-ly-dao-tao-tin-chi
- Database: QuanLyDaoTaoTinChi.
- Thiết kế đã duyệt: 19 bảng.
- Quy trình: đề xuất → người dùng duyệt → cập nhật GitHub → kiểm tra.

## 2. Trạng thái đã xác nhận

| Hạng mục | Trạng thái | Minh chứng / ghi chú |
|---|---|---|
| Phân tích nghiệp vụ ban đầu | Hoàn thành bản đã duyệt | docs/01-phan-tich-nghiep-vu.md; 3 tác nhân, 21 Use Case, 16 BR theo bản hiện tại |
| ERD | Hoàn thành bản đã duyệt | docs/02-thiet-ke-ERD.md; 19 bảng |
| SQL tạo lược đồ | Đã chạy thành công theo xác nhận trước đó | database/quan-ly-dao-tao-tin-chi.sql; 19 bảng, 26 FK, 3 filtered unique indexes |
| Cập nhật NhomHocPhan | Đã chạy thành công theo xác nhận trước đó | database/cap-nhat-nhom-hoc-phan.sql |
| Dữ liệu mẫu cơ sở | Đã chạy thành công theo xác nhận trước đó | database/du-lieu-mau.sql; 6 tài khoản, 3 SV, 2 GV, 5 học phần, 4 lớp tín chỉ, 5 đăng ký, 2 hóa đơn, 3 chi tiết hóa đơn, 1 thanh toán |
| JDBC SQL Server | Kết nối thành công theo xác nhận trước đó | Maven trên NetBeans 31; mssql-jdbc 13.6.3.jre11; Windows integrated authentication; DBConnection và TestConnection |
| Phân tích phụ thuộc hàm và 3NF | Đã tạo tài liệu phân tích v0.1 | docs/03-phan-tich-chuan-hoa-3nf.md; có ma trận 19 bảng, chứng minh trên SinhVien, LopTinChi, DonGiaHocPhi, HocPhanChuongTrinh, TaiKhoan; ghi nhận thuộc tính dẫn xuất và giới hạn DDL |
| Kiểm kê mã nguồn Java trên GitHub | Chưa có dự án Java trong cấu trúc repository đã kiểm tra | Ghi nhận tại docs/noi-bo/kiem-ke-repository-va-ma-nguon.md; chưa kết luận về dự án NetBeans lưu cục bộ |
| SQL objects | Đã viết bản đầu, chưa kiểm thử trên SQL Server | 4 views, 2 functions, 4 procedures, 3 triggers, 7 nonclustered indexes, 5 database roles; xem database/README.md |
| Kiểm tra cấu trúc/tính toàn vẹn SQL | Đã viết 23 smoke assertions, chưa chạy | database/tests/01-kiem-tra-cau-truc-va-toan-ven.sql; chỉ ghi vào bảng tạm, chưa thay cho 15 automated tests Java/Testcontainers |
| Truy vấn và diagnostics | Đã viết, chưa chạy xác minh trong đợt này | database/queries/01-truy-van-nghiep-vu.sql có 22 truy vấn; database/diagnostics/01-kiem-tra-toan-ven-du-lieu.sql chỉ đọc |
| Báo cáo tiến độ gửi giảng viên | Đã tạo bản Markdown ngày 17/12/2026, có liên kết minh chứng | docs/bao-cao/bao-cao-tien-do-2026-12-17.md; cần nhóm bổ sung ảnh/log thực tế nếu có trước khi nộp |
| Word/PDF báo cáo cuối | Đã có Word bản nháp 0.1 ở phiên làm việc | Bản nháp cục bộ chưa phải final; báo cáo PDF 30–50 trang, phụ lục và minh chứng thực nghiệm chưa hoàn thành |

## 2A. Cập nhật rà soát kỹ thuật ngày 17/12/2026

- Đã rà soát tĩnh trực tiếp views, functions, 22 truy vấn, diagnostics, audit setup, 23 smoke assertions, procedures, triggers, indexes và phân quyền.
- Đã đối chiếu assertion 19 với thủ tục hủy đăng ký: đăng ký đã nằm trong chi tiết hóa đơn không được hủy qua luồng thông thường; assertion hiện phù hợp với quy tắc đang triển khai và được giữ nguyên.
- Ghi nhận các điểm cần xác minh: payload audit nhiều dòng có thể bị cắt ở 4.000 ký tự; audit chưa bao phủ thanh toán; vai trò lập hóa đơn và danh tính người dùng qua SQL login dùng chung chưa được ràng buộc đầy đủ; quyền đọc dữ liệu cá nhân theo từng người dùng còn thiếu.
- Đã bổ sung [ghi chú rà soát tĩnh SQL đợt 3](noi-bo/ra-soat-tinh-sql-dot-3.md) và [kịch bản đo hiệu năng trước/sau index](../database/performance/README.md), kèm script benchmark Q06, Q09, Q11.
- **Chưa thực thi:** không có kết quả compile/run SQL Server, smoke tests, audit file, concurrency test, permission test hoặc execution plan. Các số liệu hiệu năng vẫn để trống.

## 2B. Bộ minh chứng và truy vết yêu cầu – 17/12/2026

- Đã tạo [ma trận đối chiếu yêu cầu và minh chứng](bao-cao/ma-tran-doi-chieu-yeu-cau-va-minh-chung.md), bao phủ phân tích/thiết kế, SQL, dữ liệu lớn, hiệu năng, đồng thời, bảo mật, ứng dụng, kiểm thử, Docker và sản phẩm nộp.
- Ma trận phân biệt rõ nội dung đã duyệt, đã soạn, đã chạy theo xác nhận trước đó và phần chưa có kiểm chứng; không tự đánh dấu các script SQL mới là đã chạy.
- Đã lập checklist E01–E12 để nhóm thu thập ảnh/log thực tế. Hiện đây là danh sách cần thu thập, không phải minh chứng đã có.
- Đã ghi rõ các khác biệt cần xin ý kiến giảng viên: JDBC/Swing so với ORM/OpenAPI, mã đề tài DT01–DT10 và khả năng đáp ứng Testcontainers/Docker Compose.

## 3. Checklist theo yêu cầu giảng viên

| Tiêu chí | Trạng thái hiện tại | Việc còn lại |
|---|---|---|
| ≥3 tác nhân, ≥15 Use Case, ≥10 BR | Đã đạt số lượng trong tài liệu nghiệp vụ hiện tại | Tiếp tục rà soát chi tiết và truy vết |
| ERD ≥10 thực thể, quan hệ đủ loại, thực thể yếu/phân cấp | Có 19 bảng; cần đối chiếu điều kiện thực thể yếu/phân cấp theo cách chấm | Rà soát sơ đồ và thuyết minh |
| 3NF và chứng minh phụ thuộc hàm ≥3 bảng | Đã có tài liệu v0.1 | Rà soát với giảng viên/tiêu chí chấm; giữ rõ các giá trị dẫn xuất lưu có kiểm soát |
| ≥12 bảng, đủ ràng buộc và migration | Có 19 bảng, 26 FK, PK/UNIQUE/CHECK/DEFAULT; migration chưa hoàn chỉnh | Bổ sung migration tái lập và kiểm tra FK actions |
| Từ điển dữ liệu mọi cột | Đã biên tập phụ lục A, 19 bảng/116 cột; tên, kiểu, nullability khớp catalog hai DB | Rà soát ý nghĩa/ví dụ và duyệt trước khi đưa vào Word/PDF |
| 10.000 giao dịch + 100.000 dòng một bảng | Đã soạn generator và commit lên GitHub; CHƯA chạy | Chạy `database/du-lieu-benchmark-100k-10k.sql` trên DB thử nghiệm đã backup; kiểm tra đủ 100.000 SinhVien, 10.000 DangKyTinChi, số lớp và sĩ số không vượt 35 |
| ≥20 truy vấn nghiệp vụ | Đã viết 22 truy vấn, chưa chạy xác minh | database/queries/01-truy-van-nghiep-vu.sql; cần chạy và lưu kết quả |
| ≥3 view | Đã viết 4 view, chưa chạy xác minh | Có view tổng quan, danh sách đăng ký, chi tiết hóa đơn và view sinh viên đã loại thông tin liên lạc; cần kiểm tra quyền đọc thực tế |
| ≥3 procedure, ≥2 function | Đã viết 4 procedure và 2 function, chưa chạy xác minh | Đăng ký, hủy đăng ký, lập hóa đơn, thanh toán; kiểm thử trên SQL Server còn thiếu |
| ≥2 trigger | Đã viết 3 trigger, chưa chạy xác minh | Audit đăng ký qua SQL Server Audit, bảo vệ thanh toán, kiểm tra/đồng bộ chi tiết hóa đơn |
| ≥5 index; đo ≥3 truy vấn trước/sau | Có 3 filtered unique indexes trong schema và 7 nonclustered indexes; đã chạy benchmark Q06/Q09/Q11 trên DB thử nghiệm. Q09 có thử nghiệm CTE riêng được xác minh tương đương và giảm logical reads; Q06/Q11 chưa cho thấy lợi ích từ index | Lưu ảnh Actual Execution Plan và tiếp tục đánh giá workload/index; xem `database/performance/README.md` |
| Giao dịch/đồng thời | Đã tái hiện lỗi 2/1 khi không khóa và xác minh procedure 1/1 trên hai phiên Benchmark | Lưu thêm log/ảnh nếu cần; kiểm thử tải lớn chưa thực hiện |
| ≥3 vai trò CSDL, GRANT/REVOKE | Benchmark: 5 role, 96 quyền, 55/55 kiểm tra quyền; database chính chưa triển khai | Cần kiểm chứng principal Java thực tế, không dùng sysadmin; xem mục 16 |
| Backup/restore | Đã demo phục hồi sau xóa nhầm trên database fixture nhỏ | Có script tái lập; chưa backup/restore đầy đủ toàn bộ DB đồ án |
| ≥6 nghiệp vụ ứng dụng; gọi ≥1 procedure | Chưa thực hiện | Xây dựng Java Swing, gọi stored procedure |
| ≥15 test tự động trên CSDL thật | Chưa thực hiện | Kiểm thử tầng dữ liệu; đối chiếu Testcontainers với SQL Server |
| Docker Compose dựng toàn hệ thống | Chưa thực hiện | Đóng gói SQL Server, migration, seed và app |
| Báo cáo PDF 30–50 trang | Chưa hoàn thành | Phát triển Word bản nháp thành báo cáo có minh chứng, sau đó xuất PDF |
| Slide bảo vệ 15 phút, video ≤7 phút | Chưa thực hiện | Làm sau khi ứng dụng và báo cáo ổn định |

## 4. Điểm cần giải quyết
1. Slide có DT04 “Đăng ký học phần” với yêu cầu: lớp còn 1 chỗ, 50 sinh viên đăng ký đồng thời; CTE đệ quy liệt kê chuỗi tiên quyết. Chưa xác nhận đây có phải mã đề tài chính thức của nhóm hay chỉ là đề tài gần miền nghiệp vụ.
2. Slide yêu cầu ORM và OpenAPI/Swagger, trong khi stack đã thống nhất là Java Swing + JDBC. Đây là khác biệt cần ghi nhận và hỏi giảng viên; không tự nhận JDBC tương đương ORM hoặc Swagger không cần thiết.
3. Slide yêu cầu migration tool, Docker Compose, Testcontainers. SQL script chạy thủ công và JDBC thành công chưa đáp ứng các tiêu chí này.
4. Mật khẩu mẫu dùng BCrypt; cần kiểm tra đăng nhập thực tế và thiết kế lưu bí mật an toàn.
5. Dữ liệu mẫu hiện tại chỉ có vài bản ghi; không đạt yêu cầu dữ liệu lớn.
6. Báo cáo cuối theo slide là PDF; Word là bản soạn thảo trung gian.
7. DDL hiện tại có 26 FK không khai báo ON DELETE/ON UPDATE tường minh; SQL Server mặc định NO ACTION. Một số quy tắc liên bảng (tổng chi tiết hóa đơn, số tiền thanh toán bằng tổng hóa đơn, vai trò người lập hóa đơn) chưa được cưỡng chế trong DDL gốc; xem docs/03-phan-tich-chuan-hoa-3nf.md.

## 5. Quy tắc cập nhật
- Sau mỗi mốc lớn, cập nhật bảng trạng thái và liên kết minh chứng.
- Không đánh dấu hoàn thành chỉ vì đã viết code; cần chạy và kiểm tra.
- Khi người dùng duyệt thay đổi thiết kế/nghiệp vụ, cập nhật tài liệu thiết kế trước khi triển khai.
- Khi kết thúc một đợt công việc, đồng bộ các tài liệu/mã nguồn đã hoàn thiện lên GitHub, kiểm tra cập nhật rồi mới báo cáo; nếu không thể ghi repo phải nêu rõ nguyên nhân.

## 6. Kế hoạch triển khai SSMS 22 và Java Swing

Đã tạo tài liệu checklist chi tiết tại [docs/04-ke-hoach-ssms22-java-swing-du-lieu-thuc-te.md](04-ke-hoach-ssms22-java-swing-du-lieu-thuc-te.md).

Các nhóm việc đã được xác định:
- SSMS: kiểm kê và backup, rà soát dữ liệu, views/functions/procedures/triggers/indexes, security roles, migration, seed dữ liệu lớn, kiểm thử đồng thời và backup/restore.
- Java Swing: xác minh dự án NetBeans, cấu hình JDBC an toàn, đăng nhập BCrypt và phân quyền, quản lý danh mục, đăng ký tín chỉ, điểm, học phí, thanh toán, báo cáo.
- Dữ liệu thực tế: chuẩn hóa dữ liệu nguồn, nạp theo thứ tự FK, kiểm tra chất lượng, ghi nhận số dòng hợp lệ/lỗi; chỉ sử dụng dữ liệu thật khi có quyền và được phép xử lý.
- Các chính sách chưa có căn cứ (điểm đạt, giới hạn tín chỉ, học lại, miễn giảm, hủy sau hạn...) được đánh dấu cần xác nhận, không tự đặt giá trị.

**Trạng thái:** Hoàn thành tài liệu kế hoạch/checklist; chưa triển khai các procedure, giao diện Java, generator dữ liệu lớn hoặc chạy kiểm thử theo checklist.


## 7. Chuẩn bị báo cáo trước khi hoàn tất ứng dụng

- Đã tạo [bản thảo nội dung có thể hoàn thiện trước](bao-cao/ban-thao-noi-dung-co-the-hoan-thien-truoc.md), gồm các phần tổng quan, phân tích nghiệp vụ, thiết kế/chuẩn hóa và trạng thái triển khai SQL.
- Bản thảo phân biệt rõ nội dung đã duyệt, script đã viết và kết quả đã kiểm chứng; không tuyên bố các phần SQL mới đã chạy thành công.
- Phần ứng dụng Java, ảnh chụp giao diện, kiểm thử thực tế, execution plan, dữ liệu lớn và backup/restore được để bổ sung sau khi có mã nguồn và minh chứng.
- Đây là tài liệu Markdown trên GitHub, chưa phải file Word/PDF hoàn chỉnh để nộp. Báo cáo chính thức vẫn cần định dạng theo yêu cầu giảng viên, hình ERD, từ điển dữ liệu và phụ lục.


## 8. Rà soát tĩnh SQL độc lập với dự án Java

- Đã đọc trực tiếp 6 script: procedure đăng ký/hủy; procedure hóa đơn/thanh toán; trigger; database roles; indexes; smoke tests.
- Đã tạo [ghi chú rà soát tĩnh SQL đợt 2](noi-bo/ra-soat-sql-dot-2.md), ghi nhận các vấn đề về vai trò người lập hóa đơn, giới hạn payload audit, phạm vi audit thanh toán, quyền dữ liệu sinh viên/giảng viên và ranh giới danh tính.
- Đây là rà soát mã nguồn, không phải kiểm thử thực thi. Chưa sửa SQL và chưa tuyên bố các vấn đề đã được khắc phục.


## 9. Cập nhật ngày 17/12/2026 – chuẩn bị báo cáo tiến độ

- Đã tạo [Báo cáo tiến độ gửi giảng viên ngày 17/12/2026](bao-cao/bao-cao-tien-do-2026-12-17.md), tổng hợp phạm vi đề tài, stack, 3 tác nhân, 21 Use Case, 16 quy tắc nghiệp vụ, ERD 19 bảng, phân tích 3NF, các script SQL đã xây dựng, trạng thái xác minh và kế hoạch tiếp theo.
- Báo cáo dẫn trực tiếp đến các tài liệu và script làm minh chứng; phân biệt rõ nội dung đã được duyệt, schema/seed đã được xác nhận chạy ở giai đoạn trước và các SQL objects mới chỉ được soạn nhưng chưa kiểm thử.
- Đã cập nhật danh mục [docs/bao-cao/README.md](bao-cao/README.md) để giảng viên/nhóm truy cập báo cáo tiến độ.
- Gói dự án Java Maven `QuanLyDaoTaoTinChi.zip` đã được người dùng gửi trong cuộc trò chuyện. Kiểm tra cấu trúc sơ bộ cho thấy có `pom.xml`, `QuanLyDaoTaoTinChi.java`, `TestConnection.java`, `util/DBConnection.java`; nội dung mã nguồn chưa được đọc/đối chiếu, chưa cập nhật lên GitHub và chưa được dùng làm minh chứng hoàn thành ứng dụng.
- Chưa tạo bản Word/PDF mới trong đợt này. Báo cáo tiến độ Markdown trên GitHub là tài liệu đã tạo; không nhầm với Word/PDF báo cáo cuối.


## 10. Cập nhật ngày 17/12/2026 – ma trận minh chứng và tổng hợp đợt rà soát

- Đã tạo [ma trận đối chiếu yêu cầu và minh chứng](bao-cao/ma-tran-doi-chieu-yeu-cau-va-minh-chung.md), bao phủ tiêu chí môn học và checklist E01–E12.
- Đã ánh xạ kỹ thuật truy vấn vào Q01–Q22; các ánh xạ mới là đối chiếu mã nguồn, chưa thay thế kết quả chạy truy vấn.
- Đã hoàn thành đợt rà soát tĩnh SQL thứ ba; cập nhật [báo cáo tiến độ gửi giảng viên](bao-cao/bao-cao-tien-do-2026-12-17.md) để phản ánh đủ ba đợt rà soát.
- Đã bổ sung script benchmark Q06, Q09, Q11 và hướng dẫn đo trước/sau index. Chưa có số liệu hiệu năng thực tế.
- Gói Java ZIP đã nhận nhưng nội dung mã nguồn chưa được đọc/đối chiếu; chưa đưa mã vào repository hoặc xác nhận các chức năng ứng dụng.
- Chưa có minh chứng mới về thực thi SQL objects, kiểm thử đồng thời, audit, phân quyền, dữ liệu lớn, backup/restore, automated tests hoặc Docker. Các mục này tiếp tục ở trạng thái chưa kiểm chứng/chưa hoàn thành.


## 11. Cập nhật ngày 24/12/2026 – thực nghiệm SQL và tình trạng minh chứng ảnh

- Người dùng đã cung cấp kết quả thao tác trong SSMS liên quan đến các script chỉ mục. Ghi nhận đã thực hiện bước chạy script index theo thông tin trong phiên làm việc; **chưa có đủ Actual Execution Plan và số liệu STATISTICS IO/TIME (đặc biệt logical reads) để kết luận hiệu năng tăng**.
- Bộ ảnh minh chứng được tải lên GitHub trong commit ngày 24/12/2026 lúc 13:22 (giờ Việt Nam), gồm 9 tệp PNG trong `docs/bao-cao/minh-chung/`.
- Commit tiếp theo cùng ngày đã xóa toàn bộ thư mục `docs/bao-cao/minh-chung/`. Vì vậy, tại trạng thái nhánh `main` hiện được kiểm tra, thư mục và 9 ảnh **không còn tồn tại trong cây tệp hiện tại**. Lịch sử Git vẫn ghi nhận commit tải ảnh trước đó; cần tải lại ảnh và xác minh thư mục sau khi upload nếu muốn dùng làm phụ lục báo cáo.
- Không có bằng chứng mới đủ để xác nhận đã hoàn thành benchmark trước/sau index, kiểm thử đồng thời, kiểm thử phân quyền, audit hoặc kiểm thử toàn bộ SQL objects.
- Trạng thái Java Swing vẫn chưa được xác minh đầu-cuối từ mã nguồn trong repository; cần đối chiếu gói Maven/NetBeans thực tế và đưa mã nguồn đã kiểm tra vào repository.


## 12. Cập nhật ngày 24/12/2026 – chuẩn bị bộ dữ liệu benchmark lớn

- Đã rà soát `database/du-lieu-mau.sql`: đây là seed minh họa cơ sở, chỉ tạo một số ít bản ghi (3 sinh viên, 5 học phần, 4 lớp tín chỉ và vài giao dịch); không đáp ứng mốc dữ liệu lớn của đề bài.
- Đã tạo và commit [database/du-lieu-benchmark-100k-10k.sql](../database/du-lieu-benchmark-100k-10k.sql).
- Generator được thiết kế để bổ sung 100.000 sinh viên mẫu và 10.000 giao dịch đăng ký tín chỉ; tạo 286 lớp benchmark, sức chứa 35/lớp; không xóa dữ liệu cũ, có tiền tố mã riêng để nhận diện và có truy vấn kiểm đếm sau khi chạy.
- Đã cập nhật [database/README.md](../database/README.md) về thứ tự chạy và lưu ý trigger audit.
- **Trạng thái hiện tại: ĐÃ SOẠN / ĐÃ ĐẨY GITHUB, CHƯA THỰC THI.** Chưa được ghi nhận là đạt 10.000/100.000 cho đến khi chạy trên SQL Server và lưu kết quả kiểm đếm thực tế.
- Trước khi chạy: backup database thử nghiệm; xác nhận seed cơ sở đã chạy; nếu trigger audit đã được cài thì cần bảo đảm SQL Server Audit hoạt động. Không chạy trên dữ liệu sản xuất.


## 13. Cập nhật ngày 24/12/2026 – xác minh SQL Server Audit và điều chỉnh benchmark

- Người dùng cung cấp kết quả SSMS: SQL Server Audit `Audit_QuanLyDaoTaoTinChi` có trạng thái `STARTED`; Database Audit Specification bật `USER_DEFINED_AUDIT_GROUP` với `SUCCESS AND FAILURE`; trigger `trg_DangKyTinChi_Audit` đang bật (`is_disabled = 0`).
- Audit ghi ra file tại `C:\\SQLServerAudit\\`; kích thước file tại thời điểm kiểm tra là 8.192 byte. Cấu hình `on_failure = CONTINUE`, do đó cần phân biệt Audit đang chạy với bảo đảm không mất sự kiện nếu xảy ra lỗi ghi.
- Đã cập nhật generator benchmark: tạo trước 10.000 cặp sinh viên/lớp vào bảng tạm, sau đó chèn đăng ký theo lô 5 dòng/lệnh để trigger tạo sự kiện Audit nhỏ hơn giới hạn 4.000 ký tự. Cách chia lô giảm rủi ro payload bị cắt; vẫn cần kiểm tra file Audit và số lượng dữ liệu sau khi người dùng thực thi.
- **Generator vẫn CHƯA chạy trên SQL Server.** Chưa có xác nhận 100.000 sinh viên, 10.000 đăng ký hay tính toàn vẹn Audit thực tế.


## 14. Cập nhật ngày 26/12/2026 – xác minh benchmark và tối ưu Q09

- Người dùng đã chạy bộ đo Q06, Q09, Q11 trên database thử nghiệm `QuanLyDaoTaoTinChi_Benchmark`, có bật Actual Execution Plan và `STATISTICS IO/TIME`.
- Xác nhận bộ dữ liệu: 100.003 SinhVien tổng cộng (100.000 SV benchmark), 10.000 DangKyTinChi benchmark, 286 LopTinChi benchmark; 7 nonclustered indexes được kiểm tra đang bật.
- Q06: trước index 43 logical reads, CPU 31 ms, elapsed 63 ms; sau index đo hai lần lần lượt 806/78 ms và 693/73 ms (CPU đều 31–32 ms). Kết quả hiện tại không chứng minh Q06 được cải thiện bởi index.
- Q11: 7 logical reads trước index và 7 sau index; elapsed 13 ms trước, 134–140 ms sau. Không có bằng chứng logical reads được cải thiện.
- Q09: các lần đo học kỳ 1 ban đầu không phù hợp vì học kỳ 1 không có đăng ký benchmark; chẩn đoán cho thấy 10.004 đăng ký hợp lệ thuộc học kỳ 3. Đã chạy lại so sánh scalar UDF và CTE cùng database, cùng học kỳ 3.
- Q09 scalar UDF: 242.058 logical reads, CPU 594 ms, elapsed 1.043 ms. Q09 CTE: 2.740 logical reads, CPU 188 ms, elapsed 589 ms. Logical reads giảm khoảng 98,87%; CPU giảm khoảng 68,35%; elapsed giảm khoảng 43,53% trong lần đo đã cung cấp.
- Kiểm tra tương đương toàn bộ sinh viên hoạt động: 100.003 dòng từ cách cũ, 100.003 dòng từ CTE, 0 kết quả sai khác. Giữ nguyên hàm scalar trong database; CTE mới chỉ là phương án tối ưu truy vấn Q09, chưa thay đổi hàm dùng chung.
- Đã cập nhật [database/performance/README.md](../database/performance/README.md) với số liệu, điều kiện so sánh, giới hạn và kết luận thận trọng. Không tuyên bố mọi index đều cải thiện hiệu năng.
- Việc còn lại: lưu ảnh Actual Execution Plan/Messages làm minh chứng, lặp thêm phép đo nếu cần độ tin cậy cao hơn, rà soát nơi gọi hàm scalar trước khi cân nhắc thay đổi mã ứng dụng.

## 15. Cập nhật ngày 28/12/2026 – xác minh trực tiếp SQL Server và kiểm kê Java

**Phương pháp:** kết nối SQL Server bằng Windows Authentication, đọc catalog và kiểm đếm dữ liệu tổng hợp trên hai database. Chạy bộ [23 smoke assertions](../database/tests/01-kiem-tra-cau-truc-va-toan-ven.sql) trên `QuanLyDaoTaoTinChi_Benchmark` bằng bản sao đã bỏ lệnh USE cố định và kiểm tra đúng tên database trước khi chạy. Không thay đổi dữ liệu nghiệp vụ, schema, cấu hình hoặc mã nguồn Java.

| Hạng mục | Database chính | Benchmark |
|---|---:|---:|
| Bảng nghiệp vụ | 19 | 19 |
| Khóa ngoại | 26 | 26 |
| Views / functions / procedures | 4 / 2 / 4 | 4 / 2 / 4 |
| Trigger đang bật | 3/3 | 3/3 |
| Index bổ sung đang bật | 7/7 | 7/7 |
| Database role theo script | 0/5 | 0/5 |
| Database Audit Specification | Bật | Bật |
| Sinh viên tổng / benchmark | 100.003 / 100.000 | 100.003 / 100.000 |
| Lớp tín chỉ tổng / benchmark | 290 / 286 | 290 / 286 |
| Đăng ký tổng / thuộc lớp benchmark | 10.005 / 10.000 | 10.005 / 10.000 |

Server Audit `Audit_QuanLyDaoTaoTinChi`: STARTED. Hai database có số lượng dữ liệu tổng hợp giống nhau, kể cả dữ liệu benchmark; chưa thực hiện dọn dữ liệu hoặc kết luận chúng giống nhau hoàn toàn.

**Kết quả smoke test:** 22/23 PASS (95,65% của bộ kiểm tra SQL, không phải tỷ lệ hoàn thành đồ án). Nhóm cấu trúc 6/6; SQL objects và index 5/5; audit specification 1/1; toàn vẹn dữ liệu 10/10. Assertion số 12 thất bại: 0/5 role theo tên quy định. Cần xác minh và triển khai script phân quyền, sau đó kiểm thử quyền thực tế theo principal. Smoke test không thay thế kiểm thử nghiệp vụ, kiểm thử đồng thời, sự kiện audit hoặc 15 kiểm thử tự động tầng dữ liệu.

**Ứng dụng:** tìm thấy dự án NetBeans Maven cục bộ có pom.xml và ba lớp nguồn: QuanLyDaoTaoTinChi.java, TestConnection.java, util/DBConnection.java. Chưa kiểm tra nội dung, build hoặc sáu luồng nghiệp vụ đầu-cuối; mã nguồn Java vẫn chưa có trên nhánh main. Không đưa thông tin máy cá nhân hoặc bí mật lên repository.

**Ưu tiên tiếp theo:** khắc phục và kiểm chứng phân quyền trên database thử nghiệm, kiểm thử nghiệp vụ/đồng thời/audit/restore theo yêu cầu, hoàn thiện từ điển dữ liệu và báo cáo, sau đó kiểm kê và triển khai ứng dụng Java theo phạm vi giảng viên chấp thuận. Chưa chạy lại benchmark Q09 vì đã có kết quả đo ngày 26/12.

## 16. Cập nhật ngày 28/12/2026 – triển khai và kiểm thử phân quyền trên Benchmark

- Triển khai đúng [script phân quyền](../database/security/01-roles-permissions.sql) (blob `051eb9c5b70999d0c4d2898c29ed7d9b02bdcb42`) trên `QuanLyDaoTaoTinChi_Benchmark`; bỏ USE cố định, kiểm tra DB_NAME(), dùng transaction và rollback nếu lỗi. Không sửa database chính.
- Đã xác minh 5 role và 96 quyền trực tiếp; đối chiếu hai chiều với script: 0 quyền thiếu, 0 quyền thừa. Kiểm thử qua 5 user thử nghiệm WITHOUT LOGIN; rollback sau kiểm tra, còn 0 user thử nghiệm và 0 thành viên của các role.

| Role | Số quyền trực tiếp | Ca kiểm tra đạt |
|---|---:|---:|
| role_quan_tri | 81 | 11/11 |
| role_dao_tao | 6 | 11/11 |
| role_giang_vien | 1 | 11/11 |
| role_sinh_vien | 1 | 11/11 |
| role_ung_dung | 7 | 11/11 |
| **Tổng** | **96** | **55/55** |

Quyền thực tế được xác minh qua SELECT TOP(0) và HAS_PERMS_BY_NAME; 4 thử nghiệm đọc bảng TaiKhoan không được phép trả lỗi 229. Các kiểm tra EXECUTE chỉ xác minh quyền, không gọi thủ tục ghi dữ liệu. Đã kiểm tra cả quyền được phép và không được phép; không tự bổ sung quyền ngoài script.

Kết quả: smoke test trên Benchmark **23/23 PASS**, mục 12 trước đó FAIL nay PASS. Database chính vẫn **0/5 role**, không thay đổi dữ liệu nghiệp vụ hay tài khoản thật. Hạng mục phân quyền trên Benchmark đã có kết quả kiểm tra; chưa chứng minh kết nối Java dùng principal ứng dụng tối thiểu quyền hoặc kiểm soát dữ liệu cá nhân đầu-cuối. Tiếp theo: kiểm thử hành vi procedure, đồng thời, audit event và phục hồi trên môi trường thử nghiệm.

## 17. Cập nhật ngày 28/12/2026 – kiểm thử procedure, đồng thời và Audit

- Đối chiếu 4 procedure và 3 trigger trên Benchmark với script 03–05: cả 7 định nghĩa khớp sau chuẩn hóa.
- 11/11 ca nghiệp vụ đạt: đăng ký/hủy, đăng ký trùng/hết chỗ, hủy không thuộc tài khoản, lập hóa đơn/snapshot, hóa đơn trùng, thanh toán thiếu/đủ/lần hai, trigger bảo vệ giao dịch.
- Tái hiện bằng hai phiên SQL độc lập: phương án check-then-INSERT trực tiếp không khóa có 2 đăng ký cho 1 chỗ; `sp_DangKyTinChi` chỉ cho 1, phiên còn lại chờ khóa và lỗi 51007. Đây là thử nghiệm có kiểm soát, không phải kiểm thử tải lớn.
- Đọc file Audit: xác nhận 6 sự kiện event 1201 thành công cho 4 ID đăng ký fixture: 4 INSERT, 1 UPDATE, 1 DELETE chứa 4 ID.
- Dọn 0 dòng fixture còn lại, số dòng cả 19 bảng trước/sau khớp; IDENTITY và bản ghi Audit được giữ theo cơ chế SQL Server. Smoke test sau dọn dẹp: 23/23 PASS. Không thay đổi database chính.
- [Bảng kết quả kiểm thử SQL ngày 28/12](bao-cao/ket-qua-kiem-thu-sql-2026-12-28.md) tổng hợp minh chứng; chưa lưu transcript gốc.
- Cần xử lý TODO kiểm tra học phần tiên quyết trong procedure đăng ký theo quy tắc được nhóm/giảng viên xác nhận; còn kiểm thử phục hồi, ứng dụng, automated tests và migration/Docker. Không yêu cầu chạy lại những ca đã có kết quả nếu không cần tái lập minh chứng.

## 18. Cập nhật ngày 28/12/2026 – triển khai điều kiện học phần tiên quyết

- Đã duyệt quy tắc mô phỏng BR06: Mỗi học phần tiên quyết trực tiếp phải có ít nhất một đăng ký hợp lệ (DANG_KY), điểm tổng kết ≥ 4,00/10 ở học kỳ đã kết thúc trước ngày bắt đầu học kỳ đích và không muộn hơn ngày hiện tại. Đăng ký đã hủy, điểm NULL, điểm dưới 4,00 hoặc kết quả cùng kỳ/tương lai không được tính; nếu học lại, một lần đạt hợp lệ là đủ. Đây là quy tắc mô phỏng đã được người dùng duyệt ngày 28/12/2026, không thay thế toàn bộ quy chế và ngoại lệ của trường.
- Cập nhật duy nhất `sp_DangKyTinChi` trên Benchmark và file `database/programmability/03-procedures-dang-ky-hoc-phi.sql`; không thay đổi procedure hủy, schema, khóa, role hoặc database chính. Mã lỗi mới 51010.
- 14/14 ca kiểm thử tiên quyết PASS; 5 trường hợp hợp lệ tạo đúng một đăng ký, 9 trường hợp từ chối trả 51010 và không chèn dòng. Hồi quy tranh chấp chỗ cuối vẫn 1/1, phiên còn lại chờ LCK_M_U và trả 51007.
- Xác minh định nghĩa khớp bản duyệt, quyền EXECUTE còn nguyên, 5 role và smoke test 23/23 PASS. Không còn fixture; số dòng 19 bảng không đổi. Identity/Audit giữ theo cơ chế SQL Server.
- Chi tiết tại [bảng kết quả](bao-cao/ket-qua-kiem-thu-sql-2026-12-28.md). Cần kiểm tra thêm trùng lịch nếu chưa có ca thực nghiệm, phục hồi, ứng dụng và kiểm thử tự động.

## 19. Cập nhật ngày 28/12/2026 – trùng lịch và phục hồi sau xóa nhầm

- Kiểm thử `sp_DangKyTinChi` trên Benchmark: 6/6 ca trùng lịch PASS, gồm hai ca bị chặn 51008 và bốn ca hợp lệ được đăng ký. Rollback/dọn sạch fixture, số dòng cả 19 bảng không đổi; 23/23 smoke test PASS.
- Demo backup/restore trên database fixture riêng rất nhỏ: full COPY_ONLY + CHECKSUM, VERIFYONLY, FILELISTONLY, xóa một marker (1 → 0), restore sang database tên mới với MOVE, marker phục hồi (0 → 1), DB ONLINE, DBCC CHECKDB không báo lỗi. Backup khoảng 3,46 MiB; hai DB và backup tổng khoảng 35,46 MiB; đã xóa đúng các DB/file thử nghiệm sau khi xác minh. Không backup/restore DB đồ án lớn hoặc thay đổi database chính.
- [Kịch bản tái lập demo](../database/backup/01-demo-sao-luu-phuc-hoi.sql) được soạn theo các bước thực tế đã chạy, có guard và cấu hình đường dẫn/dung lượng; wrapper chưa chạy lại toàn bộ để tránh phát sinh thêm tệp trên ổ đĩa đang gần đầy. [Chi tiết số liệu](bao-cao/ket-qua-kiem-thu-sql-2026-12-28.md).
- Ba nghiệp vụ trọng tâm (tiên quyết, trùng lịch, chống vượt sĩ số đồng thời) đã có ca đại diện được kiểm thử trên Benchmark. Tiếp theo ưu tiên nội dung báo cáo/từ điển dữ liệu, minh chứng hiệu năng còn thiếu, migration và tích hợp Java; các test nguyên bản tầng dữ liệu ứng dụng vẫn chưa hoàn thành.

## 20. Cập nhật ngày 28/12/2026 – bản thảo 0.2 và từ điển dữ liệu

- Đã biên tập trực tiếp [bản thảo báo cáo 0.2](bao-cao/ban-thao-noi-dung-co-the-hoan-thien-truoc.md) theo 8 chương của slide. Chương 1–6 cập nhật phân tích/thiết kế, cài đặt SQL, kết quả kiểm thử, tối ưu Q09, đồng thời và phục hồi. Chương 7 về Java và chương 8 còn bổ sung; chưa dàn trang Word/PDF, trạng thái CHỜ DUYỆT.
- Tạo [Phụ lục A – Từ điển dữ liệu](bao-cao/phu-luc-a-tu-dien-du-lieu.md) từ DDL và ERD đã duyệt: đầy đủ 19 bảng, 116 cột, kiểu, ràng buộc, ý nghĩa và ví dụ giả lập. Không thay đổi schema.
- Đọc trực tiếp catalog SQL Server: cả database chính và Benchmark ONLINE, 19/19 bảng, 116/116 tên/kiểu/nullability (18 NULL), 17/17 IDENTITY(1,1), 4/4 DEFAULT SYSDATETIME(), 19/19 PK, 14/14 UQ, 21/21 CHECK, 26/26 FK, 3/3 filtered unique index. 26 FK NO ACTION, 21 CHECK và FK đều bật/trusted; index hỗ trợ khóa và điều kiện lọc khớp trong phạm vi kiểm tra. Không truy vấn dữ liệu nghiệp vụ hoặc chạy lại test nặng.
- Đồng bộ README và ma trận yêu cầu; giữ các trạng thái lịch sử để truy vết. Còn cần nhóm duyệt bản thảo/phụ lục, hình ERD, minh chứng plan 3 truy vấn chậm, Java, migration/test tự động/Docker, phân công, sản phẩm nộp cuối. Không tự gắn tỷ lệ hoàn thành toàn đồ án từ số ca SQL.

## 21. Cập nhật ngày 28/12/2026 – nền tảng Java Maven/JDBC

- Rà soát dự án NetBeans thực tế: NetBeans 31, Maven đi kèm 3.9.16, JDK 26.0.2.1 dùng build (PATH mặc định Java 17.0.12), POM release 26, Microsoft JDBC 13.6.3.jre11. Ba lớp ban đầu (main Hello World, TestConnection, DBConnection); chưa có Swing GUI, DAO/service, BCrypt hoặc automated tests.
- Đã chuẩn hóa POM XML, giữ phiên bản công nghệ và API DBConnection.getConnection(), đưa cấu hình qua biến môi trường, chuyển database mặc định sang Benchmark. TLS bật, chỉ profile Windows localhost/SQLEXPRESS local dev tin chứng chỉ không xác minh; strict dùng chứng chỉ được JVM tin cậy. Không đưa password/secret vào mã nguồn.
- TestConnection chuyển sang kiểm tra tên database, phiên bản và metadata bảo mật, báo exit khác 0 khi sai. Build Maven offline và biên dịch mới 3 lớp PASS; kết nối Benchmark PASS/exit 0; xác thực cấu hình sai và kết nối master đều bị từ chối đúng/exit 1.
- Kiểm tra metadata của kết nối phát triển: SQL Server Windows-only (IsIntegratedSecurityOnly=1), sysadmin=1, db_owner=1, role_ung_dung có 0 thành viên. Không coi đây là principal ứng dụng tối thiểu quyền; không thay đổi mode, login, role hoặc database trong bước này. Cần chốt cách cấp principal riêng, thiết kế đường xác thực BCrypt phù hợp trước khi gọi nghiệp vụ như tài khoản ứng dụng.
- Đồng bộ bản mã nguồn nền tảng tại [app/](../app/) và hướng dẫn [app/README.md](../app/README.md); không đưa target, tệp IDE cá nhân hoặc .env thật lên repo. Chưa xác minh thao tác Run GUI NetBeans, chưa có 6 nghiệp vụ chạy đầu-cuối/15 test.

## 22. Cập nhật ngày 28/12/2026 – điều kiện triển khai principal Java

- Người dùng chấp thuận Mixed Mode và login riêng chỉ cho Benchmark, không bật sa hoặc thay đổi kết nối mạng. Kiểm tra trước thay đổi: SQL Server vẫn Windows-only, sa vô hiệu, hai database ONLINE, role_ung_dung tồn tại; không có giao dịch/yêu cầu nghiệp vụ đang hoạt động.
- Dừng trước khi thay đổi vì phiên Windows chạy tác vụ không có quyền START/STOP dịch vụ SQLEXPRESS (Access denied). Kiểm tra TLS strict cũng không tin cậy chuỗi chứng chỉ hiện tại.
- Chưa thay đổi mode/registry, chưa restart, chưa tạo login, user, mật khẩu hoặc quyền mới. Không có gián đoạn. Cần người quản trị máy thực hiện bước đổi mode và restart; sau đó xác minh login tối thiểu quyền và phương án chứng chỉ trước khi tích hợp GUI. Không dùng tài khoản sysadmin làm principal ứng dụng.

## 23. Cập nhật ngày 29/12/2026 – xác minh Mixed Mode sau restart

- Người dùng đã đổi chế độ xác thực và khởi động lại dịch vụ. Kiểm tra trực tiếp xác nhận IsIntegratedSecurityOnly=0 (Mixed Mode), sa vẫn vô hiệu hóa, cả hai database ONLINE, SQL Server Audit hoạt động, trigger và role_ung_dung còn nguyên.
- Thử kết nối xác minh chứng chỉ TLS bằng SqlClient và JDBC: không thành công vì chứng chỉ tự sinh của instance chưa có chuỗi tin cậy. Chưa cấu hình chứng chỉ hoặc nới ngoại lệ xác minh TLS; không thay đổi mạng hoặc cấu hình hệ thống.
- Chưa tạo principal ứng dụng hoặc lưu mật khẩu; chưa chứng minh kết nối Java quyền tối thiểu. Cần quyết định phương án TLS cho môi trường thử nghiệm và kiểm tra quyền từ phiên JDBC thực tế. Không có thay đổi dữ liệu nghiệp vụ hay mã nguồn trong bước xác minh này.

## 24. Cập nhật ngày 29/12/2026 – sơ đồ Use Case và giải thích

- Bổ sung [sơ đồ và giải thích Use Case](bao-cao/so-do-use-case-va-giai-thich.md) theo đặc tả đã duyệt, 3 tác nhân, 21 Use Case duy nhất và 16 BR tham chiếu. Bản ảnh SVG chia ba góc nhìn; kèm tệp nguồn PlantUML tổng thể, không bổ sung chức năng mới.
- Chèn liên kết vào chương 2 bản thảo và ma trận yêu cầu. Giải thích tác nhân, toàn bộ chức năng, tiền điều kiện, luồng/ngoại lệ trọng tâm; phân biệt thiết kế với kết quả ứng dụng chưa chạy. CHỜ DUYỆT trình bày.
- Thứ tự thực hiện tiếp theo theo yêu cầu: hoàn thiện SQL, Java Swing, kiểm thử đúng ngưỡng tối thiểu của K75 và ổn định sản phẩm; dùng minh chứng đã có, không lặp lại các ca không cần thiết.

## 25. Cập nhật ngày 29/12/2026 – hoàn thiện minh chứng SQL, Swing và migration

- Đã đo Q09, Q10, Q22 trên Benchmark học kỳ 3 cùng dữ liệu/index, 0 sai khác; Q09 reads 242.058 → 2.740, Q10 31.981 → 1.987, Q22 elapsed 27.430 → 310 ms (reads 1.932 → 2.635). Đã lưu 6 actual plan, script tái lập và giới hạn tại [hiệu năng](../database/performance/README.md). Không coi Q06/Q11 là cải thiện.
- Flyway 11.8.2 dựng mới 10/10 migration ở database QA, 19 bảng dbo, 19 PK/26 FK, 3 trigger, 5 role, audit specification bật; seed nhỏ có hóa đơn 600.000 đồng, chạy lần hai không pending và không trùng, QA đã dọn. V10 thêm 7 procedure và 7 EXECUTE grants để Swing đọc/nhập điểm/đăng nhập đúng quyền. Không replay V1–V9 lên Benchmark; chỉ triển khai V10 riêng.
- Java Swing tích hợp NetBeans/JDK26; Maven BUILD SUCCESS, cửa sổ login mở được. 15/15 JUnit trên SQL Server QA thật, 0 lỗi/skip, 21,37 giây. Chưa kiểm chứng Testcontainers.
- Login riêng Benchmark theo chấp thuận: CHECK_POLICY bật, sysadmin=0, db_owner=0, role_ung_dung=1, 14 quyền trực tiếp, 13/13 EXECUTE; SELECT TaiKhoan từ chối 229, DB chính từ chối 916. TLS mã hóa, ngoại lệ bỏ xác minh chứng chỉ chỉ localhost/Benchmark trong profile local; strict mặc định. Ba role demo đăng nhập BCrypt thật, 6/6 luồng UC13/14/15/17/19/20 thật qua DAO/service, chưa thao tác đủ 6 luồng trên GUI. Rollback các thao tác kiểm thử, giữ bộ fixture demo nhỏ; không thay đổi database chính.
- Mã và minh chứng đã đồng bộ [b28a4bd](https://github.com/NgoTuanDat1126/quan-ly-dao-tao-tin-chi/commit/b28a4bdc729a3cfacf45caaf25f8bf5a5a0b1faa), kiểm tra 38/38 file. [Bảng kết quả](bao-cao/ket-qua-kiem-thu-ung-dung-2026-12-29.md); bản thảo 0.3 đã biên tập chương 5, 7, 8, chưa xuất Word/PDF. Còn diễn tập GUI, Docker/Testcontainers, đối chiếu ORM/OpenAPI, ERD cuối, phân công và khai báo AI, slide/video/PDF/tag final.

## 26. Cập nhật ngày 29/12/2026 – hoàn thiện trải nghiệm demo V11

- Người dùng phản ánh giảng viên không nhập được điểm và khó tìm mã sinh viên. Kiểm tra thực tế: lớp demo đang có 0 đăng ký hoạt động do đăng ký của sinh viên đã hủy; không nới quy tắc chỉ nhập cho đăng ký DANG_KY. Xác định mã sinh viên khác tên đăng nhập.
- Cải tiến Swing: bộ lọc lớp theo chuỗi, giảng viên tự tải danh sách khi chọn lớp (tự chọn nếu có một lớp), hiển thị rõ trạng thái lớp trống; quản trị tự tải danh sách giới hạn 50 sinh viên, hiển thị mã SV và tài khoản, tìm chính xác hoặc một phần mã/tài khoản. V11 ALTER đúng usp_TimSinhVien, không thêm bảng/quyền, không sửa dữ liệu nghiệp vụ hoặc database chính.
- Maven JDK26 compile PASS; kiểm tra JDBC riêng: danh sách trống và tìm một phần 50 dòng giới hạn, tìm đúng mã hoặc tài khoản 1 dòng; tài khoản không phải quản trị bị chặn 51307. Flyway 11/11 dựng sạch (1,103 s), lần hai không pending, 19 bảng/19 PK/26 FK/3 trigger/5 role/Audit/seed và kiểm tra quyền PASS, dọn QA 0. Chưa chạy lại 15 JUnit V10 hoặc đủ thao tác GUI mới.

## 27. Cập nhật ngày 30/12/2026 – diễn tập V11 với người dùng

- Người dùng tiếp tục diễn tập theo hướng dẫn trên ứng dụng. Đối chiếu độc lập chỉ đọc SQL Server Benchmark: một đăng ký đã hủy, một đăng ký hoạt động có điểm tổng kết 8,00; sau bước học phí, một hóa đơn tổng 600.000 đồng, một chi tiết, một thanh toán, trạng thái DA_THANH_TOAN. Các bước đăng ký lại, nhập điểm, lập hóa đơn và thanh toán có kết quả dữ liệu phù hợp.
- Sáu luồng đã PASS ở tầng DAO/service ngày 29/12; diễn tập tương tác có kết quả ghi nhận phù hợp ở CSDL, không trực tiếp quan sát/chụp màn hình hoặc xác nhận riêng các thao tác đọc trên GUI. Không sửa dữ liệu trong lượt đối chiếu, giữ dữ liệu demo giả lập. Cần nhóm tự ghi hình lần trình diễn cuối; Docker/Testcontainers, ORM/OpenAPI, ERD và sản phẩm nộp vẫn còn.

## 28. Cập nhật ngày 30/12/2026 – xác nhận công nghệ ứng dụng

- Theo xác nhận của thành viên nhóm ngày 30/12/2026, giảng viên đã chấp thuận Java Swing/JDBC thay cho yêu cầu ORM và OpenAPI/Swagger. Không cần thay đổi stack để đáp ứng hai tiêu chí này theo phạm vi được chấp thuận. JDBC không phải ORM; ứng dụng hiện không có OpenAPI/Swagger. Chưa lưu văn bản/ảnh xác nhận của giảng viên trong repo; nếu có, nhóm bổ sung làm minh chứng. Không suy rộng chấp thuận sang Docker Compose, Testcontainers hoặc tiêu chí đề tài riêng.
- Bản thảo Word đã dàn 40 trang (bìa, mục lục, 8 chương, Use Case, 16 BR, từ điển dữ liệu 19 bảng/116 cột, phân công và khai báo AI); nhóm rà soát nội dung và điền thông tin còn trống trước khi chốt PDF. Hình ERD cuối, ảnh/video demo, Docker/Testcontainers và phân công thực tế vẫn còn.

## 29. Cập nhật ngày 30/12/2026 – mã nghiệp vụ demo dễ đọc

- Chuẩn hóa mã nghiệp vụ của đúng 6 bản ghi thuộc bộ demo riêng trên Benchmark: mã sinh viên/giảng viên/học phần theo mẫu SV001/GV001/HP001, nhóm lớp 001A, nhãn kỳ HK2-DEMO, nhóm học phần CO_SO_NGANH và đơn giá tương ứng. Thực hiện trong một transaction có kiểm tra trùng mã, đúng phạm vi fixture và rollback nếu vi phạm; giữ toàn bộ PK/FK, dữ liệu đăng ký, điểm, hóa đơn, thanh toán và tài khoản.
- Kiểm tra sau cập nhật: tìm mã SV mới qua usp_TimSinhVien đúng 1 sinh viên, view lớp có mã nhóm mới, tài khoản giữ nguyên, điểm 8,00, hóa đơn/thanh toán 600.000 đồng vẫn hợp lệ, fn_HocPhiDuKien 600.000 đồng. Benchmark vẫn 100.000 sinh viên SVSEED và 10.000 đăng ký nhóm SEED-BENCH. Không sửa database chính hay danh mục dùng chung. Đây là thay đổi dữ liệu demo cục bộ, không thay schema/migration; không công khai tài khoản, thông tin đăng nhập hoặc định danh nội bộ của fixture.

## 30. Cập nhật ngày 30/12/2026 – mã thân thiện trên Swing

- Tách dữ liệu hiển thị khỏi Rows gốc: cột mã lớp lấy nhóm lớp, mã học kỳ lấy nhãn kỳ; lịch sử cá nhân hiện DK001, DK002... theo thứ tự ID tăng dần (không phải mã khóa duy nhất toàn hệ thống). Dữ liệu gốc và thứ tự ánh xạ hàng giữ nguyên để đăng ký/hủy, nhập điểm, lập và thanh toán hóa đơn; xử lý cả khi người dùng sắp xếp/lọc bảng. Ẩn ID kỹ thuật dư thừa của sinh viên/đăng ký trên màn hình liên quan. Danh mục mặc định ẩn các nhóm SEED-BENCH-, có tùy chọn Hiện benchmark; không xóa/đổi dữ liệu SQL hoặc quyền.
- Maven JDK26 compile 6 lớp PASS. Probe chỉ đọc qua JDBC principal thật xác minh 8/8: mã lớp/kỳ, nhận diện 286 lớp benchmark, số thứ tự lịch sử cá nhân, ánh xạ lớp/kỳ của lịch sử, ánh xạ hàng đã sắp xếp về ID gốc, lớp giảng viên, roster đã ẩn ID kỹ thuật, tìm sinh viên quản trị, hóa đơn vẫn đã thanh toán. Không chạy lại 15 JUnit; chưa thao tác trực tiếp trên cửa sổ mới.

## 31. Cập nhật ngày 30/12/2026 – hoàn thiện bộ demo và Swing V12

- V12 ALTER hai procedure đăng nhập/tìm sinh viên, bổ sung mã và tên hồ sơ cho phiên đăng nhập, mặc định loại sinh viên SVSEED khỏi danh sách và tùy chọn hiện benchmark; giữ kiểm tra quyền và EXECUTE, không thêm/sửa bảng, PK/FK. Ô Hiện benchmark áp dụng cả lớp và sinh viên. Bảng hiển thị mã nghiệp vụ, ngày dd/MM/yyyy, tiền định dạng tiếng Việt, điểm hai chữ số thập phân, trạng thái tiếng Việt; thao tác ghi vẫn dùng giá trị/ID gốc.
- Mở rộng đúng bộ demo cục bộ: 5 sinh viên, 2 giảng viên, 4 lớp, 2 học kỳ mã có quy luật, 2 học phần, 2 phòng, 4 lịch học và 4 đăng ký mẫu mới qua stored procedure. Giữ nguyên các tài khoản cũ và thêm 5 tài khoản demo BCrypt riêng với tên không xung đột. Một học kỳ mới chưa có hóa đơn, sinh viên demo chính chưa đăng ký; phù hợp diễn tập đăng ký/hủy, nhập điểm, tính phí và thanh toán. Hóa đơn cũ 600.000 đồng và điểm 8,00 được bảo toàn; 100.000 sinh viên/10.000 đăng ký benchmark giữ nguyên, không sửa database chính. Không đưa mật khẩu, hash hoặc định danh nội bộ lên repo.
- Maven JDK26 compile PASS; Flyway V1–V12 dựng sạch 12/12 (0,865 s), lần hai up to date, xác minh 19 bảng/19 PK/26 FK/3 trigger/5 role/Audit/seed và kiểm tra API/opt-in benchmark PASS, dọn QA 0. Probe JDBC thật 9/9 PASS: 8 tài khoản (3 cũ + 5 mới), hồ sơ, tra cứu 5 sinh viên demo, toggle benchmark, 4 lớp demo/286 benchmark, lịch sử/định dạng, hóa đơn đã thanh toán, danh sách lớp và quyền quản trị. Chưa có xác nhận đầy đủ thao tác GUI của bản V12.
- Chạy lại đúng bộ DataTest 15 ca trên SQL Server QA V12: 15/15 PASS, 0 lỗi, 0 skip, 26,709 giây; runner dựng sạch và dọn DB riêng thành công. Đây là kiểm thử DB thật cục bộ, chưa phải Testcontainers.

## 32. Cập nhật ngày 30/12/2026 – slide bảo vệ (bản thảo)

- Đã soạn 15 slide theo 8 chương, gồm hình Use Case gốc, bảng nhóm 19 bảng, kết quả tối ưu/đồng thời/bảo mật, kiến trúc và kịch bản demo V12. Có ghi chú trình bày và nguồn mỗi slide, đã kiểm tra hiển thị 15 slide. Bản slide lưu để nhóm duyệt, chưa phải bản nộp cuối; [dàn ý và phân bổ thời gian](bao-cao/ke-hoach-slide-bao-ve.md) đã lưu trong repo.
- Còn điền tên nhóm/GVHD, bổ sung hình ERD chính thức, ảnh/video demo, kết quả chạy Q01–Q22, Docker/Testcontainers và các minh chứng cuối. Không công khai link tài liệu cá nhân của nhóm.
- Sau phản hồi của người dùng, đã biên tập slide bằng tiếng Việt dễ đọc hơn, giải thích thuật ngữ chính và bổ sung ghi chú chuyên môn để chuẩn bị vấn đáp. Giữ nguyên 15 slide, số liệu, bảng và sơ đồ.
