# Hệ thống quản lý đào tạo theo tín chỉ

Đồ án Cơ sở dữ liệu – Đề tài số 7.

## Mục tiêu
Xây dựng hệ thống quản lý chương trình đào tạo, học phần, lớp học phần, đăng ký học, kết quả học tập và học phí; tập trung vào ràng buộc tiên quyết, kiểm tra trùng lịch và xử lý đăng ký đồng thời.

## Trạng thái
- [x] Đề tài số 7 được giảng viên giao chính thức.
- [x] Phân tích nghiệp vụ bản 1.0 đã được nhóm duyệt nội dung.
- [x] Stack Java Swing + NetBeans + SQL Server + SSMS 22 + JDBC được nhóm thống nhất.
- [ ] Thiết kế ERD và chuẩn hóa.
- [ ] Cài đặt CSDL, truy vấn và ứng dụng.

## Công nghệ sử dụng
- Ngôn ngữ lập trình: Java.
- Giao diện: Java Swing (ứng dụng desktop).
- IDE: Apache NetBeans.
- Hệ quản trị cơ sở dữ liệu: Microsoft SQL Server.
- Công cụ quản lý cơ sở dữ liệu: SQL Server Management Studio (SSMS) 22.
- Kết nối cơ sở dữ liệu: JDBC với Microsoft SQL Server JDBC Driver.

> SSMS 22 là công cụ quản lý; máy chạy ứng dụng CSDL cần cài Microsoft SQL Server Database Engine.

## Kiến trúc dự kiến
Ứng dụng desktop được tổ chức theo các tầng:
- **View:** giao diện Java Swing.
- **Controller:** tiếp nhận sự kiện giao diện và điều phối xử lý.
- **Model:** các lớp đối tượng nghiệp vụ/dữ liệu.
- **DAO:** truy vấn và thao tác dữ liệu qua JDBC.
- **Database:** Microsoft SQL Server.

## Tài liệu
- [Phân tích nghiệp vụ](docs/01-phan-tich-nghiep-vu.md)

## Quy trình
Mỗi giai đoạn được hoàn thành, kiểm tra và xin nhóm duyệt trước khi chuyển sang giai đoạn tiếp theo. Nội dung được gửi duyệt trước khi cập nhật GitHub. Không commit thông tin bí mật hoặc token.
