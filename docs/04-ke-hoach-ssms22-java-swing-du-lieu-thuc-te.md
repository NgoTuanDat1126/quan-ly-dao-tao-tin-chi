# Kế hoạch triển khai SSMS 22 và Java Swing để nhập dữ liệu thực tế

- Phiên bản: 0.1
- Phạm vi: triển khai tiếp trên ERD 19 bảng đã được duyệt.
- Mục tiêu: chuẩn bị database và ứng dụng để nhập, kiểm tra, xử lý và khai thác dữ liệu đào tạo theo quy trình nhất quán.
- Nguyên tắc: không thay đổi 19 bảng nếu chưa có quyết định nghiệp vụ mới; mọi thay đổi CSDL phải có migration; chỉ dùng dữ liệu thật khi nhóm có quyền truy cập và được phép xử lý. Khi làm báo cáo/demo công khai, ưu tiên dữ liệu giả lập hoặc đã ẩn danh.

## 1. Hiện trạng và giới hạn đã biết

### Đã xác nhận từ các bước trước
- Script tạo CSDL SQL Server có 19 bảng, 26 khóa ngoại, 3 filtered unique index.
- Script dữ liệu mẫu có các nhóm dữ liệu cơ bản: khoa, ngành, chương trình, lớp sinh viên, sinh viên, giảng viên, tài khoản, học phần, học kỳ, phòng, lớp tín chỉ, lịch học, đăng ký, đơn giá, hóa đơn, chi tiết hóa đơn, thanh toán.
- Người dùng đã xác nhận script tạo CSDL, dữ liệu mẫu và kết nối JDBC đã chạy thành công trong các phiên trước.
- Stack thống nhất: Java Swing + Apache NetBeans + JDBC + Microsoft SQL Server; SSMS 22 dùng để quản trị và chạy script.

### Chưa xác minh trong repository
- Chưa xác nhận đầy đủ cây thư mục và trạng thái mã nguồn Java trong repository. Kết quả tìm kiếm mã nguồn không đủ để kết luận rằng dự án Java không tồn tại.
- Chưa có bằng chứng trong repo về stored procedure, function, view, trigger, role, bộ kiểm thử tự động, migration có thể chạy lặp, backup/restore và dữ liệu lớn.
- Dữ liệu seed hiện tại là dữ liệu minh họa, không phải dữ liệu thực tế của nhà trường.

## 2. Các hạng mục cần thực hiện trên SSMS 22

### SSMS-01 — Chuẩn bị môi trường an toàn
- [ ] Xác nhận máy đã cài SQL Server Database Engine (SSMS chỉ là công cụ quản trị).
- [ ] Kết nối đúng instance SQL Server và xác nhận quyền tạo database.
- [ ] Tạo backup database hiện tại trước khi cập nhật schema hoặc dữ liệu.
- [ ] Xác nhận tên database đích là `QuanLyDaoTaoTinChi`.
- [ ] Dùng database thử nghiệm riêng trước khi thao tác trên database có dữ liệu thật.
- **Đầu ra:** ảnh kết nối SSMS, tên instance/database và file backup thử nghiệm.

### SSMS-02 — Kiểm tra lược đồ và dữ liệu hiện có
- [ ] Chạy truy vấn kiểm tra đủ 19 bảng.
- [ ] Đếm số dòng của từng bảng.
- [ ] Kiểm tra khóa chính, khóa ngoại, UNIQUE, CHECK, DEFAULT và index.
- [ ] Kiểm tra dữ liệu mồ côi, mã trùng, NULL ngoài dự kiến.
- [ ] Đối chiếu số tiền hóa đơn với tổng chi tiết; đối chiếu thanh toán với hóa đơn.
- **Đầu ra:** báo cáo kiểm tra trước khi nạp dữ liệu thật.

### SSMS-03 — Bổ sung đối tượng SQL
Tạo script riêng, không sửa trực tiếp script tạo 19 bảng đã duyệt.

