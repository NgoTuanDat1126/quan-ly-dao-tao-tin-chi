# Ma trận đối chiếu yêu cầu đồ án và minh chứng

**Ngày cập nhật:** 17/12/2026  
**Mục đích:** Giúp nhóm và giảng viên phân biệt sản phẩm đã xây dựng, nội dung đã được xác nhận chạy, và hạng mục còn thiếu minh chứng.  
**Nguồn tiêu chí:** `docs/00-yeu-cau-do-an.md` (chuyển đổi từ slide đồ án do nhóm cung cấp).

> Trạng thái trong bảng không thay thế nghiệm thu. “Đã soạn” nghĩa là có tệp/mã nguồn trong repository, không đồng nghĩa đã chạy thành công.

## 1. Phân tích và thiết kế

| Mã | Tiêu chí | Hiện trạng có căn cứ | Trạng thái | Minh chứng / việc còn lại |
|---|---|---|---|---|
| A01 | ≥3 tác nhân, ≥15 Use Case, ≥10 BR | 3 tác nhân, 21 UC, 16 BR trong tài liệu nghiệp vụ | Đã đạt về số lượng tài liệu | `docs/01-phan-tich-nghiep-vu.md`; rà soát truy vết UC–BR |
| A02 | ERD ≥10 thực thể; có 1–1, 1–n, n–n và yếu/phân cấp | Thiết kế 19 bảng đã được người dùng duyệt | Đã duyệt thiết kế; cần đối chiếu tiêu chí thực thể yếu/phân cấp | `docs/02-thiet-ke-ERD.md`; cần ảnh ERD và chú giải quan hệ |
| A03 | Mọi bảng 3NF; chứng minh FD ≥3 bảng | Có bản phân tích v0.1, chứng minh nhiều bảng tiêu biểu | Bản nháp cần rà soát | `docs/03-phan-tich-chuan-hoa-3nf.md`; đối chiếu từng FD với DDL |
| A04 | Phi chuẩn hóa phải có lý do và cách giữ nhất quán | Có giải thích các snapshot/dữ liệu dẫn xuất như tổng tiền hóa đơn | Đã có giải thích ban đầu | Cần hoàn thiện trong chương thiết kế và kiểm tra procedure/trigger |
| A05 | ≥12 bảng; PK/FK, ON DELETE/UPDATE, UNIQUE, CHECK, NOT NULL, DEFAULT | DDL có 19 bảng, 26 FK, khóa và constraint; FK dùng mặc định NO ACTION | Schema đã được xác nhận chạy trước đó; tiêu chí FK action cần trình bày rõ | `database/quan-ly-dao-tao-tin-chi.sql`; bổ sung migration và kiểm kê FK action |
| A06 | Migration tool | Script DDL chạy thủ công | Chưa đạt | Chọn công cụ migration, tạo phiên bản và kiểm thử dựng mới |
| A07 | Từ điển dữ liệu mọi cột | Có bản Word v0.1 cục bộ, chưa đối chiếu hoàn toàn và chưa lưu repo | Chưa đạt bản chính thức | Đối chiếu từng cột với DDL; đưa vào phụ lục/repo |

## 2. Dữ liệu, truy vấn và lập trình CSDL

