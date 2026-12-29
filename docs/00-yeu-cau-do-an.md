# Yêu cầu đồ án Cơ sở dữ liệu – Tài liệu gốc

Nguồn: Slide “Đồ án Cơ sở dữ liệu K75”, giảng viên ThS. Đặng Thị Kim Anh, Bộ môn HTTT – Khoa CNTT, UTT.
Mục đích: Chuyển yêu cầu trong slide thành checklist có thể đối chiếu xuyên suốt dự án. Slide gốc là căn cứ ưu tiên nếu có khác biệt trong diễn giải.

## 1. Chuẩn đầu ra
- CLO1: Phân tích nghiệp vụ, mô hình hóa dữ liệu bằng ERD và lược đồ quan hệ/mô hình tài liệu.
- CLO2: Chuẩn hóa ít nhất 3NF, thiết kế CSDL vật lý có đủ ràng buộc toàn vẹn.
- CLO3: Truy vấn phức tạp, view, stored procedure, function, trigger.
- CLO4: Tối ưu bằng chỉ mục và đọc kế hoạch thực thi.
- CLO5: Giao dịch, truy cập đồng thời, phân quyền, sao lưu và phục hồi.
- CLO6: Tích hợp CSDL vào ứng dụng, migration và kiểm thử.
- CLO7: Làm việc nhóm, Git, báo cáo kỹ thuật và thuyết trình.

## 2. Yêu cầu chung

### Phân tích và thiết kế
- [ ] Ít nhất 3 tác nhân, 15 Use Case, 10 quy tắc nghiệp vụ có mã BR01, BR02...
- [ ] ERD ít nhất 10 thực thể; có quan hệ 1–1, 1–n, n–n; có ít nhất một thực thể yếu hoặc phân cấp.
- [ ] Mọi bảng đạt ít nhất 3NF; chứng minh phụ thuộc hàm cho ít nhất 3 bảng.
- [ ] Nếu phi chuẩn hóa, nêu lý do và cách bảo đảm nhất quán.
- [ ] Lược đồ vật lý ít nhất 12 bảng; có PK, FK (nêu ON DELETE/UPDATE), UNIQUE, CHECK, NOT NULL, DEFAULT.
- [ ] Tạo CSDL bằng công cụ migration.
- [ ] Từ điển dữ liệu cho mọi cột: kiểu dữ liệu, ràng buộc, ý nghĩa, ví dụ.
- [ ] Dữ liệu mẫu: ít nhất 10.000 bản ghi ở bảng giao dịch chính và ít nhất 100.000 bản ghi ở một bảng để đo hiệu năng; sinh bằng script, có tiếng Việt và thỏa ràng buộc.

### Truy vấn và lập trình CSDL
- [ ] Ít nhất 20 truy vấn nghiệp vụ, mỗi truy vấn trả lời một câu hỏi nghiệp vụ.
- [ ] Có JOIN ít nhất 3 bảng, OUTER JOIN, GROUP BY + HAVING, truy vấn con tương quan, CTE (trong đó có CTE đệ quy), window function, phép chia hoặc NOT EXISTS.
- [ ] Ít nhất 3 VIEW; trong đó một VIEW phục vụ phân quyền (ẩn cột hoặc hàng nhạy cảm).
- [ ] Ít nhất 3 stored procedure và 2 function; có tham số, xử lý lỗi và giao dịch bên trong.
- [ ] Ít nhất 2 trigger: một bảo đảm quy tắc nghiệp vụ CHECK không diễn đạt được; một ghi nhật ký kiểm toán.
- [ ] Ít nhất 5 chỉ mục có lý do; có một composite và một covering hoặc partial.
- [ ] Đo kế hoạch/thời gian thực thi trước và sau tối ưu cho ít nhất 3 truy vấn chậm.

### Giao dịch, bảo mật, ứng dụng và vận hành
- [ ] Tái hiện ít nhất một lỗi đồng thời có thật (lost update, đặt trùng, âm tồn kho...) và khắc phục bằng khóa, mức cô lập hoặc ràng buộc.
- [ ] Minh chứng bằng k6, JMeter hoặc hai phiên SQL chạy song song.
- [ ] Ít nhất 3 vai trò CSDL; GRANT/REVOKE theo nguyên tắc quyền tối thiểu.
- [ ] Ứng dụng không dùng tài khoản quản trị CSDL.
- [ ] Truy vấn tham số hóa; mật khẩu BCrypt/Argon2; bí mật đặt trong biến môi trường.
- [ ] Có script backup/restore và trình diễn phục hồi sau khi xóa nhầm dữ liệu.
- [ ] Ít nhất 6 nghiệp vụ chính chạy đầu-cuối qua ORM; gọi ít nhất một stored procedure; tài liệu OpenAPI/Swagger; giao diện đủ dùng.
- [ ] Ít nhất 15 ca kiểm thử tự động cho tầng dữ liệu trên CSDL thật (Testcontainers), gồm ca vi phạm ràng buộc.
- [ ] docker compose up dựng CSDL, chạy migration, seed và ứng dụng trên máy sạch.