- [x] `database/programmability/01-views.sql`: 4 view gồm tổng quan lớp tín chỉ, danh sách đăng ký, chi tiết hóa đơn và danh sách sinh viên đã loại thông tin liên lạc cá nhân.
- [x] `database/programmability/02-functions.sql`: 2 function tính tổng tín chỉ đang đăng ký và học phí dự kiến.
- [x] `database/programmability/03-procedures-dang-ky-hoc-phi.sql`: procedure đăng ký và hủy đăng ký, có transaction, TRY/CATCH, kiểm tra thời gian, trạng thái lớp, sĩ số và trùng lịch.
- [x] `database/programmability/04-procedures-hoa-don-thanh-toan.sql`: procedure lập hóa đơn theo snapshot và thanh toán đủ một lần.
- [x] `database/programmability/05-triggers.sql`: 3 trigger gồm audit đăng ký, bảo vệ giao dịch thanh toán và kiểm tra/đồng bộ chi tiết hóa đơn.
- [x] `database/programmability/06-indexes.sql`: 7 chỉ mục hỗ trợ các mẫu truy vấn nghiệp vụ.
- [x] `database/security/01-roles-permissions.sql`: 5 database roles và quyền tối thiểu theo nhóm chức năng.
- [x] `database/security/02-sql-server-audit-setup.sql`: cấu hình SQL Server Audit cho user-defined audit event; cần điều chỉnh đường dẫn file và quyền hệ điều hành.
- [x] `database/queries/01-truy-van-nghiep-vu.sql`: 22 truy vấn, gồm JOIN nhiều bảng, OUTER JOIN, GROUP BY/HAVING, NOT EXISTS, CTE đệ quy và window function.

**Trạng thái bắt buộc phải phân biệt:** tất cả các script trên đã được viết và lưu lên GitHub; chưa có bằng chứng chạy trên SQL Server ở đợt hiện tại. Chưa đánh dấu kiểm thử hoặc tối ưu hiệu năng. Các view hiện chưa cung cấp lọc theo từng giảng viên/sinh viên ở tầng database. Role `role_ung_dung` chỉ dành cho principal ứng dụng đáng tin cậy; không cấp tài khoản kết nối DB của ứng dụng cho người dùng cuối.

**Chính sách chưa được tự suy đoán:** ngưỡng điểm đạt để kiểm tra tiên quyết; miễn/giảm học phí hoặc hóa đơn 0 đồng; quy trình điều chỉnh/hủy hóa đơn sau khi phát hành; phân quyền xem lớp/điểm của từng giảng viên/sinh viên.
- **Đầu ra:** scripts SQL riêng, có thứ tự chạy tại [database/README.md](../database/README.md).

### SSMS-04 — Củng cố quy tắc nghiệp vụ trước khi nhập dữ liệu lớn
- [x] Kiểm tra đăng ký đúng học kỳ và thời gian mở/đóng đăng ký trong procedure.
- [x] Chặn đăng ký lớp không ở trạng thái mở hoặc đã đủ sĩ số.
- [ ] Kiểm tra tiên quyết dựa trên kết quả học tập đã đạt; đang chờ ngưỡng điểm đạt được xác nhận.
- [x] Kiểm tra trùng lịch của sinh viên trong procedure đăng ký.
- [x] Ngăn lập hóa đơn trùng sinh viên–học kỳ (UNIQUE và kiểm tra trong procedure).
- [x] Khi lập hóa đơn, tạo chi tiết từ đăng ký đang hoạt động và chụp số tín chỉ/đơn giá tại thời điểm lập.
- [x] Trigger chi tiết hóa đơn kiểm tra chủ sở hữu/học kỳ/đăng ký/đơn giá và đồng bộ tổng tiền.
- [x] Thanh toán phải bằng toàn bộ tổng tiền; một hóa đơn tối đa một thanh toán; trigger tự chuyển trạng thái.
- [x] Procedure hủy đăng ký từ chối hủy nếu đăng ký đã được đưa vào hóa đơn; không tự sửa hóa đơn cũ.
- [ ] Kiểm thử đồng thời hai phiên khi nhiều sinh viên đăng ký chỗ cuối cùng; cơ chế khóa đã viết nhưng chưa đo/chạy thực tế.
- **Lưu ý:** ngưỡng điểm đạt, giới hạn tín chỉ tối thiểu/tối đa, quy định học lại/cải thiện điểm và ngoại lệ chưa được xác định thì không tự đặt giá trị.

