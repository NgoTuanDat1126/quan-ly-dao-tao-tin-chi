# Kiểm kê repository và hiện trạng mã nguồn

**Trạng thái:** ĐÃ KIỂM TRA CẤU TRÚC GITHUB – 2026-12-16  
**Phân loại:** LƯU Ý NỘI BỘ, không đưa nguyên văn vào báo cáo giảng viên.

## 1. Cấu trúc repository tại thời điểm kiểm tra

Thư mục gốc có:
- `README.md`
- `database/`
- `docs/`

Thư mục `database/` hiện có:
- `quan-ly-dao-tao-tin-chi.sql`: DDL 19 bảng.
- `du-lieu-mau.sql`: dữ liệu seed nhỏ.
- `cap-nhat-nhom-hoc-phan.sql`: script cập nhật nhóm học phần.

Không thấy thư mục mã nguồn Java như `src/`, `pom.xml`, `build.xml`, hoặc cấu trúc dự án NetBeans trong danh sách thư mục gốc và các thư mục đã kiểm tra.

**Kết luận có giới hạn:** Repository hiện chưa lưu dự án Java. Điều này không chứng minh rằng máy tính người dùng không có dự án NetBeans; cần đồng bộ/đưa đúng dự án lên GitHub hoặc cung cấp tệp dự án để kiểm kê tiếp.

## 2. Công nghệ và dữ liệu đã có căn cứ

- SQL Server; SSMS 22 là công cụ quản trị.
- DDL có 19 bảng, 26 khóa ngoại và 3 filtered unique indexes.
- Các trạng thái đăng ký được CHECK giới hạn ở `DANG_KY` và `HUY`; filtered unique index dùng đúng literal `DANG_KY`.
- Thời gian đăng ký nằm ở `HocKy.MoDangKy`, `DongDangKy`, `HanHuy`.
- Sĩ số lớp ở `LopTinChi.SiSoToiDa`; đăng ký đang hoạt động có thể đếm theo `DangKyTinChi.TrangThai='DANG_KY'`.
- Đơn giá nằm ở `DonGiaHocPhi`, định danh theo học kỳ và `NhomHocPhan`; nhóm học phần lấy từ `HocPhan.NhomHocPhan`.
- Hóa đơn có UNIQUE theo sinh viên–học kỳ; chi tiết hóa đơn lưu snapshot tín chỉ/đơn giá/thành tiền; thanh toán có UNIQUE theo hóa đơn.

## 3. Các điểm không được tự suy đoán

- Ngưỡng điểm đạt học phần để kiểm tra tiên quyết.
- Các giá trị trạng thái hợp lệ cho khoa, học kỳ, lớp tín chỉ, sinh viên, tài khoản và hóa đơn ngoài những gì được DDL CHECK quy định.
- Quy tắc học lại/cải thiện điểm, giới hạn tín chỉ, ngoại lệ hủy đăng ký.
- Cách diễn giải/áp dụng hạn thanh toán nếu chưa có quy chế.
- Vai trò cụ thể được phép lập hóa đơn và chính sách ghi nhận người thao tác nếu chưa có xác nhận.

## 4. Hướng xử lý

1. Tiếp tục SQL bằng script kiểm tra dữ liệu chỉ đọc và các truy vấn chẩn đoán.
2. Viết stored procedure khi đầu vào và quy tắc nghiệp vụ đã xác định; để chính sách chưa rõ ở trạng thái chờ xác nhận.
3. Đối với Java, chờ đúng dự án NetBeans hiện có để kiểm tra package, Maven/Ant, JDBC, màn hình và DAO. Không thay thế dự án gốc bằng mã giả định.
4. Chỉ đưa các kết quả thực sự chạy được và có bằng chứng vào khu vực báo cáo.


## 5. Các giới hạn của SQL nghiệp vụ bản đầu
- Hai procedure đăng ký/hủy đồng bộ theo sinh viên; procedure đăng ký đồng bộ thêm theo lớp để bảo vệ sĩ số khi nhiều yêu cầu chạy đồng thời qua các procedure này.
- Kiểm tra học phần tiên quyết chưa được đưa vào procedure vì chưa có ngưỡng điểm đạt được duyệt.
- Procedure lập hóa đơn chụp tín chỉ và đơn giá tại thời điểm lập; khóa các dòng đăng ký/đơn giá trong transaction để giảm nguy cơ snapshot lệch do cập nhật đồng thời.
- Hóa đơn tổng tiền bằng 0 đang bị từ chối vì bảng ThanhToan yêu cầu SoTien > 0; cần xác nhận cách xử lý miễn phí/miễn giảm trước khi mở rộng.
- Chưa chạy các script views/functions/procedures/diagnostics trên SQL Server trong đợt này; không được báo cáo là đã kiểm thử.
