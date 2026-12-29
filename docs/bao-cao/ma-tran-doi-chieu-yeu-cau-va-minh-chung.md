# Ma trận đối chiếu yêu cầu đồ án và minh chứng

**Ngày cập nhật:** 29/12/2026  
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
| A05 | ≥12 bảng; PK/FK, ON DELETE/UPDATE, UNIQUE, CHECK, NOT NULL, DEFAULT | Catalog hai DB khớp DDL: 19 bảng, 116 cột, 19 PK, 26 FK NO ACTION, 14 UQ, 21 CHECK, 4 DEFAULT, 3 filtered unique index | Đã xác minh schema và các thuộc tính catalog đã kiểm tra | [Phụ lục A](phu-luc-a-tu-dien-du-lieu.md); migration riêng vẫn chưa đạt |
| A06 | Migration tool | Script DDL chạy thủ công | Chưa đạt | Chọn công cụ migration, tạo phiên bản và kiểm thử dựng mới |
| A07 | Từ điển dữ liệu mọi cột | Phụ lục A có 19 bảng, 116 cột: kiểu, ràng buộc, nghĩa và ví dụ; ERD/DDL/catalog khớp tên, kiểu, nullability | Đã biên tập và xác minh cấu trúc; CHỜ DUYỆT nội dung | [Từ điển dữ liệu](phu-luc-a-tu-dien-du-lieu.md) |

## 2. Dữ liệu, truy vấn và lập trình CSDL

| Mã | Tiêu chí | Hiện trạng có căn cứ | Trạng thái | Minh chứng / việc còn lại |
|---|---|---|---|---|
| B01 | ≥10.000 giao dịch và ≥100.000 dòng ở một bảng | 100.003 sinh viên, 10.005 đăng ký (10.000 benchmark), 286 lớp benchmark | Đạt về số lượng, đã kiểm đếm | `database/du-lieu-benchmark-100k-10k.sql`; mục 15 tài liệu tiến độ |
| B02 | ≥20 truy vấn nghiệp vụ | Có 22 truy vấn đã soạn | Đã soạn, chưa chạy xác minh | `database/queries/01-truy-van-nghiep-vu.sql`; lưu kết quả từng nhóm truy vấn |
| B03 | JOIN ≥3 bảng, OUTER JOIN, GROUP BY/HAVING, correlated subquery, CTE đệ quy, window, division/NOT EXISTS | Truy vấn hiện có các mẫu JOIN nhiều bảng, OUTER JOIN, HAVING, CTE đệ quy, window, NOT EXISTS | Đã có trong mã; cần rà soát ánh xạ từng yêu cầu và chạy | Tạo bảng truy vết query–kỹ thuật–câu hỏi nghiệp vụ |
| B04 | ≥3 VIEW, có view phân quyền | 4 view đã cài, kiểm tra đọc view đúng theo role trên Benchmark | Đạt số lượng, kiểm tra quyền cơ bản đạt | `database/programmability/01-views.sql`; kiểm tra phạm vi dữ liệu theo người dùng còn thiếu |
| B05 | ≥3 procedure, ≥2 function; tham số, lỗi, transaction | 4 procedure và 2 function đã cài; 11/11 ca nghiệp vụ/trigger, 14/14 ca tiên quyết, 6/6 ca trùng lịch đạt trên Benchmark | Đã kiểm thử ca đại diện; chưa triển khai bản tiên quyết mới trên database chính | [Kết quả 28/12](ket-qua-kiem-thu-sql-2026-12-28.md) |
| B06 | ≥2 trigger: nghiệp vụ và audit | 3 trigger đang bật; bảo vệ giao dịch thanh toán, snapshot hóa đơn và 6 event Audit 1201 được xác minh | Đã kiểm thử ca đại diện | [Kết quả 28/12](ket-qua-kiem-thu-sql-2026-12-28.md); chưa bao phủ mọi nghiệp vụ |
| B07 | ≥5 index; composite, covering/partial | 3 filtered unique indexes trong schema và 7 nonclustered indexes bổ sung đang bật | Đủ số lượng, đã đo một số truy vấn | `database/programmability/06-indexes.sql`; chưa chứng minh mọi index cải thiện |
| B08 | Đo ≥3 truy vấn chậm trước/sau tối ưu | Đã đo Q06, Q09, Q11; Q09 CTE giảm 98,87% logical reads, 0 sai khác; Q06/Q11 không cải thiện | Có số liệu, còn thiếu minh chứng đủ 3 truy vấn chậm | `database/performance/README.md`; lưu Actual Plan và chọn truy vấn chậm phù hợp |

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
| C03 | ≥3 role; GRANT/REVOKE least privilege | Benchmark có 5 role, 96 quyền đúng script, 55/55 ca kiểm tra quyền đạt | Đã triển khai và kiểm tra trên Benchmark; chưa gán principal thật | `database/security/01-roles-permissions.sql`; mục 16 tài liệu tiến độ |
| C04 | Ứng dụng không dùng tài khoản quản trị DB | JDBC dev kết nối Benchmark PASS ngày 28/12, sysadmin=1, db_owner=1; ngày 29/12 Mixed Mode đã bật, sa tắt, xác minh TLS chưa đạt, chưa tạo principal | Chưa đạt; còn điều kiện TLS | Cấp principal riêng và kiểm tra quyền từ JDBC thực tế theo phương án được duyệt |
| C05 | Parameterized query; BCrypt/Argon2; secrets env | Tách cấu hình JDBC qua env; POM chưa có BCrypt, chưa có DAO nghiệp vụ | Một phần; chưa xác minh đầu-cuối | [app/README.md](../../app/README.md); triển khai BCrypt, DAO và principal tối thiểu quyền |
| C06 | Backup/restore và demo phục hồi | Demo 1 → 0 → 1 trên fixture nhỏ; backup COPY_ONLY/CHECKSUM, VERIFYONLY, restore MOVE, CHECKDB không lỗi | Đã chứng minh quy trình phục hồi fixture; chưa backup/restore đầy đủ DB đồ án | [Kịch bản tái lập](../../database/backup/01-demo-sao-luu-phuc-hoi.sql), [kết quả](ket-qua-kiem-thu-sql-2026-12-28.md) |
| C07 | ≥6 nghiệp vụ đầu-cuối qua ORM; gọi procedure; OpenAPI/Swagger; UI | Maven/JDK 26 build PASS, TestConnection Benchmark PASS; mới 3 lớp, main Hello World; chưa có GUI/DAO | Chưa đạt | [app/](../../app/); triển khai nghiệp vụ, hỏi giảng viên về khác biệt ORM/OpenAPI |
| C08 | ≥15 automated tests tầng dữ liệu trên DB thật (Testcontainers) | 23/23 SQL smoke assertions đạt trên Benchmark; 55/55 kiểm tra quyền đạt | Chưa đạt automated tests tầng dữ liệu ứng dụng | Smoke assertions và kiểm tra quyền không thay thế 15 test Java/Testcontainers |
| C09 | Docker Compose dựng DB, migration, seed, app | Chưa có cấu hình hoàn chỉnh | Chưa đạt | Xây dựng và kiểm thử trên máy sạch |
| C10 | Repo, README, CONTRIBUTING, PR/reviewer, tag final | Có repository và README; chưa đủ toàn bộ quy trình release | Một phần | Bổ sung CONTRIBUTING, PR/reviewer, tag sau nghiệm thu |