### SSMS-05 — Migration, seed và dữ liệu quy mô lớn
- [ ] Tạo thư mục migration có số thứ tự và mô tả thay đổi.
- [ ] Migration phải có kiểm tra trạng thái trước khi ALTER/CREATE để tránh chạy lặp gây lỗi.
- [ ] Tách dữ liệu danh mục nền (khoa, ngành, học phần, học kỳ, phòng, đơn giá) khỏi dữ liệu phát sinh (đăng ký, hóa đơn, thanh toán).
- [ ] Tạo script sinh dữ liệu giả lập tiếng Việt, mã duy nhất, ngày hợp lệ và quan hệ FK đúng.
- [ ] Tạo tối thiểu 10.000 giao dịch và tối thiểu 100.000 bản ghi ở một bảng theo tiêu chí đồ án.
- [ ] Có tham số số lượng, seed ngẫu nhiên cố định để tái lập kết quả.
- [ ] Không sinh thanh toán/hóa đơn sai tổng tiền hoặc đăng ký vi phạm quy tắc.
- [ ] Chạy kiểm tra chất lượng sau khi seed.
- **Đầu ra:** migration, seed nhỏ, generator dữ liệu lớn, báo cáo số lượng và chất lượng dữ liệu.

### SSMS-06 — Kiểm thử, hiệu năng và phục hồi
- [ ] Viết tối thiểu 20 truy vấn nghiệp vụ.
- [ ] Đo execution plan, logical reads và thời gian trước/sau index cho ít nhất 3 truy vấn.
- [ ] Kiểm thử đồng thời hai phiên SQL cho tình huống chỉ còn một chỗ.
- [ ] Kiểm thử vi phạm FK, UNIQUE, CHECK và quy tắc liên bảng.
- [x] Tạo script 23 smoke assertions T-SQL trong `database/tests/01-kiem-tra-cau-truc-va-toan-ven.sql` (chưa chạy).
- [ ] Tạo tối thiểu 15 automated tests ở tầng dữ liệu Java/Testcontainers trên database thật; smoke assertions T-SQL không thay thế yêu cầu này.
- [ ] Thực hiện backup/restore trên database thử nghiệm và lưu ảnh minh chứng.
- **Đầu ra:** scripts test, kết quả pass/fail, execution plan, minh chứng backup/restore.

## 3. Các hạng mục cần thực hiện trong Java Swing / NetBeans

### JAVA-01 — Xác minh và chuẩn hóa dự án
- [ ] Xác định thư mục dự án NetBeans hiện tại và cấu trúc Maven/Ant.
- [ ] Xác minh JDK, phiên bản NetBeans, JDBC driver và cấu hình kết nối.
- [ ] Đưa cấu hình kết nối ra file cấu hình/environment variables; không hardcode mật khẩu database.
- [ ] Tổ chức package theo MVC/DAO: `model`, `dao`, `service`, `view`, `util` (có thể điều chỉnh theo mã nguồn hiện có).
- [ ] Tạo lớp kiểm tra kết nối và hiển thị lỗi dễ hiểu; không để exception bị nuốt.
- **Đầu ra:** dự án mở được bằng NetBeans, kết nối được database thử nghiệm.

