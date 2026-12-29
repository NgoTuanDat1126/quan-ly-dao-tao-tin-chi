# Ma trận đối chiếu yêu cầu đồ án và minh chứng

**Ngày cập nhật:** 30/12/2026  
**Mục đích:** Giúp nhóm và giảng viên phân biệt sản phẩm đã xây dựng, nội dung đã được xác nhận chạy, và hạng mục còn thiếu minh chứng.  
**Nguồn tiêu chí:** `docs/00-yeu-cau-do-an.md` (chuyển đổi từ slide đồ án do nhóm cung cấp).

> Trạng thái trong bảng không thay thế nghiệm thu. “Đã soạn” nghĩa là có tệp/mã nguồn trong repository, không đồng nghĩa đã chạy thành công.

## 1. Phân tích và thiết kế

| Mã | Tiêu chí | Hiện trạng có căn cứ | Trạng thái | Minh chứng / việc còn lại |
|---|---|---|---|---|
| A01 | ≥3 tác nhân, ≥15 Use Case, ≥10 BR | 3 tác nhân, 21 UC, 16 BR; đã có sơ đồ và giải thích từ đặc tả | Đạt về số lượng tài liệu; CHỜ DUYỆT trình bày | [Sơ đồ và giải thích](so-do-use-case-va-giai-thich.md); rà soát truy vết UC–BR |
| A02 | ERD ≥10 thực thể; có 1–1, 1–n, n–n và yếu/phân cấp | Thiết kế 19 bảng đã được người dùng duyệt | Đã duyệt thiết kế; cần đối chiếu tiêu chí thực thể yếu/phân cấp | `docs/02-thiet-ke-ERD.md`; cần ảnh ERD và chú giải quan hệ |
| A03 | Mọi bảng 3NF; chứng minh FD ≥3 bảng | Có bản phân tích v0.1, chứng minh nhiều bảng tiêu biểu | Bản nháp cần rà soát | `docs/03-phan-tich-chuan-hoa-3nf.md`; đối chiếu từng FD với DDL |
| A04 | Phi chuẩn hóa phải có lý do và cách giữ nhất quán | Có giải thích các snapshot/dữ liệu dẫn xuất như tổng tiền hóa đơn | Đã có giải thích ban đầu | Cần hoàn thiện trong chương thiết kế và kiểm tra procedure/trigger |
| A05 | ≥12 bảng; PK/FK, ON DELETE/UPDATE, UNIQUE, CHECK, NOT NULL, DEFAULT | Catalog hai DB khớp DDL: 19 bảng, 116 cột, 19 PK, 26 FK NO ACTION, 14 UQ, 21 CHECK, 4 DEFAULT, 3 filtered unique index | Đã xác minh schema và các thuộc tính catalog đã kiểm tra | [Phụ lục A](phu-luc-a-tu-dien-du-lieu.md); migration xem A06 |
| A06 | Migration tool | Flyway 11.8.2 V1–V12; dựng mới DB QA 12/12, 19 bảng dbo, chạy lần hai không pending | Đã kiểm chứng dựng sạch cục bộ | [Migration](../../database/migrations/README.md), [kết quả 29/12](ket-qua-kiem-thu-ung-dung-2026-12-29.md) |
| A07 | Từ điển dữ liệu mọi cột | Phụ lục A có 19 bảng, 116 cột: kiểu, ràng buộc, nghĩa và ví dụ; ERD/DDL/catalog khớp tên, kiểu, nullability | Đã biên tập và xác minh cấu trúc; CHỜ DUYỆT nội dung | [Từ điển dữ liệu](phu-luc-a-tu-dien-du-lieu.md) |

## 2. Dữ liệu, truy vấn và lập trình CSDL

