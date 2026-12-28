# Tài liệu có thể biên tập để báo cáo giảng viên

Đây là khu vực dành cho nội dung sản phẩm học thuật, không phải nơi lưu ghi chú công việc.

Chỉ đưa vào đây tài liệu đã được duyệt về mặt nội dung và đã kiểm chứng đối với các kết quả thực nghiệm. Bản nháp phải ghi rõ **NHÁP** hoặc **CHỜ DUYỆT**.

## Báo cáo tiến độ

- [Ma trận đối chiếu yêu cầu và minh chứng](ma-tran-doi-chieu-yeu-cau-va-minh-chung.md) — bảng truy vết từng tiêu chí, trạng thái hiện tại và bằng chứng cần thu thập.
- [Báo cáo tiến độ ngày 17/12/2026](bao-cao-tien-do-2026-12-17.md) — bản báo cáo tiến độ để gửi giảng viên, có mô tả trạng thái và đường dẫn minh chứng. Cần nhóm bổ sung ảnh chụp/log thực tế nếu có trước khi nộp.

- [Kết quả kiểm thử SQL ngày 28/12/2026](ket-qua-kiem-thu-sql-2026-12-28.md) — CHỜ DUYỆT; tổng hợp thực nghiệm phân quyền, nghiệp vụ, đồng thời, Audit và dọn dẹp.

## Bản thảo nội dung báo cáo cuối

- [Bản thảo nội dung có thể hoàn thiện trước](ban-thao-noi-dung-co-the-hoan-thien-truoc.md) — NHÁP; tổng quan, phân tích nghiệp vụ, thiết kế/chuẩn hóa và trạng thái SQL. Phần ứng dụng Java và kết quả thực nghiệm sẽ được bổ sung sau.

## Nội dung dự kiến của báo cáo cuối

1. Tổng quan và phạm vi hệ thống.
2. Phân tích yêu cầu, tác nhân, Use Case và quy tắc nghiệp vụ.
3. Thiết kế dữ liệu: ERD, mô tả bảng, khóa, ràng buộc.
4. Chuẩn hóa 1NF–3NF và phụ thuộc hàm.
5. Cài đặt SQL Server: schema, view, function, procedure, trigger, index, role.
6. Truy vấn, tối ưu và đo hiệu năng.
7. Giao dịch, xử lý đồng thời, bảo mật và backup/restore.
8. Ứng dụng Java Swing kết nối JDBC.
9. Kiểm thử, kết quả và đánh giá.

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
