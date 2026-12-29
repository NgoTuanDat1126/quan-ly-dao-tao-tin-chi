# Tài liệu có thể biên tập để báo cáo giảng viên

Đây là khu vực dành cho nội dung sản phẩm học thuật, không phải nơi lưu ghi chú công việc.

Chỉ đưa vào đây tài liệu đã được duyệt về mặt nội dung và đã kiểm chứng đối với các kết quả thực nghiệm. Bản nháp phải ghi rõ **NHÁP** hoặc **CHỜ DUYỆT**.

## Báo cáo tiến độ

- [Ma trận đối chiếu yêu cầu và minh chứng](ma-tran-doi-chieu-yeu-cau-va-minh-chung.md) — bảng truy vết từng tiêu chí, trạng thái hiện tại và bằng chứng cần thu thập.
- [Kết quả kiểm thử SQL ngày 28/12/2026](ket-qua-kiem-thu-sql-2026-12-28.md) — CHỜ DUYỆT; tổng hợp thực nghiệm phân quyền, nghiệp vụ, đồng thời, Audit và dọn dẹp.
- [Theo dõi tiến độ cập nhật](../00-tien-do-do-an.md) — nhật ký nội bộ, dùng để đối chiếu trạng thái mới nhất, không nộp nguyên trạng.
- [Báo cáo tiến độ ngày 17/12/2026](bao-cao-tien-do-2026-12-17.md) — bản lưu lịch sử tại ngày ghi trên tài liệu, không đại diện cho trạng thái hiện tại.

- [Kết quả kiểm thử ứng dụng ngày 29/12](ket-qua-kiem-thu-ung-dung-2026-12-29.md) — CHỜ DUYỆT; Flyway, 15 JUnit và 6 luồng DAO/service, giới hạn GUI/Docker.

## Bản thảo nội dung báo cáo cuối

- [Sơ đồ Use Case và giải thích](so-do-use-case-va-giai-thich.md) — 3 tác nhân, 21 Use Case theo đặc tả, bản SVG và UML; CHỜ DUYỆT trình bày.

- [Bản thảo báo cáo 0.3](ban-thao-noi-dung-co-the-hoan-thien-truoc.md) — NHÁP, CHỜ DUYỆT; đủ 8 chương đã bổ sung số liệu thực nghiệm đến 29/12; chưa dàn trang Word/PDF.
- [Phụ lục A – Từ điển dữ liệu](phu-luc-a-tu-dien-du-lieu.md) — CHỜ DUYỆT; 19 bảng, 116 cột, ràng buộc, ý nghĩa, ví dụ giả lập; khớp catalog SQL Server.

## Cấu trúc 8 chương theo slide giảng viên

1. Tổng quan: bài toán, phạm vi, công nghệ.
2. Phân tích yêu cầu: tác nhân, Use Case, BR.
3. Thiết kế CSDL: ERD, chuẩn hóa, lược đồ vật lý, phương án được chọn/loại.
4. Cài đặt CSDL: ràng buộc, view, procedure, trigger, phân quyền.
5. Truy vấn và tối ưu: truy vấn tiêu biểu, index và kế hoạch trước/sau.
6. Giao dịch và đồng thời: kịch bản lỗi, xử lý, thực nghiệm; sao lưu/phục hồi.
7. Tích hợp ứng dụng: Java Swing/JDBC, kiểm thử, đối chiếu yêu cầu riêng.
8. Kết luận: kết quả, hạn chế, hướng mở rộng.

Phụ lục: từ điển dữ liệu, phân công thành viên, khai báo AI và nguồn tham khảo. Chưa đóng gói Word/PDF.

## Nguồn nội dung đã có

- [Phân tích nghiệp vụ](../01-phan-tich-nghiep-vu.md) — cần rà soát trước khi chốt bản báo cáo.
- [Thiết kế ERD 19 bảng](../02-thiet-ke-ERD.md) — thiết kế đã được người dùng duyệt; cần bổ sung hình vẽ và đối chiếu bản triển khai.
- [Phân tích chuẩn hóa 3NF](../03-phan-tich-chuan-hoa-3nf.md) — bản 0.1, cần rà soát phụ thuộc hàm với DDL.

## Điều kiện được coi là sẵn sàng

- Nội dung nhất quán với yêu cầu môn học và quyết định nghiệp vụ đã duyệt.
- Hình, bảng, tên cột và số liệu khớp phiên bản mã nguồn/DDL thực tế.
- Kết quả chạy thử có minh chứng; không dùng dữ liệu giả làm kết quả thực nghiệm.
- Không còn placeholder, thông tin chưa xác nhận hoặc nhận định không có căn cứ.
- Được tích hợp vào bản Word cuối và kiểm tra định dạng/trích dẫn.

- [Kế hoạch slide bảo vệ 15 phút](ke-hoach-slide-bao-ve.md): dàn ý 15 slide bản thảo, nguồn và danh sách bổ sung trước khi chốt.
