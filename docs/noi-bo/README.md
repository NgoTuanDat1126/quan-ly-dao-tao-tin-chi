# Ghi chú và quản lý nội bộ

Khu vực này không phải tài liệu nộp giảng viên. Dùng để lưu thông tin phục vụ điều phối và ra quyết định trong quá trình làm đồ án.

## Ghi chú hiện có

- [Rà soát tĩnh SQL – đợt 1](ra-soat-tinh-sql-dot-1.md): kiểm kê repository và các rủi ro về bảo mật ứng dụng, vai trò lập hóa đơn, audit và phạm vi quyền đọc; chưa phải kết quả chạy SQL Server.
- [Ghi chú trigger audit](ghi-chu-trigger-audit.md): phương án ghi audit vào SQL Server Audit file, chờ xác minh thực tế.

- [Rà soát tĩnh SQL – đợt 3](ra-soat-tinh-sql-dot-3.md): đối chiếu views, functions, queries, diagnostics, audit setup, smoke assertions, triggers, indexes và roles; có kịch bản đo hiệu năng đi kèm, chưa thực thi SQL Server.

## Được phép lưu

- Câu hỏi cần xác minh với giảng viên.
- Phương án thiết kế đang cân nhắc hoặc đã loại bỏ, kèm lý do.
- Nhật ký lỗi, cách tái hiện lỗi, kết quả thử chưa ổn định.
- Việc cần làm, người phụ trách, phụ thuộc và rủi ro.
- Ghi chú đọc tài liệu, giả thuyết và kết luận chưa được kiểm chứng.

## Không được lưu

- Mật khẩu, token, khóa bí mật, thông tin đăng nhập.
- Dữ liệu cá nhân thật của sinh viên/giảng viên khi không có quyền và mục đích hợp lệ.
- Bản sao dữ liệu production hoặc tệp chứa thông tin nhạy cảm.

## Quy tắc ghi chú

Mỗi ghi chú nên có ngày, vấn đề, bằng chứng/nguồn, trạng thái (chưa xác minh/đang xác minh/đã kết luận) và hành động tiếp theo. Khi kết luận đã được duyệt, cập nhật tài liệu thiết kế hoặc báo cáo phù hợp; không để ghi chú nội bộ trở thành nguồn sự thật song song.


## Rà soát SQL

- [Rà soát tĩnh SQL – đợt 1](ra-soat-tinh-sql-dot-1.md): ranh giới danh tính, quyền lập hóa đơn, phạm vi audit và quyền truy cập theo dòng.
- [Rà soát tĩnh SQL – đợt 2](ra-soat-sql-dot-2.md): kiểm tra trực tiếp procedure đăng ký/hủy, lập hóa đơn/thanh toán, trigger, roles, indexes và smoke tests.
