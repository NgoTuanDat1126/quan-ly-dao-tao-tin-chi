# Danh mục tài liệu và quy tắc phân loại

Repository phân biệt tài liệu có thể dùng trong sản phẩm/báo cáo với tài liệu điều hành nội bộ. Không mặc định mọi tệp Markdown trong `docs/` đều là tài liệu nộp giảng viên.

## Ba khu vực tài liệu

| Khu vực | Nội dung | Đối tượng sử dụng |
|---|---|---|
| [bao-cao/](bao-cao/README.md) | Nội dung đã duyệt, đã kiểm chứng, có thể biên tập vào báo cáo hoặc trình bày | Giảng viên, người chấm, nhóm |
| [ky-thuat/](ky-thuat/README.md) | Hướng dẫn cài đặt, chạy, cấu hình, triển khai và kiểm thử | Thành viên triển khai; trích chọn làm phụ lục |
| [noi-bo/](noi-bo/README.md) | Nhật ký, giả thuyết, câu hỏi mở, phương án chưa duyệt, ghi chú nghiên cứu | Nhóm thực hiện; không nộp nguyên trạng |

Mã nguồn và SQL nằm ở các thư mục chức năng như `database/`, `src/`, `tests/`; không sao chép mã vào tài liệu chỉ để làm đẹp báo cáo.

## Phân loại các tài liệu hiện có

| Tệp hiện tại | Phân loại | Cách sử dụng |
|---|---|---|
| [00-yeu-cau-do-an.md](00-yeu-cau-do-an.md) | Nguồn tham chiếu | Đối chiếu tiêu chí giảng viên; không xem là sản phẩm do nhóm tạo |
| [01-phan-tich-nghiep-vu.md](01-phan-tich-nghiep-vu.md) | Nội dung báo cáo – chờ rà soát cuối | Có thể biên tập vào chương phân tích khi xác nhận khớp yêu cầu |
| [02-thiet-ke-ERD.md](02-thiet-ke-ERD.md) | Nội dung báo cáo – thiết kế đã được duyệt | Dùng cho chương thiết kế; bổ sung hình ERD và đối chiếu DDL |
| [03-phan-tich-chuan-hoa-3nf.md](03-phan-tich-chuan-hoa-3nf.md) | Nội dung báo cáo – bản phân tích 0.1 | Cần kiểm tra lại khóa ứng viên/phụ thuộc hàm với DDL trước bản cuối |
| [04-ke-hoach-ssms22-java-swing-du-lieu-thuc-te.md](04-ke-hoach-ssms22-java-swing-du-lieu-thuc-te.md) | Kế hoạch kỹ thuật | Dùng để điều hành thực hiện, không trình bày như kết quả đã hoàn thành |
| [00-tien-do-do-an.md](00-tien-do-do-an.md) | Theo dõi nội bộ | Chỉ trích số liệu tiến độ đã xác minh; không nộp nguyên trạng |

## Tài liệu học tập tham khảo

- [An toàn và bảo mật hệ thống thông tin](tai-lieu-hoc-tap/an-toan-bao-mat-httt/README.md) — bộ ghi chú tra cứu 8 chương, công thức và checklist lỗi thường gặp. Đây là tài liệu học tập cá nhân, không thuộc nội dung đồ án CSDL và chưa thay thế việc đối chiếu đầy đủ với vở gốc.

## Tài liệu kỹ thuật SQL mới

- [Hướng dẫn database](../database/README.md) — thứ tự chạy, cảnh báo an toàn và trạng thái xác minh.
- [22 truy vấn nghiệp vụ](../database/queries/01-truy-van-nghiep-vu.sql) — bản kỹ thuật, chưa kiểm thử.
- [Kiểm kê repository và mã nguồn](noi-bo/kiem-ke-repository-va-ma-nguon.md) — ghi chú nội bộ.
- [Ghi chú trigger audit](noi-bo/ghi-chu-trigger-audit.md) — phương án giữ ERD 19 bảng, chờ kiểm chứng trên SQL Server.

- [Ma trận yêu cầu và minh chứng](bao-cao/ma-tran-doi-chieu-yeu-cau-va-minh-chung.md) — tài liệu đối chiếu tiêu chí giảng viên, trạng thái và checklist ảnh/log thực tế.

## Rà soát và đo hiệu năng

- [Kịch bản đo hiệu năng](../database/performance/README.md) — quy trình đo Q06, Q09, Q11 trước/sau index; chưa có kết quả thực nghiệm.
- [Rà soát tĩnh SQL – đợt 3](noi-bo/ra-soat-tinh-sql-dot-3.md) — ghi nhận phạm vi rà soát và các điểm cần xác minh; chỉ lưu hành nội bộ.

## Trạng thái tài liệu

Mỗi tài liệu/sản phẩm cần ghi một trạng thái rõ ràng:

- **NHÁP:** đang soạn, chưa được duyệt.
- **CHỜ DUYỆT:** đã gửi người dùng/nhóm/giảng viên xem xét.
- **ĐÃ DUYỆT:** nội dung hoặc quyết định thiết kế đã được chấp thuận.
- **ĐÃ KIỂM CHỨNG:** đã thực thi/đối chiếu và có bằng chứng lưu lại.
- **SẴN SÀNG BÁO CÁO:** đã duyệt, kiểm chứng khi cần, câu chữ phù hợp để đưa vào báo cáo.
- **LƯU Ý NỘI BỘ:** không phải nội dung nộp, hoặc còn giả thuyết/chưa xác nhận.

Được phép có nhiều trạng thái đồng thời theo từng khía cạnh; ví dụ ERD đã duyệt nhưng DDL triển khai chưa kiểm thử thì không được gọi toàn bộ phần cơ sở dữ liệu là đã kiểm chứng.

## Quy tắc chuyển tài liệu sang báo cáo

1. Chỉ mô tả điều đã làm; phân biệt rõ thiết kế dự kiến, mã đã viết, mã đã chạy và kết quả đã kiểm thử.
2. Mỗi kết quả quan trọng cần có bằng chứng: script/commit, ảnh chụp SSMS hoặc ứng dụng, kết quả truy vấn, log test, execution plan hoặc biên bản.
3. Nội dung nghiên cứu, ghi chú lỗi, phương án bị loại và thông tin cá nhân không đưa nguyên văn vào báo cáo.
4. Không đưa mật khẩu, token, chuỗi kết nối có bí mật, dữ liệu sinh viên/giảng viên thật hoặc thông tin nhạy cảm lên GitHub.
5. Khi một tài liệu nội bộ được chuyển thành nội dung báo cáo, tạo bản biên tập trong `bao-cao/` hoặc cập nhật bản báo cáo chính; giữ lại ghi chú gốc nếu cần lịch sử.
6. Tệp trong `bao-cao/` vẫn phải ghi nguồn và trạng thái; vị trí thư mục không tự động biến bản nháp thành bản chính thức.