| Mã | Tiêu chí | Hiện trạng có căn cứ | Trạng thái | Minh chứng / việc còn lại |
|---|---|---|---|---|
| B01 | ≥10.000 giao dịch và ≥100.000 dòng ở một bảng | Seed hiện tại là bộ dữ liệu nhỏ | Chưa đạt | Viết generator tổng hợp, chạy trên DB thử nghiệm, lưu số dòng trước/sau |
| B02 | ≥20 truy vấn nghiệp vụ | Có 22 truy vấn đã soạn | Đã soạn, chưa chạy xác minh | `database/queries/01-truy-van-nghiep-vu.sql`; lưu kết quả từng nhóm truy vấn |
| B03 | JOIN ≥3 bảng, OUTER JOIN, GROUP BY/HAVING, correlated subquery, CTE đệ quy, window, division/NOT EXISTS | Truy vấn hiện có các mẫu JOIN nhiều bảng, OUTER JOIN, HAVING, CTE đệ quy, window, NOT EXISTS | Đã có trong mã; cần rà soát ánh xạ từng yêu cầu và chạy | Tạo bảng truy vết query–kỹ thuật–câu hỏi nghiệp vụ |
| B04 | ≥3 VIEW, có view phân quyền | Có 4 views | Đã soạn, chưa chạy/kiểm tra quyền thực tế | `database/programmability/01-views.sql`; thử principal riêng |
| B05 | ≥3 procedure, ≥2 function; tham số, lỗi, transaction | Có 4 procedures và 2 functions | Đã soạn, chưa chạy xác minh | `database/programmability/02-functions.sql`, `03-...`, `04-...` |
| B06 | ≥2 trigger: nghiệp vụ và audit | Có 3 triggers | Đã soạn, chưa chạy xác minh | `database/programmability/05-triggers.sql`; audit setup và kiểm tra rollback |
| B07 | ≥5 index; composite, covering/partial | Có 3 filtered unique indexes trong schema và 7 nonclustered indexes | Đã soạn/đã có trong DDL; hiệu quả chưa đo | `database/programmability/06-indexes.sql`; đo trước/sau |
| B08 | Đo ≥3 truy vấn trước/sau tối ưu | Đã có kịch bản Q06, Q09, Q11 | Kịch bản đã soạn, chưa đo | `database/performance/README.md`; lưu Actual Plan, STATISTICS IO/TIME |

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
| C01 | Tái hiện lỗi đồng thời và khắc phục | Procedures có transaction/locking | Chưa có kiểm thử hai phiên | Tạo kịch bản hai session, lưu kết quả trước/sau |
| C02 | Minh chứng k6/JMeter/hai phiên SQL | Chưa có log hoặc ảnh chạy song song | Chưa đạt | Dùng hai cửa sổ SSMS trên DB thử nghiệm |
| C03 | ≥3 role; GRANT/REVOKE least privilege | Có script 5 database roles, GRANT/REVOKE | Đã soạn, chưa gán principal và kiểm thử | `database/security/01-roles-permissions.sql` |
| C04 | Ứng dụng không dùng tài khoản quản trị DB | Chưa kiểm kê đầy đủ cấu hình dự án Java trong ZIP | Chưa xác minh | Kiểm tra DBConnection, cấu hình và principal thực tế |
| C05 | Parameterized query; BCrypt/Argon2; secrets env | Seed có BCrypt hash demo; kết nối JDBC từng được xác nhận; chưa rà soát toàn bộ mã Java | Chưa xác minh đầu-cuối | Kiểm tra mã nguồn Java; không đưa mật khẩu/connection secret lên repo |
| C06 | Backup/restore và demo phục hồi | Chưa có bằng chứng backup/restore | Chưa đạt | Viết runbook, thực hiện backup và restore trên DB thử nghiệm |
| C07 | ≥6 nghiệp vụ đầu-cuối qua ORM; gọi procedure; OpenAPI/Swagger; UI | Stack nhóm chọn là Java Swing + JDBC; đã xác nhận JDBC kết nối ở giai đoạn trước; chưa có 6 luồng đầu-cuối được kiểm chứng | Chưa đạt | Cần hỏi giảng viên về khác biệt ORM/OpenAPI so với JDBC/Swing |
| C08 | ≥15 automated tests tầng dữ liệu trên DB thật (Testcontainers) | Có 23 SQL smoke assertions | Chưa đạt | Smoke assertions không thay thế 15 test Java/Testcontainers |
| C09 | Docker Compose dựng DB, migration, seed, app | Chưa có cấu hình hoàn chỉnh | Chưa đạt | Xây dựng và kiểm thử trên máy sạch |
| C10 | Repo, README, CONTRIBUTING, PR/reviewer, tag final | Có repository và README; chưa đủ toàn bộ quy trình release | Một phần | Bổ sung CONTRIBUTING, PR/reviewer, tag sau nghiệm thu |

## 4. Báo cáo và sản phẩm nộp

| Mã | Tiêu chí | Hiện trạng có căn cứ | Trạng thái | Minh chứng / việc còn lại |
|---|---|---|---|---|
| D01 | Báo cáo PDF 30–50 trang, đúng định dạng | Có bản Word nháp 0.1 cục bộ và báo cáo tiến độ Markdown | Chưa đạt báo cáo cuối | Hoàn thiện nội dung, trích dẫn, phụ lục và xuất PDF |
| D02 | Phụ lục từ điển dữ liệu, phân công | Chưa có bản đã đối chiếu và xác nhận phân công | Chưa đạt | Hoàn thiện từ điển và bảng phân công do nhóm xác nhận |
| D03 | Slide 15 phút | Chưa hoàn thành bản bảo vệ cuối | Chưa đạt | Soạn sau khi ứng dụng và báo cáo ổn định |
| D04 | Video demo ≤7 phút | Chưa có video demo hoàn chỉnh | Chưa đạt | Quay từ hệ thống chạy thực tế |
| D05 | Khai báo AI, nguồn mã/thư viện/dữ liệu | Có ghi chú yêu cầu trong tài liệu gốc; chưa có phụ lục hoàn chỉnh | Chưa đạt | Lập phụ lục minh bạch công cụ AI, nguồn thư viện và dữ liệu |

## 5. Checklist minh chứng thực tế cần thu thập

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
