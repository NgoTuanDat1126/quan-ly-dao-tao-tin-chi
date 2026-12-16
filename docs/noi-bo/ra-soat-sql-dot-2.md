# RÀ SOÁT TĨNH SQL – ĐỢT 2

- Ngày rà soát: 17/12/2026.
- Phạm vi: stored procedure đăng ký/hủy, lập hóa đơn/thanh toán, trigger, phân quyền, index và smoke tests.
- Cách rà soát: đọc mã SQL trên nhánh mặc định của repository; **không thực thi trên SQL Server**.
- Mục tiêu: ghi nhận điểm cần xử lý trước khi nhóm chạy thử. Đây không phải kết luận kiểm thử động.

## 1. Kết luận tổng quát

Các script đã có cấu trúc tương đối đầy đủ cho các luồng đăng ký/hủy, lập hóa đơn snapshot và thanh toán toàn bộ một lần. Có sử dụng transaction, TRY/CATCH, XACT_ABORT, application lock và locking hints ở các điểm quan trọng. Tuy nhiên, chưa đủ căn cứ tuyên bố an toàn đồng thời hoặc bảo mật đầu-cuối khi chưa chạy trên SQL Server với principal và phiên kết nối riêng.

Các điểm ưu tiên cao vẫn nằm ở ranh giới xác thực danh tính, phân quyền người lập hóa đơn, phạm vi audit và khả năng truy cập dữ liệu theo từng sinh viên/giảng viên.

## 2. Phát hiện

### R6 – Procedure lập hóa đơn chưa kiểm tra vai trò người lập

**Mức độ:** Cao – cần xử lý trước khi demo phân quyền.

Trong `sp_LapHoaDonHocPhi`, tham số `@MaTaiKhoanLap` chỉ được kiểm tra tài khoản tồn tại và đang hoạt động. Procedure chưa kiểm tra `VaiTro` có phải vai trò được phép lập hóa đơn hay không. Tài liệu nghiệp vụ hiện mô tả quản trị viên/phòng đào tạo là bên lập hóa đơn; database hiện có các vai trò QUAN_TRI, SINH_VIEN, GIANG_VIEN và các database role riêng.

**Ảnh hưởng:** Nếu một principal ứng dụng có thể gọi procedure và tự truyền mã tài khoản hợp lệ, kiểm tra hiện tại chưa chứng minh tài khoản đó có quyền lập hóa đơn.

**Hướng xử lý:** Chốt vai trò nghiệp vụ nào được phép lập hóa đơn; sau đó kiểm tra vai trò trong procedure và đồng thời giới hạn quyền EXECUTE cho database role phù hợp. Không tự thêm vai trò mới khi chưa được duyệt.

### R7 – Audit đăng ký có thể bị cắt nội dung khi DML nhiều dòng

**Mức độ:** Trung bình – cao đối với yêu cầu kiểm toán.

Trigger `trg_DangKyTinChi_Audit` tạo JSON từ toàn bộ các dòng trong `inserted`/`deleted`, sau đó ghép vào `@Information NVARCHAR(4000)` và dùng LEFT(..., 4000). Với thao tác nhiều dòng hoặc payload lớn, phần cuối có thể bị cắt. Sự kiện audit vẫn có thể được ghi nhưng không còn đầy đủ danh sách thay đổi.

**Ảnh hưởng:** Bản ghi audit không đảm bảo lưu đủ chi tiết cho một câu lệnh DML tác động nhiều dòng.

**Hướng xử lý:** Chốt phạm vi audit cần lưu từng dòng hay chỉ cần thông tin tóm tắt; cân nhắc giới hạn số dòng mỗi sự kiện hoặc cơ chế ghi nhiều sự kiện. Phải thử với DML nhiều dòng và kiểm tra nội dung thực tế trong file audit trước khi kết luận.

### R8 – Phạm vi audit hiện chưa bao gồm giao dịch thanh toán

**Mức độ:** Trung bình – cần đối chiếu yêu cầu trigger audit.

Trigger audit hiện gắn trên `DangKyTinChi`; trigger thanh toán chỉ xác thực số tiền và cập nhật trạng thái hóa đơn. Chưa thấy sự kiện audit riêng cho việc ghi nhận thanh toán.

**Ảnh hưởng:** Nếu yêu cầu kiểm toán bao gồm cả nghiệp vụ tài chính, lịch sử thanh toán hiện chưa có cơ chế audit tương đương. Bảng `ThanhToan` vẫn lưu dữ liệu giao dịch, nhưng dữ liệu giao dịch không đồng nghĩa với nhật ký audit về người thực hiện, ứng dụng và ngữ cảnh thao tác.

**Hướng xử lý:** Xác nhận phạm vi audit theo yêu cầu môn học/nhóm. Nếu cần audit thanh toán, thiết kế sự kiện riêng mà không tự ý thêm bảng thứ 20; có thể tiếp tục nghiên cứu SQL Server Audit.

### R9 – Phân quyền sinh viên/giảng viên chưa đủ để ứng dụng dùng trực tiếp

**Mức độ:** Cao – chặn nghiệm thu phân quyền đầu-cuối.

Các role `role_sinh_vien` và `role_giang_vien` hiện chỉ được SELECT view tổng quan lớp tín chỉ. Chưa có view/procedure giới hạn theo danh tính cho sinh viên xem đăng ký, kết quả và hóa đơn của chính mình; giảng viên xem lớp được phân công và cập nhật điểm của lớp đó.

