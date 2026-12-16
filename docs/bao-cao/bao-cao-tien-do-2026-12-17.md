# BÁO CÁO TIẾN ĐỘ THỰC HIỆN ĐỒ ÁN CƠ SỞ DỮ LIỆU

**Đề tài:** Hệ thống quản lý đào tạo theo tín chỉ  
**Thời điểm chốt số liệu:** 17/12/2026  
**Mục đích:** Báo cáo tiến độ giữa kỳ và cung cấp đường dẫn minh chứng các nội dung nhóm đã xây dựng.  
**Repository:** [NgoTuanDat1126/quan-ly-dao-tao-tin-chi](https://github.com/NgoTuanDat1126/quan-ly-dao-tao-tin-chi)

> **Lưu ý về mức độ hoàn thành:** Báo cáo phân biệt nội dung đã được duyệt, script/tài liệu đã xây dựng và kết quả đã thực thi kiểm chứng. Các script SQL mới ngoài schema và dữ liệu mẫu đã được nhóm xác nhận chạy ở giai đoạn trước hiện vẫn cần kiểm thử trên SQL Server; không trình bày chúng như kết quả chạy thành công.

## 1. Tổng quan

Đồ án hướng đến xây dựng hệ thống hỗ trợ quản lý đào tạo theo tín chỉ, bao gồm quản lý cơ cấu đào tạo, chương trình học, học phần, học kỳ, lớp tín chỉ, lịch học, đăng ký học, kết quả học tập, học phí, hóa đơn và thanh toán.

Công nghệ nhóm đã thống nhất:
- Ngôn ngữ: Java.
- Giao diện: Java Swing.
- IDE: Apache NetBeans.
- Kết nối cơ sở dữ liệu: JDBC.
- Hệ quản trị cơ sở dữ liệu: Microsoft SQL Server.
- Công cụ quản trị: SQL Server Management Studio 22 (SSMS 22).

SSMS 22 là công cụ quản trị; hệ quản trị lưu trữ và xử lý dữ liệu là SQL Server Database Engine.

## 2. Các nội dung đã xây dựng

### 2.1. Phân tích nghiệp vụ

Nhóm đã xây dựng bản phân tích với:
- 03 tác nhân: Quản trị viên/Phòng đào tạo, Giảng viên, Sinh viên.
- 21 Use Case (UC01–UC21).
- 16 quy tắc nghiệp vụ (BR01–BR16).
- Xác định các luồng trọng tâm: đăng ký/hủy đăng ký học phần, nhập điểm, tính học phí, lập hóa đơn và thanh toán.

**Minh chứng:** [Tài liệu phân tích nghiệp vụ](../01-phan-tich-nghiep-vu.md).

### 2.2. Thiết kế cơ sở dữ liệu

Nhóm đã thống nhất và duyệt mô hình gồm **19 bảng**, chia thành các nhóm:
- Tài khoản và cơ cấu tổ chức đào tạo.
- Chương trình đào tạo, học phần và học phần tiên quyết.
- Học kỳ, lớp tín chỉ, phòng học và lịch học.
- Đăng ký tín chỉ và kết quả học tập.
- Đơn giá học phí, hóa đơn, chi tiết hóa đơn và thanh toán.

Các quyết định nghiệp vụ đáng chú ý:
- Lưu lịch sử đăng ký; hủy đăng ký không xóa bản ghi cũ.
- Một sinh viên chỉ có một đăng ký đang hoạt động cho cùng lớp tín chỉ.
- Một sinh viên có tối đa một hóa đơn trong mỗi học kỳ.
- Một hóa đơn được thanh toán một lần và đủ toàn bộ số tiền.
- Chi tiết hóa đơn lưu số tín chỉ, đơn giá áp dụng và thành tiền tại thời điểm lập để bảo toàn dữ liệu lịch sử.

**Minh chứng:** [Thiết kế ERD 19 bảng](../02-thiet-ke-ERD.md).

### 2.3. Phân tích chuẩn hóa

Đã xây dựng tài liệu phân tích khóa và phụ thuộc hàm trên 19 bảng, trình bày chứng minh cho các bảng tiêu biểu như SinhVien, LopTinChi, DonGiaHocPhi, HocPhanChuongTrinh và TaiKhoan; đồng thời ghi nhận các giá trị dẫn xuất được lưu có kiểm soát và những quy tắc liên bảng cần xử lý bằng transaction/procedure.

**Trạng thái:** Bản phân tích 0.1; cần tiếp tục rà soát đối chiếu với DDL và hoàn thiện trước báo cáo cuối.

**Minh chứng:** [Phân tích chuẩn hóa và phụ thuộc hàm 3NF](../03-phan-tich-chuan-hoa-3nf.md).

### 2.4. Xây dựng cơ sở dữ liệu SQL Server

Repository hiện có:
- Script tạo lược đồ gồm 19 bảng, 26 khóa ngoại và 03 filtered unique indexes.
- Script dữ liệu mẫu giả lập.
- 04 views.
- 02 functions.
- 04 stored procedures.
- 03 triggers.
- 07 nonclustered indexes.
- 05 database roles và các lệnh GRANT/REVOKE.
- 22 truy vấn nghiệp vụ.
- 23 SQL smoke assertions và một script chẩn đoán tính toàn vẹn dữ liệu chỉ đọc.

**Mức độ xác nhận:**
- Nhóm đã xác nhận ở giai đoạn trước rằng script tạo schema 19 bảng và script dữ liệu mẫu cơ sở đã chạy trên SQL Server.
- Các views, functions, procedures, triggers, indexes, roles, truy vấn và smoke assertions đã được soạn trong repository nhưng chưa có minh chứng thực thi/kiểm thử trên SQL Server ở thời điểm lập báo cáo.
- 23 SQL smoke assertions không thay thế yêu cầu ít nhất 15 kiểm thử tự động tầng dữ liệu bằng Java/Testcontainers.

**Minh chứng:**
- [Hướng dẫn và thứ tự thực thi database](../../database/README.md).
- [Script tạo schema](../../database/quan-ly-dao-tao-tin-chi.sql).
- [Script dữ liệu mẫu](../../database/du-lieu-mau.sql).
- [Views, functions, procedures, triggers, indexes](../../database/programmability/).
- [Phân quyền database](../../database/security/01-roles-permissions.sql).
- [22 truy vấn nghiệp vụ](../../database/queries/01-truy-van-nghiep-vu.sql).
- [23 SQL smoke assertions](../../database/tests/01-kiem-tra-cau-truc-va-toan-ven.sql).

### 2.5. Kết nối Java với SQL Server

Trong giai đoạn trước, nhóm đã xác nhận kết nối JDBC đến SQL Server thành công bằng dự án Maven trên NetBeans, sử dụng Microsoft SQL Server JDBC Driver và Windows Integrated Authentication.

Tuy nhiên, tại thời điểm chốt báo cáo, chưa có minh chứng kiểm thử các nghiệp vụ Java Swing hoàn chỉnh chạy đầu-cuối với database. Gói dự án Java đã được tiếp nhận để tiếp tục kiểm kê mã nguồn; phần đối chiếu cấu trúc, kiểm tra bảo mật kết nối và tích hợp nghiệp vụ vẫn đang thực hiện.

**Minh chứng hiện có:** tài liệu tiến độ và hướng dẫn kỹ thuật trong repository; cần bổ sung ảnh chụp kết nối thành công/log chạy thực tế vào phụ lục khi nhóm tập hợp được.

## 3. Rà soát kỹ thuật và các vấn đề đang xử lý

Nhóm đã thực hiện ba đợt rà soát tĩnh các script SQL. Rà soát cho thấy các procedure đăng ký/hủy có sử dụng transaction, TRY/CATCH, XACT_ABORT và cơ chế khóa; luồng lập hóa đơn lưu snapshot đơn giá; thanh toán được thiết kế theo nguyên tắc một lần đủ tiền.

Các nội dung cần tiếp tục xử lý và kiểm chứng:
1. Chốt mô hình xác thực danh tính và ranh giới tin cậy giữa ứng dụng Swing/JDBC với SQL Server.
2. Xác định vai trò nghiệp vụ được phép lập hóa đơn.
3. Hoàn thiện phạm vi audit, bao gồm việc có cần ghi nhận sự kiện thanh toán hay không.
4. Xử lý giới hạn kích thước payload audit khi một lệnh DML tác động nhiều dòng.
5. Thiết kế quyền truy cập theo từng sinh viên/giảng viên, tránh đọc dữ liệu ngoài phạm vi cá nhân.
6. Chạy toàn bộ script trên database thử nghiệm, kiểm tra quyền bằng principal riêng và thử đồng thời bằng ít nhất hai phiên SQL.

**Minh chứng rà soát nội bộ:** [Rà soát SQL đợt 1](../noi-bo/ra-soat-tinh-sql-dot-1.md), [Rà soát SQL đợt 2](../noi-bo/ra-soat-sql-dot-2.md) và [Rà soát SQL đợt 3](../noi-bo/ra-soat-tinh-sql-dot-3.md). Đây là tài liệu kỹ thuật nội bộ, không phải kết quả kiểm thử động.

Đợt rà soát thứ ba đã đối chiếu thêm views, functions, 22 truy vấn, diagnostics, audit setup, 23 smoke assertions và xác nhận lại assertion về đăng ký đã lập hóa đơn. Kết luận tĩnh và các rủi ro còn mở được ghi trong tài liệu đợt 3. Nhóm cũng đã tạo [ma trận đối chiếu yêu cầu và minh chứng](ma-tran-doi-chieu-yeu-cau-va-minh-chung.md), trong đó ánh xạ kỹ thuật truy vấn Q01–Q22 và lập checklist E01–E12.

Đã bổ sung [quy trình đo hiệu năng Q06, Q09, Q11](../../database/performance/README.md) và script benchmark. Đây mới là kịch bản đo; bảng kết quả còn trống, chưa có Actual Execution Plan, STATISTICS IO/TIME hoặc số liệu trước/sau index.

## 4. Đối chiếu yêu cầu môn học và phần còn thiếu

| Nhóm yêu cầu | Tiến độ hiện tại | Công việc cần tiếp tục |
|---|---|---|
| Phân tích nghiệp vụ | Có 03 tác nhân, 21 Use Case, 16 quy tắc nghiệp vụ | Rà soát truy vết yêu cầu và hoàn thiện sơ đồ |
| ERD và thiết kế | Đã duyệt 19 bảng | Bổ sung hình ERD chất lượng báo cáo, đối chiếu DDL |
| Chuẩn hóa 3NF | Có bản phân tích 0.1 | Rà soát phụ thuộc hàm, hoàn thiện thuyết minh |
| DDL và dữ liệu | Schema/seed cơ sở đã được xác nhận chạy trước đó | Migration tái lập, kiểm tra ràng buộc và FK actions |
| Dữ liệu lớn | Chưa đạt yêu cầu dữ liệu mẫu quy mô lớn | Sinh tối thiểu 10.000 giao dịch và 100.000 dòng ở một bảng |
| View/procedure/function/trigger/index | Đã soạn các script tương ứng | Thực thi, sửa lỗi và lưu kết quả |
| Truy vấn nghiệp vụ | Đã soạn 22 truy vấn | Chạy và lưu kết quả thực tế |
| Tối ưu hiệu năng | Có 07 index nonclustered | Đo execution plan/logical reads trước và sau trên ít nhất 03 truy vấn |
| Giao dịch đồng thời | Đã thiết kế một số cơ chế transaction/locking | Tái hiện tình huống đồng thời và lưu kết quả hai phiên SQL |
| Phân quyền | Có 05 database roles và GRANT/REVOKE | Tạo principal thử nghiệm, xác minh quyền cho phép/từ chối |
| Backup/restore | Chưa có minh chứng | Tạo backup và diễn tập phục hồi |
| Ứng dụng Java Swing | Đã xác nhận JDBC kết nối thành công ở giai đoạn trước | Hoàn thiện tối thiểu 06 nghiệp vụ đầu-cuối, tích hợp stored procedure |
| Kiểm thử tự động | Chưa có bộ kiểm thử Java/Testcontainers đạt yêu cầu | Xây dựng ít nhất 15 test trên database thật |
| Docker Compose/migration | Chưa hoàn thành | Đóng gói quy trình khởi tạo trên máy sạch |
| Báo cáo cuối, slide, video | Đang chuẩn bị nội dung | Hoàn thiện báo cáo 30–50 trang, slide 15 phút và video demo tối đa 7 phút |

### Khác biệt cần xin ý kiến giảng viên

Yêu cầu trong slide có đề cập ORM và OpenAPI/Swagger, trong khi stack nhóm đã thống nhất là Java Swing + JDBC. JDBC không đồng nghĩa với ORM và chưa có tài liệu Swagger thì không thể xem là đã đáp ứng tiêu chí này. Nhóm cần xin ý kiến giảng viên về phương án xử lý khác biệt công nghệ trước khi chốt sản phẩm cuối.

## 5. Kế hoạch công việc tiếp theo

1. Kiểm kê và hoàn thiện dự án Java Maven/NetBeans; đối chiếu cấu hình JDBC, cấu trúc lớp và các nghiệp vụ hiện có.
2. Chạy bộ script SQL theo đúng thứ tự trên database thử nghiệm; ghi lại lỗi, kết quả và ảnh minh chứng.
3. Hoàn thiện phân quyền, audit và kiểm thử giao dịch đồng thời sau khi chốt mô hình danh tính.
4. Xây dựng dữ liệu kiểm thử quy mô lớn, truy vấn đo hiệu năng và backup/restore.
5. Hoàn thiện các chức năng Java Swing, kiểm thử tự động và tích hợp stored procedure.
6. Hoàn thiện báo cáo Word/PDF, phụ lục từ điển dữ liệu, phân công thành viên, slide và video demo.

## 6. Kết luận tiến độ

Đến ngày 17/12/2026, nhóm đã hình thành được nền tảng phân tích nghiệp vụ, thiết kế ERD 19 bảng, tài liệu chuẩn hóa và một bộ script SQL tương đối đầy đủ cho các nghiệp vụ chính. Schema và dữ liệu mẫu cơ sở đã được xác nhận chạy trong giai đoạn trước; kết nối JDBC SQL Server cũng đã được xác nhận thành công.

Các phần cần ưu tiên để chuyển từ mức thiết kế/soạn thảo sang sản phẩm kiểm chứng gồm: thực thi và kiểm thử các SQL objects mới, hoàn thiện bảo mật và phân quyền, ứng dụng Java Swing đầu-cuối, dữ liệu lớn, đo hiệu năng, kiểm thử đồng thời, backup/restore và kiểm thử tự động. Vì vậy, đồ án đang ở giai đoạn hoàn thiện nền tảng và kiểm chứng triển khai; chưa phải phiên bản hoàn chỉnh để nghiệm thu cuối kỳ.

---

**Ghi chú khi nộp:** Nhóm nên đính kèm ảnh SSMS thể hiện 19 bảng và dữ liệu mẫu đã nạp; ảnh/log JDBC kết nối thành công; ảnh cấu trúc repository và các tài liệu minh chứng nêu trên. Chỉ bổ sung ảnh/kết quả có thật, không tạo ảnh minh họa thay cho kết quả chạy.
