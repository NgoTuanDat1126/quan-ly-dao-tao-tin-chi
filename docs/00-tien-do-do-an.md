# Theo dõi tiến độ đồ án – Quản lý đào tạo tín chỉ

Đối chiếu tiêu chí gốc tại [00-yeu-cau-do-an.md](00-yeu-cau-do-an.md). Trạng thái chỉ đổi sang “Hoàn thành” khi có minh chứng.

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
| Phân tích nghiệp vụ ban đầu | Hoàn thành bản đã duyệt | docs/01-phan-tich-nghiep-vu.md; cần rà soát đủ 3 tác nhân, 15 Use Case, 10 BR theo slide |
| ERD | Hoàn thành bản đã duyệt | docs/02-thiet-ke-ERD.md; 19 bảng; cần bổ sung chứng minh 3NF/phụ thuộc hàm ít nhất 3 bảng |
| SQL tạo lược đồ | Đã chạy thành công | database/quan-ly-dao-tao-tin-chi.sql; 19 bảng, 26 FK, 3 filtered unique indexes theo kết quả người dùng báo |
| Cập nhật NhomHocPhan | Đã chạy thành công | database/cap-nhat-nhom-hoc-phan.sql |
| Dữ liệu mẫu cơ sở | Đã chạy thành công | database/du-lieu-mau.sql; người dùng xác nhận chạy thành công; số lượng: 6 tài khoản, 3 SV, 2 GV, 5 học phần, 4 lớp tín chỉ, 5 đăng ký, 2 hóa đơn, 3 chi tiết hóa đơn, 1 thanh toán |
| JDBC SQL Server | Kết nối thành công | Maven trên NetBeans 31; mssql-jdbc 13.6.3.jre11; Windows integrated authentication; DBConnection và TestConnection chạy thành công |
| Word/PDF report | Chưa thực hiện | Triển khai theo 8 chương; soạn Word, cuối cùng xuất PDF |

## 3. Checklist theo yêu cầu giảng viên

| Tiêu chí | Trạng thái hiện tại | Việc còn lại |
|---|---|---|
| ≥3 tác nhân, ≥15 Use Case, ≥10 BR | Cần rà soát | Đếm và bổ sung nếu thiếu |
| ERD ≥10 thực thể, quan hệ đủ loại, thực thể yếu/phân cấp | Đã có 19 bảng; chưa xác minh hết điều kiện ERD | Đối chiếu sơ đồ |
| 3NF và chứng minh phụ thuộc hàm ≥3 bảng | Chưa có minh chứng đầy đủ | Viết phân tích chuẩn hóa |
| ≥12 bảng, đủ ràng buộc và migration | Một phần hoàn thành | Kiểm toán DEFAULT, FK actions, migration tái lập |
| Từ điển dữ liệu mọi cột | Chưa xác minh | Tạo phụ lục đầy đủ |
| 10.000 giao dịch + 100.000 dòng một bảng | Chưa đạt | Viết script sinh dữ liệu lớn, kiểm tra ràng buộc |
| ≥20 truy vấn nghiệp vụ | Chưa thực hiện | Tạo database/queries.sql |
| ≥3 view | Chưa thực hiện | Tạo view, gồm view phân quyền |
| ≥3 procedure, ≥2 function | Chưa thực hiện | Viết và kiểm thử |
| ≥2 trigger | Chưa thực hiện | Trigger nghiệp vụ và audit |
| ≥5 index; đo ≥3 truy vấn trước/sau | Mới có 3 filtered unique indexes đã xác nhận | Bổ sung chỉ mục và số đo execution plan |
| Giao dịch/đồng thời | Chưa thực hiện | Kịch bản lớp còn 1 chỗ, nhiều SV đăng ký đồng thời |
| ≥3 vai trò CSDL, GRANT/REVOKE | Chưa thực hiện | Tạo role và quyền tối thiểu; ứng dụng không dùng admin |
| Backup/restore | Chưa thực hiện | Script và demo phục hồi |
| ≥6 nghiệp vụ ứng dụng; gọi ≥1 procedure | Chưa thực hiện | Xây dựng Java Swing, gọi stored procedure |
| ≥15 test tự động trên CSDL thật | Chưa thực hiện | Kiểm thử tầng dữ liệu; đối chiếu Testcontainers với SQL Server |
| Docker Compose dựng toàn hệ thống | Chưa thực hiện | Đóng gói SQL Server, migration, seed và app |
| Báo cáo PDF 30–50 trang | Chưa thực hiện | Soạn Word theo 8 chương, xuất PDF |
| Slide bảo vệ 15 phút, video ≤7 phút | Chưa thực hiện | Làm sau khi ứng dụng và báo cáo ổn định |

## 4. Điểm cần giải quyết
1. Slide có DT04 “Đăng ký học phần” với yêu cầu: lớp còn 1 chỗ, 50 sinh viên đăng ký đồng thời; CTE đệ quy liệt kê chuỗi tiên quyết. Cần xác nhận đây có phải mã đề tài chính thức của nhóm hay chỉ là đề tài gần miền nghiệp vụ.
2. Slide yêu cầu ORM và OpenAPI/Swagger, trong khi stack đã thống nhất là Java Swing + JDBC. Đây là khác biệt cần ghi nhận và hỏi giảng viên; không tự nhận JDBC tương đương ORM hoặc Swagger không cần thiết.
3. Slide yêu cầu migration tool, Docker Compose, Testcontainers. SQL script chạy thủ công và JDBC thành công chưa đáp ứng các tiêu chí này.
4. Mật khẩu mẫu dùng BCrypt; cần kiểm tra đăng nhập thực tế và thiết kế lưu bí mật an toàn.
5. Dữ liệu mẫu hiện tại chỉ có vài bản ghi; không đạt yêu cầu dữ liệu lớn.
6. Báo cáo cuối theo slide là PDF; Word là bản soạn thảo trung gian.

## 5. Quy tắc cập nhật
- Sau mỗi mốc lớn, cập nhật bảng trạng thái và liên kết minh chứng.
- Không đánh dấu hoàn thành chỉ vì đã viết code; cần chạy và kiểm tra.
- Khi người dùng duyệt thay đổi thiết kế/nghiệp vụ, cập nhật tài liệu thiết kế trước khi triển khai.
- Mọi thay đổi GitHub tuân theo quy trình duyệt đã thống nhất.
