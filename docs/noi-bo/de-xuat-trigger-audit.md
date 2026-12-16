# Đề xuất xử lý yêu cầu trigger audit

**Phân loại:** GHI CHÚ NỘI BỘ – CHƯA PHẢI THIẾT KẾ ĐÃ DUYỆT  
**Trạng thái:** Chờ quyết định trước khi thay đổi ERD 19 bảng.

## 1. Vấn đề

Tiêu chí đồ án yêu cầu tối thiểu hai trigger, trong đó có trigger audit. Thiết kế hiện tại có 19 bảng đã được duyệt nhưng không có bảng lưu nhật ký thay đổi. Các bảng nghiệp vụ hiện tại cũng không có cấu trúc tổng quát để lưu ai đã thay đổi, thay đổi lúc nào và giá trị trước/sau.

Không nên giả vờ rằng trigger bảo vệ hóa đơn là trigger audit; hai mục đích khác nhau.

## 2. Hai hướng khả thi

### Phương án A – Thêm bảng NhatKyHeThong (khuyến nghị nếu giảng viên chấp nhận 20 bảng)

Bảng audit tối thiểu có thể gồm:
- MaNhatKy (PK)
- TenBang
- KhoaChinhBanGhi
- HanhDong (INSERT/UPDATE/DELETE)
- GiaTriCu (JSON/text)
- GiaTriMoi (JSON/text)
- NguoiThucHien (tài khoản ứng dụng/session context)
- ThoiDiem (datetime2)

Ưu điểm: audit tập trung, dễ trình bày và truy vấn; có thể tạo trigger audit cho những bảng nhạy cảm.
Nhược điểm: ERD thay đổi từ 19 lên 20 bảng; phải cập nhật ERD, DDL, từ điển dữ liệu, 3NF, báo cáo và seed/test.

### Phương án B – Giữ nguyên 19 bảng, dùng SQL Server Audit hoặc Extended Events

Ưu điểm: không thêm bảng nghiệp vụ, không đổi ERD.
Nhược điểm: cấu hình phụ thuộc phiên bản/edition và quyền SQL Server; khó chứng minh trigger audit trong tiêu chí yêu cầu trigger, vì SQL Server Audit không phải DML trigger.

## 3. Khuyến nghị

Nếu tiêu chí giảng viên chấm đúng “trigger audit”, nên xin phép dùng Phương án A và cập nhật toàn bộ tài liệu từ 19 lên 20 bảng. Nếu bắt buộc giữ 19 bảng, cần hỏi giảng viên có chấp nhận cơ chế audit ngoài trigger hay không.

## 4. Những điều không được làm trước khi duyệt

- Không tự tạo bảng audit vào script schema gốc.
- Không tự sửa ERD đã duyệt.
- Không ghi trong báo cáo rằng đã có trigger audit khi chưa triển khai và kiểm thử.