### JAVA-02 — Đăng nhập và phân quyền
- [ ] Màn hình đăng nhập bằng tên đăng nhập/mật khẩu.
- [ ] Kiểm tra mật khẩu BCrypt ở tầng Java; không so sánh plaintext trong SQL.
- [ ] Đọc vai trò QUAN_TRI, SINH_VIEN, GIANG_VIEN và hồ sơ gắn kèm.
- [ ] Ẩn/khóa chức năng theo vai trò ở giao diện; đồng thời database vẫn phải giới hạn quyền.
- [ ] Có chức năng đăng xuất và xử lý session người dùng.
- **Đầu ra:** ba luồng đăng nhập theo vai trò, kiểm thử tài khoản hợp lệ/không hợp lệ.

### JAVA-03 — Danh mục và dữ liệu nền
- [ ] Quản lý khoa, ngành, chương trình, lớp sinh viên.
- [ ] Quản lý học phần, học phần tiên quyết, học phần trong chương trình.
- [ ] Quản lý học kỳ, phòng học, giảng viên.
- [ ] Quản lý lớp tín chỉ và lịch học.
- [ ] Form nhập liệu có kiểm tra dữ liệu bắt buộc, định dạng, mã trùng và thông báo lỗi.
- **Đầu ra:** người quản trị có thể nhập dữ liệu nền qua ứng dụng, không phải sửa trực tiếp bằng câu INSERT.

### JAVA-04 — Nghiệp vụ sinh viên và giảng viên
- [ ] Tra cứu hồ sơ sinh viên và lớp sinh viên.
- [ ] Sinh viên xem lớp tín chỉ được mở trong học kỳ.
- [ ] Sinh viên đăng ký/hủy lớp qua stored procedure; giao diện hiển thị lý do từ chối.
- [ ] Sinh viên xem thời khóa biểu và lịch sử đăng ký.
- [ ] Giảng viên xem danh sách lớp được phân công.
- [ ] Giảng viên nhập/cập nhật điểm theo quyền và thời hạn được phép.
- **Đầu ra:** quy trình đăng ký và quản lý kết quả học tập chạy xuyên suốt UI → Service → DAO → SQL Server.

### JAVA-05 — Học phí và thanh toán
- [ ] Quản trị cấu hình đơn giá học phí theo học kỳ/nhóm học phần.
- [ ] Lập hóa đơn từ các đăng ký đang hoạt động.
- [ ] Xem/in hóa đơn có chi tiết từng học phần và snapshot đơn giá.
- [ ] Ghi nhận một lần thanh toán đủ tổng tiền.
- [ ] Hiển thị trạng thái chưa thanh toán/đã thanh toán; không cho thanh toán lần hai.
- **Đầu ra:** hóa đơn và thanh toán được lưu nhất quán trong database.

### JAVA-06 — Báo cáo, nhập/xuất và trải nghiệm
- [ ] Tìm kiếm/lọc/phân trang danh sách lớn; không tải toàn bộ 100.000 dòng lên JTable cùng lúc.
- [ ] Xuất danh sách và báo cáo ra CSV/Excel/PDF nếu cần theo phạm vi đồ án.
- [ ] Có màn hình dashboard theo vai trò.
- [ ] Có log lỗi kỹ thuật; không ghi mật khẩu, hash hoặc dữ liệu cá nhân nhạy cảm vào log.
- [ ] Kiểm tra giao diện ở độ phân giải máy demo.
- **Đầu ra:** ứng dụng có tối thiểu 6 nghiệp vụ chính, demo được các luồng cốt lõi.

## 4. Quy trình nạp dữ liệu thực tế