| Mã | Tiêu chí | Hiện trạng có căn cứ | Trạng thái | Minh chứng / việc còn lại |
|---|---|---|---|---|
| B01 | ≥10.000 giao dịch và ≥100.000 dòng ở một bảng | 100.003 sinh viên, 10.005 đăng ký (10.000 benchmark), 286 lớp benchmark | Đạt về số lượng, đã kiểm đếm | `database/du-lieu-benchmark-100k-10k.sql`; mục 15 tài liệu tiến độ |
| B02 | ≥20 truy vấn nghiệp vụ | Có 22 truy vấn đã soạn | Đã soạn, chưa chạy xác minh | `database/queries/01-truy-van-nghiep-vu.sql`; lưu kết quả từng nhóm truy vấn |
| B03 | JOIN ≥3 bảng, OUTER JOIN, GROUP BY/HAVING, correlated subquery, CTE đệ quy, window, division/NOT EXISTS | Truy vấn hiện có các mẫu JOIN nhiều bảng, OUTER JOIN, HAVING, CTE đệ quy, window, NOT EXISTS | Đã có trong mã; cần rà soát ánh xạ từng yêu cầu và chạy | Tạo bảng truy vết query–kỹ thuật–câu hỏi nghiệp vụ |
| B04 | ≥3 VIEW, có view phân quyền | 4 view đã cài, kiểm tra đọc view đúng theo role trên Benchmark | Đạt số lượng, kiểm tra quyền cơ bản đạt | `database/programmability/01-views.sql`; kiểm tra phạm vi dữ liệu theo người dùng còn thiếu |
| B05 | ≥3 procedure, ≥2 function; tham số, lỗi, transaction | 4 procedure gốc + 7 V10 trên Benchmark, 2 function; ca SQL 28/12 và 15 kiểm tra SQL V10 đạt | Đã kiểm thử ca đại diện; chưa cập nhật database chính | [SQL 28/12](ket-qua-kiem-thu-sql-2026-12-28.md), [V10](../../database/migrations/sql/V10__swing.sql) |
| B06 | ≥2 trigger: nghiệp vụ và audit | 3 trigger đang bật; bảo vệ giao dịch thanh toán, snapshot hóa đơn và 6 event Audit 1201 được xác minh | Đã kiểm thử ca đại diện | [Kết quả 28/12](ket-qua-kiem-thu-sql-2026-12-28.md); chưa bao phủ mọi nghiệp vụ |
| B07 | ≥5 index; composite, covering/partial | 3 filtered unique indexes trong schema và 7 nonclustered indexes bổ sung đang bật | Đủ số lượng, đã đo một số truy vấn | `database/programmability/06-indexes.sql`; chưa chứng minh mọi index cải thiện |
| B08 | Đo ≥3 truy vấn chậm trước/sau tối ưu | Q09, Q10, Q22, 6 actual plan, 0 sai khác; Q09/Q10 giảm reads, Q22 giảm elapsed nhưng reads tăng | Đủ 3 cặp kế hoạch đã đo và lưu, trên cùng dữ liệu | [Số liệu và plan 29/12](../../database/performance/README.md) |

### 2.1. Truy vết kỹ thuật truy vấn trong bộ Q01–Q22

| Kỹ thuật theo yêu cầu | Truy vấn minh họa | Ghi chú |
|---|---|---|
| JOIN từ 3 bảng trở lên | Q02, Q08, Q12, Q14 | Q02 nối lớp tín chỉ, học phần, học kỳ, lịch học, phòng học |
| OUTER JOIN | Q06, Q13, Q16 | LEFT JOIN để giữ lớp/hóa đơn/học phần kể cả khi chưa có dòng liên quan |
| GROUP BY + HAVING | Q13 | Đối soát hóa đơn và tổng chi tiết |
| Truy vấn con tương quan | Q05, Q20, Q21 | Các EXISTS/NOT EXISTS tham chiếu dòng ngoài |
| CTE đệ quy | Q15 | Truy vết chuỗi học phần tiên quyết; có chống lặp đường dẫn |
| Window function | Q10 | DENSE_RANK xếp hạng tổng tín chỉ |
| NOT EXISTS | Q05, Q20, Q21 | Tìm sinh viên chưa đăng ký/học phần chưa mở và phép chia |
| Phép chia quan hệ / division | Q21 | Sinh viên đã đăng ký tất cả học phần bắt buộc được mở trong học kỳ |