## 3. Yêu cầu riêng theo đề tài
Slide liệt kê kịch bản riêng cho DT01–DT10. Dự án hiện tại là quản lý đào tạo tín chỉ, gần miền nghiệp vụ DT04 “Đăng ký học phần”, nhưng stack và hệ QTCSDL DT04 trong slide là Django ORM/MySQL. Nhóm đang dùng Java Swing/NetBeans/SQL Server theo lựa chọn đã thống nhất. Cần xác nhận mã đề tài chính thức và yêu cầu riêng tương ứng với giảng viên; không tự nhận DT04 nếu chưa được xác nhận.
- Kịch bản DT04: lớp còn 1 chỗ, 50 sinh viên đăng ký cùng lúc; CTE đệ quy liệt kê chuỗi tiên quyết.

## 4. Sản phẩm nộp và báo cáo
Bốn sản phẩm:
1. Repo mã nguồn, tag final (nơi chấm chính).
2. Báo cáo PDF 30–50 trang.
3. Slide bảo vệ trình bày 15 phút.
4. Video demo tối đa 7 phút.

Repo cần có:
- README.md, CONTRIBUTING.md: hướng dẫn chạy trong tối đa 5 lệnh, phiên bản công nghệ, phân công thành viên.
- docker-compose.yml, .env.example: dựng hệ thống, mẫu biến môi trường, không chứa bí mật.
- docs/: ERD gốc và ảnh xuất, báo cáo PDF, slide.
- database/migrations/, seed/: DDL qua migration, script sinh dữ liệu chạy lại được.
- database/programmability/, security/: view, procedure, function, trigger, vai trò và GRANT/REVOKE.
- database/queries.sql, performance/, backup/: truy vấn có chú thích câu hỏi, đo trước/sau, sao lưu/phục hồi.
- app/, tests/: mã ứng dụng, kiểm thử dữ liệu và đồng thời.

### Cấu trúc báo cáo 8 chương
1. Tổng quan: bài toán, phạm vi, công nghệ và lý do chọn.
2. Phân tích yêu cầu: tác nhân, use case, quy tắc nghiệp vụ.
3. Thiết kế CSDL: ERD, chuẩn hóa, lược đồ vật lý, phương án đã loại.
4. Cài đặt CSDL: ràng buộc, view, thủ tục, trigger, phân quyền.
5. Truy vấn và tối ưu: truy vấn tiêu biểu, chỉ mục, EXPLAIN trước/sau.
6. Giao dịch, đồng thời: kịch bản lỗi, nguyên nhân, giải pháp, kết quả.
7. Tích hợp ứng dụng: kiến trúc, ánh xạ ORM, kiểm thử, yêu cầu riêng.
8. Kết luận: kết quả, hạn chế, hướng mở rộng.

### Định dạng báo cáo
- 30–50 trang; Times New Roman 13; giãn dòng 1,3.
- Lề trái 3 cm, các lề còn lại 2 cm.
- Trích dẫn IEEE hoặc APA.
- Phụ lục: từ điển dữ liệu và bảng phân công.
- Báo cáo PDF là sản phẩm nộp; Word là bản soạn thảo trung gian.

## 5. Mốc tiến độ
- M1 – tuần 2: đặc tả yêu cầu.
- M2 – tuần 5: ERD, chuẩn hóa, DDL chạy được.
- M3 – tuần 7: ít nhất 20 truy vấn, view, procedure, trigger, vai trò.
- M4 – tuần 10: 6 nghiệp vụ chạy đầu-cuối, ít nhất 15 test.
- Tuần 12: nộp cuối, tag final.
- Tuần 13: bảo vệ (15 phút trình bày, 10 phút demo, 15 phút vấn đáp).

## 6. Đánh giá và quy định
- Quá trình 40%: M1 5%, M2 15%, M3 10%, M4 10%.
- Cuối kỳ 60%: thiết kế CSDL 15%, lập trình CSDL/phân quyền 10%, hiệu năng/giao dịch đồng thời 10%, yêu cầu riêng/ứng dụng/kiểm thử/Docker 10%, báo cáo và slide 5%, bảo vệ/vấn đáp cá nhân 10%.
- Repo là nơi chấm chính; sinh viên phải giải thích được mọi dòng SQL mình commit.
- Git: commit bằng tài khoản cá nhân, làm nhánh riêng, merge qua PR có ít nhất một reviewer; không commit bí mật, không sửa lịch sử sau tag.
- AI được dùng nếu khai báo trong phụ lục; ERD và chuẩn hóa do nhóm tự làm, AI chỉ rà soát.
- Mã mẫu, thư viện, lược đồ công khai phải ghi nguồn trong README.
- Chỉ dùng dữ liệu tự sinh hoặc dữ liệu công khai có giấy phép; không dùng dữ liệu cá nhân thật.

## 7. Nguyên tắc quản lý
- Đây là bản chuyển đổi yêu cầu từ slide, không phải bằng chứng hạng mục đã hoàn thành.
- Chỉ đánh dấu hoàn thành khi có minh chứng chạy được hoặc tài liệu tương ứng.
- Không tự ý bỏ/giảm tiêu chí. Khác biệt giữa stack đã chọn và slide phải được ghi nhận rõ và xin xác nhận giảng viên khi cần.

## 8. Xác nhận áp dụng cho dự án (30/12/2026)

Theo xác nhận của thành viên nhóm ngày 30/12/2026, giảng viên đã chấp thuận Java Swing/JDBC thay cho yêu cầu ORM và OpenAPI/Swagger. Đây là xác nhận do thành viên nhóm báo lại, chưa có văn bản/ảnh minh chứng trong repo. Bản chép tiêu chí slide ở trên được giữ nguyên; không tự miễn các mục Docker, Testcontainers hoặc kịch bản riêng.
