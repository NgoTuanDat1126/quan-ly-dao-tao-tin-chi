# Kế hoạch slide bảo vệ đồ án K75

**Bản thảo, ngày 30/12/2026.** Đã soạn 15 slide có ghi chú thuyết trình và nguồn từ repository V12, đối chiếu theo 8 chương. Thời lượng mục tiêu 14 phút 25 giây, để lại 35 giây dự phòng trong 15 phút trình bày. Demo trực tiếp 10 phút riêng, hỏi đáp 15 phút; không trộn với video tối đa 7 phút.

| Slide | Chủ đề | Giây gợi ý | Trọng tâm |
|---|---|---:|---|
| 1 | Bìa | 25 | Đề tài số 7, nhóm 4 thành viên, công nghệ đã chọn |
| 2 | Bài toán và mục tiêu | 60 | Tiên quyết, trùng lịch, tranh chỗ cuối |
| 3 | Ba tác nhân và phạm vi chức năng | 50 | 21 UC đặc tả, 16 BR, 6 luồng DAO/service |
| 4 | Chức năng của quản trị viên (Use Case) | 45 | Sơ đồ gốc và nhóm nghiệp vụ |
| 5 | Chức năng của giảng viên và sinh viên | 45 | Sơ đồ gốc, quyền theo vai trò |
| 6 | Mô hình dữ liệu 19 bảng | 75 | 5 nhóm, 116 cột, 26 FK; bổ sung ERD nhóm |
| 7 | Toàn vẹn và chuẩn hóa | 65 | 19 PK, 26 FK, 14 UNIQUE, 21 CHECK; ngoại lệ snapshot |
| 8 | Dữ liệu lớn và các đối tượng SQL | 60 | 100.000 sinh viên, 10.000 đăng ký benchmark; 22 truy vấn, views/procs/functions/triggers/roles |
| 9 | Ba truy vấn đo trước và sau tối ưu | 90 | Q09, Q10, Q22; 0 sai khác, 6 Actual Execution Plan; nêu Q22 reads tăng |
| 10 | Hai sinh viên tranh một chỗ cuối | 90 | Hai phiên, khóa + transaction; lỗi 51007 |
| 11 | Bảo mật, nhật ký và phục hồi | 60 | 55/55 quyền, 6 sự kiện Audit, restore fixture 1 → 0 → 1 |
| 12 | Kiến trúc Java Swing và SQL Server | 55 | View/Service/DAO/JDBC/procedure, principal riêng; chấp thuận công nghệ theo nhóm |
| 13 | Kịch bản demo 6 luồng chính | 55 | V12 5 SV/2 GV/4 lớp; HK02 chưa thanh toán; bổ sung ảnh thật |
| 14 | Kết quả kiểm thử và tạo CSDL | 60 | 23/23 SQL, 15/15 JUnit V12, 12/12 migration, 9/9 probe |
| 15 | Kết quả và bước hoàn thiện | 30 | Giới hạn, bổ sung minh chứng và chuyển demo |

## Cần bổ sung trước khi chốt slide

- Slide bìa: xác nhận tên giảng viên, lớp, tên nhóm/thành viên thực tế.
- Slide 6: ảnh ERD chính thức do nhóm rà soát, có các kiểu quan hệ theo đề. Bản thảo chỉ có bảng nhóm thực thể, không giả lập ERD.
- Slide 13: ảnh và video thao tác thật từ V12; không dùng ảnh giả hoặc đặt ảnh bản cũ như V12.
- Slide 8/15: kết quả chạy toàn bộ Q01–Q22 khi có. Hiện có mã nguồn 22 truy vấn và kết quả đo 3 cặp trước/sau.
- Slide 14/15: chỉ cập nhật Docker Compose/Testcontainers nếu đã chạy thật. Chấp thuận Swing/JDBC thay ORM/OpenAPI do thành viên nhóm xác nhận, giữ văn bản nếu có.
- Chốt PDF báo cáo, slide, video và tag final sau khi nhóm duyệt. Không ghi nhận đóng góp diễn tập hoặc review chưa làm.

## Nguồn

- [Đề K75](../00-yeu-cau-do-an.md), [bản thảo báo cáo](ban-thao-noi-dung-co-the-hoan-thien-truoc.md), [ma trận yêu cầu](ma-tran-doi-chieu-yeu-cau-va-minh-chung.md)
- [Use Case](so-do-use-case-va-giai-thich.md), [kết quả SQL](ket-qua-kiem-thu-sql-2026-12-28.md), [hiệu năng](../../database/performance/README.md), [ứng dụng](ket-qua-kiem-thu-ung-dung-2026-12-29.md)

**Cập nhật cách trình bày:** ưu tiên tiếng Việt dễ hiểu, giữ thuật ngữ chính cùng giải thích (PK/FK, UNIQUE/CHECK, VIEW, Trigger, Logical reads, transaction, rollback, Audit, JUnit, Flyway); các chi tiết như CTE, khóa và lệnh kiểm thử đưa vào ghi chú. Không thay số liệu, bố cục và thời lượng.