**Lưu ý:** Đây là đối chiếu cấu trúc câu lệnh từ mã nguồn; chưa chứng minh truy vấn chạy đúng trên database hiện tại. Cần chạy với dữ liệu có tình huống đủ phong phú và lưu kết quả.

## 3. Giao dịch, bảo mật, ứng dụng và vận hành

| Mã | Tiêu chí | Hiện trạng có căn cứ | Trạng thái | Minh chứng / việc còn lại |
|---|---|---|---|---|
| C01 | Tái hiện lỗi đồng thời và khắc phục | Hai phiên: check-then-INSERT 2/1; sp_DangKyTinChi 1/1, một phiên lỗi 51007 | Đã tái hiện và kiểm chứng xử lý trên Benchmark | [Kết quả 28/12](ket-qua-kiem-thu-sql-2026-12-28.md) |
| C02 | Minh chứng k6/JMeter/hai phiên SQL | Hai kết nối SQL Server độc lập, phiên thứ hai chờ LCK_M_U | Đã thực thi hai phiên; cần lưu thêm transcript nếu yêu cầu | [Kết quả 28/12](ket-qua-kiem-thu-sql-2026-12-28.md), chưa thử tải lớn |
| C03 | ≥3 role; GRANT/REVOKE least privilege | 5 role, 55/55 kiểm tra 28/12; role_ung_dung có 14 grant trực tiếp sau V10 | Đã gán và thử principal thật trên Benchmark | [Minh chứng 29/12](ket-qua-kiem-thu-ung-dung-2026-12-29.md) |
| C04 | Ứng dụng không dùng tài khoản quản trị DB | JDBC login riêng, sysadmin=0, db_owner=0, role_ung_dung=1; TaiKhoan bị từ chối 229, DB chính bị từ chối 916 | Đã kiểm chứng trên Benchmark | [Minh chứng 29/12](ket-qua-kiem-thu-ung-dung-2026-12-29.md); TLS local-only exception, strict mặc định |
| C05 | Parameterized query; BCrypt/Argon2; secrets env | JDBC tham số hóa; BCrypt 3 vai trò xác minh thật; secret qua env tiến trình, DPAPI local, không commit | Đã xác minh luồng DAO/service cục bộ | [app/README-Swing.md](../../app/README-Swing.md); không phân phối shared credential |
| C06 | Backup/restore và demo phục hồi | Demo 1 → 0 → 1 trên fixture nhỏ; backup COPY_ONLY/CHECKSUM, VERIFYONLY, restore MOVE, CHECKDB không lỗi | Đã chứng minh quy trình phục hồi fixture; chưa backup/restore đầy đủ DB đồ án | [Kịch bản tái lập](../../database/backup/01-demo-sao-luu-phuc-hoi.sql), [kết quả](ket-qua-kiem-thu-sql-2026-12-28.md) |
| C07 | ≥6 nghiệp vụ đầu-cuối qua ORM; gọi procedure; OpenAPI/Swagger; UI | Swing login mở, 6/6 luồng UC13/14/15/17/19/20 qua DAO/service với JDBC thật; diễn tập tương tác có kết quả đăng ký/hủy, điểm, hóa đơn và thanh toán ở DB; V12 xác minh 9 điều kiện demo/hiển thị qua JDBC | Đã kiểm chứng tầng nghiệp vụ và kết quả ghi của diễn tập; chưa có ảnh/video hoặc xác nhận riêng thao tác đọc GUI; giảng viên chấp thuận Swing/JDBC thay ORM/OpenAPI theo xác nhận thành viên nhóm ngày 30/12 | [Kết quả](ket-qua-kiem-thu-ung-dung-2026-12-29.md) |
| C08 | ≥15 automated tests tầng dữ liệu trên DB thật (Testcontainers) | 15/15 JUnit SQL Server thật, gồm CHECK 0 tín chỉ; hồi quy V12 15/15, 0 lỗi/skip | Đủ số ca và DB thật cục bộ; chưa chạy Testcontainers | [Mã và hướng dẫn test](../../app/README-Swing.md) |
| C09 | Docker Compose dựng DB, migration, seed, app | Chưa có cấu hình hoàn chỉnh | Chưa đạt | Xây dựng và kiểm thử trên máy sạch |
| C10 | Repo, README, CONTRIBUTING, PR/reviewer, tag final | Có repository và README; chưa đủ toàn bộ quy trình release | Một phần | Bổ sung CONTRIBUTING, PR/reviewer, tag sau nghiệm thu |