1. Chuẩn bị dữ liệu nguồn được nhà trường/giảng viên cho phép sử dụng.
2. Xác định người chịu trách nhiệm và phạm vi dữ liệu được phép nhập.
3. Chuẩn hóa mã khoa, mã ngành, mã học phần, mã sinh viên, mã giảng viên, học kỳ và phòng.
4. Đối chiếu dữ liệu nguồn với từ điển dữ liệu 19 bảng.
5. Nạp danh mục cha trước, dữ liệu con sau; dùng staging/import script nếu khối lượng lớn.
6. Chạy kiểm tra FK, mã trùng, ngày tháng, trạng thái, đăng ký, học phí.
7. Lập biên bản số dòng đọc vào, số dòng hợp lệ, số dòng bị loại và lý do.
8. Chỉ chuyển dữ liệu sang database chính sau khi backup và người có trách nhiệm duyệt.
9. Với báo cáo/demo công khai, ẩn danh thông tin cá nhân; không đưa dữ liệu thật hoặc mật khẩu lên GitHub.

**Không yêu cầu người dùng gửi mật khẩu, OTP, chuỗi kết nối có thông tin bí mật hoặc dữ liệu cá nhân không cần thiết qua chat.**

## 5. Thứ tự triển khai đề xuất

| Mốc | Công việc | Điều kiện để chuyển mốc |
|---|---|---|
| M1 | Kiểm kê repository và dự án NetBeans hiện có | Xác định được mã nguồn thực tế và cách chạy |
| M2 | Hoàn thiện đối tượng SQL cốt lõi | Procedure đăng ký/lập hóa đơn/thanh toán chạy trên DB thử |
| M3 | Xây tầng Java nền tảng và đăng nhập | Kết nối, BCrypt, phân quyền chạy được |
| M4 | Hoàn thiện danh mục và nhập dữ liệu nền | Có thể nhập/tra cứu dữ liệu qua giao diện |
| M5 | Hoàn thiện đăng ký, điểm, học phí | Chạy được các luồng nghiệp vụ cốt lõi |
| M6 | Seed dữ liệu lớn, truy vấn, index, concurrency | Đạt số lượng và có kết quả đo/test |
| M7 | Kiểm thử, backup/restore, đóng gói | Có minh chứng tái lập trên máy sạch |
| M8 | Hoàn thiện báo cáo, slide, video demo | Nội dung báo cáo khớp với sản phẩm thực tế |

## 6. Những chính sách nghiệp vụ cần xác nhận trước khi khóa logic

Không tự suy đoán các giá trị sau:
- Điểm tối thiểu để được xem là đã đạt học phần.
- Quy tắc học lại/cải thiện điểm và cách tính kết quả.
- Số tín chỉ tối thiểu/tối đa mỗi học kỳ.
- Sinh viên được đăng ký lớp ngoài chương trình hay chỉ các học phần nhà trường mở cho lớp/ngành.
- Quy định hủy lớp sau thời hạn và cách xử lý học phí.
- Có cho phép đăng ký hai lớp khác nhóm của cùng học phần trong một học kỳ không.
- Công thức tính điểm tổng kết nếu có thành phần điểm khác.
- Quy tắc chuyển lớp, bảo lưu, miễn học phần và miễn/giảm học phí.

Các chính sách này phải được lấy từ đề bài/quy chế hoặc người dùng xác nhận; không tự đưa giá trị mẫu vào logic sản xuất.

## 7. Cách ghi nhận tiến độ

Mỗi hạng mục chỉ chuyển sang “Hoàn thành” sau khi:
- Script/mã nguồn đã được lưu trong repository.
- Chạy được trên môi trường mục tiêu.
- Có kết quả kiểm thử hoặc ảnh minh chứng.
- Tài liệu hướng dẫn đã cập nhật.

Khi kết thúc một đợt làm việc, cập nhật tài liệu và mã nguồn liên quan lên GitHub, tải lại để xác minh, rồi mới báo cáo. Nếu không có quyền thao tác trực tiếp trên SSMS/NetBeans của máy người dùng, ghi rõ phần cần người dùng chạy và gửi lại kết quả; không tuyên bố đã chạy thay.