## 4. Báo cáo và sản phẩm nộp

| Mã | Tiêu chí | Hiện trạng có căn cứ | Trạng thái | Minh chứng / việc còn lại |
|---|---|---|---|---|
| D01 | Báo cáo PDF 30–50 trang, đúng định dạng | Bản thảo 0.2 trên GitHub đã biên tập chương 1–6 theo số liệu, chương 7–8 còn bổ sung | NHÁP, chưa dàn trang Word/PDF | [Bản thảo](ban-thao-noi-dung-co-the-hoan-thien-truoc.md); hoàn thiện ứng dụng, trích dẫn và định dạng |
| D02 | Phụ lục từ điển dữ liệu, phân công | Từ điển A đã có và đối chiếu catalog, chưa có phân công đã xác nhận | Một phần; chờ nhóm duyệt và bổ sung phân công | [Phụ lục A](phu-luc-a-tu-dien-du-lieu.md); xác nhận đóng góp thật của nhóm |
| D03 | Slide 15 phút | Chưa hoàn thành bản bảo vệ cuối | Chưa đạt | Soạn sau khi ứng dụng và báo cáo ổn định |
| D04 | Video demo ≤7 phút | Chưa có video demo hoàn chỉnh | Chưa đạt | Quay từ hệ thống chạy thực tế |
| D05 | Khai báo AI, nguồn mã/thư viện/dữ liệu | Có ghi chú yêu cầu trong tài liệu gốc; chưa có phụ lục hoàn chỉnh | Chưa đạt | Lập phụ lục minh bạch công cụ AI, nguồn thư viện và dữ liệu |

## 5. Checklist minh chứng thực tế cần thu thập

Kết quả kiểm tra trực tiếp ngày 28/12 được ghi tại [tiến độ đồ án, mục 15–21](../00-tien-do-do-an.md): E01–E07 có kết quả kiểm tra tổng hợp (23/23 smoke checks, 55/55 kiểm tra quyền, 11/11 ca nghiệp vụ, 14/14 ca tiên quyết, 6/6 ca trùng lịch, hai phiên đồng thời, 6 sự kiện Audit); xem [bảng kết quả](ket-qua-kiem-thu-sql-2026-12-28.md). E08 có số liệu đo, chưa đủ Actual Execution Plan; E09 có kết quả demo phục hồi fixture nhỏ 1 → 0 → 1. Checklist dưới đây vẫn dùng để thu thập log/ảnh phục vụ nộp báo cáo. Không đánh đồng kết quả tổng hợp với toàn bộ tệp minh chứng.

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

1. Slide có tiêu chí ORM và OpenAPI/Swagger; stack nhóm đã thống nhất là Java Swing + JDBC. Không được mô tả JDBC là ORM hoặc xem Swagger đã đáp ứng nếu chưa có.
2. Slide liệt kê DT01–DT10; mã đề tài chính thức của nhóm cần xác nhận. Không tự nhận DT04 chỉ vì nghiệp vụ gần đăng ký học phần.
3. Các tiêu chí Testcontainers và Docker Compose cần xác định phương án khả thi với SQL Server và môi trường chấm của môn học.

## 7. Quy tắc sử dụng ma trận

- Cập nhật trạng thái chỉ khi có bằng chứng mới.
- Tách bốn trạng thái: đã duyệt thiết kế, đã viết mã/tài liệu, đã chạy, đã kiểm thử có kết quả.
- Mỗi minh chứng phải có ngày, môi trường, phiên bản, thao tác và kết quả.
- Không đưa tài khoản, mật khẩu, token hoặc dữ liệu cá nhân thật vào repository.
- Bảng này là tài liệu điều hành/báo cáo tiến độ; trước khi nộp cần rà soát tên nhóm, mã đề tài, giảng viên, phân công và các bằng chứng thực tế.