## 4. Báo cáo và sản phẩm nộp

| Mã | Tiêu chí | Hiện trạng có căn cứ | Trạng thái | Minh chứng / việc còn lại |
|---|---|---|---|---|
| D01 | Báo cáo PDF 30–50 trang, đúng định dạng | Bản thảo 0.3 đủ 8 chương theo kết quả 28–29/12, chưa dàn trang | NHÁP/CHỜ DUYỆT | [Bản thảo](ban-thao-noi-dung-co-the-hoan-thien-truoc.md); bổ sung ảnh/video demo và định dạng |
| D02 | Phụ lục từ điển dữ liệu, phân công | Từ điển A đã có và đối chiếu catalog, chưa có phân công đã xác nhận | Một phần; chờ nhóm duyệt và bổ sung phân công | [Phụ lục A](phu-luc-a-tu-dien-du-lieu.md); xác nhận đóng góp thật của nhóm |
| D03 | Slide 15 phút | Chưa hoàn thành bản bảo vệ cuối | Chưa đạt | Soạn sau khi ứng dụng và báo cáo ổn định |
| D04 | Video demo ≤7 phút | Chưa có video demo hoàn chỉnh | Chưa đạt | Quay từ hệ thống chạy thực tế |
| D05 | Khai báo AI, nguồn mã/thư viện/dữ liệu | Có ghi chú yêu cầu trong tài liệu gốc; chưa có phụ lục hoàn chỉnh | Chưa đạt | Lập phụ lục minh bạch công cụ AI, nguồn thư viện và dữ liệu |

## 5. Checklist minh chứng thực tế cần thu thập

Kết quả kiểm tra trực tiếp ngày 28/12 được ghi tại [tiến độ đồ án, mục 15–21](../00-tien-do-do-an.md): E01–E07 có kết quả kiểm tra tổng hợp (23/23 smoke checks, 55/55 kiểm tra quyền, 11/11 ca nghiệp vụ, 14/14 ca tiên quyết, 6/6 ca trùng lịch, hai phiên đồng thời, 6 sự kiện Audit); xem [bảng kết quả](ket-qua-kiem-thu-sql-2026-12-28.md). E08 có 6 Actual Execution Plan của Q09/Q10/Q22 đã lưu ngày 29/12; E09 có kết quả phục hồi fixture nhỏ 1 → 0 → 1. E10/E11 có kết quả Java 29/12 (6 luồng DAO/service, 15/15 JUnit SQL Server thật), diễn tập V11 ngày 30/12 có kết quả ghi phù hợp ở DB; chưa có ảnh/video GUI và chưa chạy Testcontainers. E12 chưa chạy Docker. Checklist dưới đây vẫn dùng để thu thập log/ảnh phục vụ nộp báo cáo. Không đánh đồng kết quả tổng hợp với toàn bộ tệp minh chứng.

