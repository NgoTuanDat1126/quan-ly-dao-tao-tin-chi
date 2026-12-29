

# Hướng dẫn Swing · JDK 26

## Điều kiện trước khi đăng nhập

Cần database đã có API V10, tìm sinh viên V11 và hồ sơ/benchmark V12. Xem [migration QA](../database/migrations/README.md). Không áp dụng trực tiếp chuỗi dựng sạch lên DB có dữ liệu.

Cấu hình qua biến môi trường của tiến trình trước khi mở NetBeans. Không có cơ chế tự đọc .env.

- QLTTC_DB_SERVER mặc định localhost, QLTTC_DB_INSTANCE mặc định SQLEXPRESS. Đặt tên máy đúng chứng chỉ.
- QLTTC_DB_NAME mặc định QuanLyDaoTaoTinChi_Benchmark hoặc dùng DB QA dạng QLTTC_QA_Migrate_ và 12 ký tự hex thường.
- QLTTC_DB_PROFILE mặc định strict. Chỉ profile local với localhost và SQLEXPRESS cho phép bỏ xác minh chứng chỉ khi dùng Windows Authentication hoặc khi dùng SQL Authentication vào đúng Benchmark. TLS vẫn mã hóa. Chỉ dùng ngoại lệ trên máy phát triển tin cậy.
- QLTTC_DB_AUTH mặc định windows. Nếu sql, cấp QLTTC_DB_USER và QLTTC_DB_PASSWORD trong môi trường tiến trình bảo mật. Không phân phối thông tin đăng nhập SQL chung. Không in hoặc lưu mật khẩu vào repo.
- Cần principal riêng có role_ung_dung, không sysadmin/db_owner/CONTROL. Dao kiểm tra trên từng kết nối ứng dụng. TestConnection cũ chỉ chẩn đoán metadata Benchmark, không đảm bảo đủ quyền hoặc có V10.
- Ứng dụng desktop là demo tin cậy với dữ liệu giả. Các procedure cũ tin ID do ứng dụng truyền. Không triển khai trực tiếp lên máy khách không đáng tin, cần backend xác thực và kiểm tra quyền phía máy chủ.

## Thao tác

Đăng nhập với tên tài khoản đang hoạt động và hash BCrypt $2a$ hợp lệ. Sinh viên chọn lớp phía trên để đăng ký, chọn đăng ký phía dưới để hủy và xem điểm. Có bộ lọc lớp theo mã, học phần hoặc tên trong bảng. Giảng viên chọn lớp để tự tải danh sách; chỉ sinh viên có đăng ký DANG_KY được nhập điểm. Nếu danh sách trống, sinh viên phải đăng ký (không dùng đăng ký đã hủy). Quản trị viên thấy tối đa 50 sinh viên, gồm mã SV và tên tài khoản; tìm theo mã hoặc tài khoản, có thể nhập một phần mã. Chọn sinh viên và lớp đại diện cho kỳ, xác nhận lập hóa đơn. Tab Học phí hiển thị hóa đơn và chi tiết theo quyền. Quản trị viên chỉ xác nhận khi đã nhận đủ tiền. Dùng Tải lại sau gián đoạn để tránh thao tác lặp. Đăng xuất khi kết thúc.

## Kiểm thử SQL Server thật

Chỉ dùng máy phát triển Windows có SQL Server Express cục bộ, audit đã bật sẵn, quyền dựng và dọn DB QA, JDK 26, Maven và native DLL. Kiểm tra thư mục database/migrations đã rà soát của dự án trước khi chạy. Trong PowerShell 7 tại app:

    ./Run-DataTests.ps1 -Migration ../database/migrations