**Ảnh hưởng:** Chưa thể chứng minh các vai trò thực hiện đầy đủ chức năng được mô tả trong nghiệp vụ mà vẫn bảo đảm chỉ xem/sửa dữ liệu thuộc phạm vi của mình.

**Hướng xử lý:** Cần thống nhất mô hình danh tính SQL trước (principal riêng theo người dùng, hoặc tầng dịch vụ đáng tin cậy). Sau đó mới thiết kế các view/procedure theo người dùng và cấp quyền tương ứng. Không cấp quyền đọc trực tiếp toàn bảng cho sinh viên/giảng viên.

### R10 – Tham số MaTaiKhoan chưa tự chứng minh danh tính người gọi

**Mức độ:** Cao – vấn đề kiến trúc bảo mật.

Các procedure đăng ký/hủy nhận `@MaTaiKhoan`; procedure lập hóa đơn nhận `@MaTaiKhoanLap`. Với một SQL login dùng chung cho toàn ứng dụng, SQL Server không tự chứng minh người gọi thực sự là chủ tài khoản được truyền vào. Việc Java kiểm tra BCrypt và vai trò là cần thiết, nhưng chỉ tạo ranh giới bảo mật khi tầng Java là dịch vụ đáng tin cậy và người dùng cuối không có thông tin kết nối SQL trực tiếp.

**Ảnh hưởng:** Nếu người dùng cuối có thể tự kết nối SQL hoặc gọi procedure với ID tùy ý, có thể giả mạo danh tính trong tham số.

**Hướng xử lý:** Chọn một mô hình rõ ràng: (a) ứng dụng/tầng dịch vụ tin cậy là nơi duy nhất giữ SQL credential và kiểm tra danh tính; hoặc (b) principal SQL riêng và cơ chế ánh xạ danh tính có kiểm chứng. Không chia sẻ SQL credential với sinh viên/giảng viên. Việc chọn mô hình cần được phản ánh trong kiến trúc và báo cáo.

## 3. Điểm tích cực đã thấy trong mã

- Procedure đăng ký và hủy có transaction, TRY/CATCH, XACT_ABORT và rollback khi lỗi.
- Đăng ký dùng application lock theo sinh viên và lớp tín chỉ; có kiểm tra trạng thái lớp, thời gian, đăng ký đang hoạt động, sĩ số và trùng lịch.
- Hủy đăng ký giữ lại bản ghi lịch sử và từ chối tự động hủy khi đăng ký đã nằm trong chi tiết hóa đơn.
- Lập hóa đơn chụp số tín chỉ/đơn giá vào chi tiết và tính tổng trong cùng transaction; có kiểm tra đơn giá còn thiếu và ngăn tạo hóa đơn trùng theo sinh viên/học kỳ.
- Thanh toán kiểm tra trạng thái hóa đơn, số tiền phải bằng toàn bộ tổng tiền và không cho ghi nhận lần hai; trigger khóa sửa/xóa giao dịch đã ghi nhận.
- Trigger chi tiết hóa đơn kiểm tra quan hệ sinh viên/học kỳ, trạng thái đăng ký, số tín chỉ và đơn giá; đồng bộ lại tổng hóa đơn theo các dòng bị tác động.
- Script smoke test có 23 assertion, gồm kiểm tra cấu trúc, đối chiếu hóa đơn, thanh toán, sĩ số, trùng lịch phòng và trùng lịch sinh viên. Tuy nhiên, đây mới là script đã viết, chưa phải kết quả chạy test.

## 4. Trạng thái các phát hiện trước đó

Các vấn đề R1–R5 tại [đợt rà soát SQL 1](ra-soat-tinh-sql-dot-1.md) vẫn cần được xem cùng tài liệu này. R10 ở đây diễn đạt rõ hơn ranh giới danh tính; R9 tập trung vào phạm vi dữ liệu cá nhân của sinh viên/giảng viên. Không coi việc ghi chú phát hiện là đã khắc phục.

## 5. Việc cần làm trước khi chốt SQL

1. Chốt mô hình danh tính và ranh giới tin cậy của ứng dụng.
2. Chốt vai trò được phép lập hóa đơn.
3. Chốt phạm vi audit có bao gồm thanh toán hay không.
4. Quyết định cách xử lý payload audit nhiều dòng để không mất chi tiết cần thiết.
5. Bổ sung view/procedure theo phạm vi sinh viên và giảng viên sau khi chốt mô hình danh tính.
6. Chạy toàn bộ script trên database thử nghiệm theo đúng thứ tự trong `database/README.md`.
7. Chạy smoke assertions, kiểm tra quyền bằng các principal khác nhau và thử đồng thời bằng ít nhất hai phiên SQL.
8. Lưu kết quả thực tế; chỉ sau đó mới cập nhật trạng thái thành ĐÃ KIỂM CHỨNG.

## 6. Tài liệu đã rà soát

- `database/programmability/03-procedures-dang-ky-hoc-phi.sql`
- `database/programmability/04-procedures-hoa-don-thanh-toan.sql`
- `database/programmability/05-triggers.sql`
- `database/security/01-roles-permissions.sql`
- `database/programmability/06-indexes.sql`
- `database/tests/01-kiem-tra-cau-truc-va-toan-ven.sql`

**Kết luận:** Đây là rà soát tĩnh từ mã nguồn repository. Chưa có thay đổi SQL trong đợt này và chưa có script nào được thực thi trên SQL Server trong lần rà soát này.