Chỉ đánh dấu đã có khi nhóm thực sự chụp/lưu kết quả. Không dùng ảnh minh họa hoặc ảnh giao diện thay cho log chạy.

| ID | Minh chứng cần có | Nội dung tối thiểu trong ảnh/log | Đường dẫn lưu đề xuất |
|---|---|---|---|
| E01 | Database schema | SSMS hiển thị database và 19 bảng | `docs/bao-cao/minh-chung/E01-schema/` |
| E02 | Dữ liệu mẫu | Kết quả COUNT các bảng seed, đối soát hóa đơn | `docs/bao-cao/minh-chung/E02-seed/` |
| E03 | SQL objects | Kết quả kiểm tra views/functions/procedures/triggers/indexes | `docs/bao-cao/minh-chung/E03-sql-objects/` |
| E04 | SQL smoke tests | Toàn bộ 23 kết quả PASS/FAIL và tổng kết | `docs/bao-cao/minh-chung/E04-smoke-tests/` |
| E05 | Phân quyền | Kết quả GRANT và thao tác bị từ chối theo principal | `docs/bao-cao/minh-chung/E05-security/` |
| E06 | Đồng thời | Hai session cùng tranh chỗ cuối; kết quả cuối không vượt sĩ số | `docs/bao-cao/minh-chung/E06-concurrency/` |
| E07 | Audit | Audit file/event sau thao tác đăng ký, hủy hoặc cập nhật điểm | `docs/bao-cao/minh-chung/E07-audit/` |
| E08 | Hiệu năng | Actual Execution Plan, logical reads, CPU/elapsed trước/sau | `docs/bao-cao/minh-chung/E08-performance/` |
| E09 | Backup/restore | Backup hoàn tất, restore thành công, kiểm tra dữ liệu sau restore | `docs/bao-cao/minh-chung/E09-backup-restore/` |
| E10 | Java/JDBC | Cấu trúc NetBeans, kết nối DB và luồng nghiệp vụ chạy thật | `docs/bao-cao/minh-chung/E10-java/` |
| E11 | Automated tests | Log ≥15 test tự động chạy trên DB thật | `docs/bao-cao/minh-chung/E11-tests/` |
| E12 | Docker | Log dựng mới bằng docker compose trên môi trường sạch | `docs/bao-cao/minh-chung/E12-docker/` |

## 6. Những khác biệt cần xin ý kiến giảng viên

1. Theo xác nhận của thành viên nhóm ngày 30/12/2026, giảng viên đã chấp thuận Java Swing/JDBC thay cho yêu cầu ORM và OpenAPI/Swagger. Ghi nhận đây là chấp thuận do thành viên nhóm báo lại, chưa có văn bản/ảnh lưu trong repo. Không mô tả JDBC là ORM hoặc cho rằng có Swagger; chấp thuận không áp dụng tự động cho tiêu chí khác.
2. Slide liệt kê DT01–DT10; mã đề tài chính thức của nhóm cần xác nhận. Không tự nhận DT04 chỉ vì nghiệp vụ gần đăng ký học phần.
3. Các tiêu chí Testcontainers và Docker Compose cần xác định phương án khả thi với SQL Server và môi trường chấm của môn học.

## 7. Quy tắc sử dụng ma trận

- Cập nhật trạng thái chỉ khi có bằng chứng mới.
- Tách bốn trạng thái: đã duyệt thiết kế, đã viết mã/tài liệu, đã chạy, đã kiểm thử có kết quả.
- Mỗi minh chứng phải có ngày, môi trường, phiên bản, thao tác và kết quả.
- Không đưa tài khoản, mật khẩu, token hoặc dữ liệu cá nhân thật vào repository.
- Bảng này là tài liệu điều hành/báo cáo tiến độ; trước khi nộp cần rà soát tên nhóm, mã đề tài, giảng viên, phân công và các bằng chứng thực tế.