Script tạo DB tên ngẫu nhiên, bootstrap database audit, migrate với Flyway qua Maven, đặt QLTTC_TEST_DB tạm thời, chạy DataTest và yêu cầu đủ 15 ca không skip trước khi DROP DB vừa tạo trong finally. Không chạy song song. Nếu mất điện phải đối chiếu đúng DB QA vừa tạo trước khi dọn. Không tự đặt QLTTC_TEST_DB vào DB dùng lâu dài. Dữ liệu từng ca commit riêng theo mã ngẫu nhiên, kiểm tra lại qua kết nối độc lập. Dọn ở cấp DB vì trigger cấm xóa thanh toán. Kết nối quản trị Windows phát triển chỉ cấp fixture. DAO kiểm thử dùng EXECUTE AS USER WITHOUT LOGIN trong DB QA và đóng kết nối sau mỗi lần. Không coi đây là xác nhận SQL login ứng dụng thật.

15 ca gồm danh mục và kiểm tra mật khẩu sai, đăng ký, trùng, đầy, trùng lịch, tiên quyết 3,99 và 4,00, hủy đúng/sai chủ, điểm đúng/sai giảng viên, snapshot giá, trả đủ/thiếu và CHECK tín chỉ. Không có QLTTC_TEST_DB thì JUnit bỏ qua 15 ca. Chưa có Testcontainers. Khi chuyển sang container cần cấp SQL Server riêng cùng Audit, dùng migration giống nhau, thay factory fixture và quản lý vòng đời container thay cho Run-DataTests.

## Tài khoản demo tùy chọn

Chỉ trong một DB QA V10 mới riêng do người vận hành quản lý, không dùng DB tạm đã bị script dọn. V9 chứa hash giả. Đặt QLTTC_TEST_DB đúng tên QA và chạy lớp test DemoAccounts từ terminal tương tác với classpath test, JDBC, jBCrypt và JUnit sau test-compile. Lớp yêu cầu nhập kín mật khẩu mới cho DEMO_QUAN_TRI, DEMO_GIANG_VIEN và DEMO_SINH_VIEN, không ghi đè tài khoản cũ. Chỉ dùng với seed V9 gốc, giảng viên và lớp sinh viên ID 1. Không tạo SQL login. Demo đăng ký phụ thuộc ngày mở lớp seed. Để chạy Swing đặt QLTTC_DB_NAME trỏ cùng QA và dùng principal ứng dụng riêng.

**Cập nhật 29/12:** Maven JDK26 compile PASS sau cải tiến UI; V11 tìm danh sách trống, phần mã, mã và tài khoản chính xác qua JDBC riêng PASS, từ chối sinh viên 51307. Không thay đổi dữ liệu đăng ký; chưa xác minh người dùng thao tác trực tiếp giao diện mới. 15/15 JUnit đã chạy ở V10, không ghi là chạy lại toàn bộ ở V11.

**Cập nhật 30/12:** Mã lớp hiển thị mã nhóm, mã học kỳ hiển thị nhãn kỳ; cột Mã ĐK cá nhân là thứ tự đăng ký trong lịch sử từng sinh viên (DK001, DK002...), không phải khóa dùng chung toàn hệ thống. Hệ thống vẫn sử dụng ID thực khi ghi dữ liệu. Danh mục mặc định ẩn nhóm SEED-BENCH- để dễ demo; bật Hiện benchmark khi cần. Đã build và kiểm tra 8 điều kiện hiển thị/ánh xạ với JDBC thật, chưa xác nhận thao tác trực tiếp cửa sổ mới.

**V12:** Ô Hiện benchmark mặc định tắt, áp dụng cho cả lớp và danh sách sinh viên quản trị; bật để xem/tìm dữ liệu đo hiệu năng. Tên/mã người đăng nhập xuất hiện phía trên. Trạng thái, điểm, ngày, tiền đã định dạng tiếng Việt; mã đăng ký cá nhân không thay khóa chính. Bộ demo mới có học kỳ chưa có hóa đơn để diễn tập từ đầu; không hủy đăng ký đã đưa vào hóa đơn hay sửa thanh toán cũ.

Hồi quy V12 trên SQL Server QA riêng: 15/15 DataTest, 0 lỗi/skip (26,709 s), cleanup thành công; chưa chạy Testcontainers.
