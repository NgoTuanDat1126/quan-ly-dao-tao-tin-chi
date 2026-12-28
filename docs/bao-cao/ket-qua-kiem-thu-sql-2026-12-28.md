# Kết quả kiểm thử SQL Server ngày 28/12/2026

**CHỜ DUYỆT nội dung báo cáo.** Tổng hợp kết quả thực thi đã được xác minh trên database thử nghiệm `QuanLyDaoTaoTinChi_Benchmark`, SQL Server 17.0.1000.7. Tài liệu này là bảng kết quả thực nghiệm, không phải transcript SQL Server nguyên bản. Không thu thập dữ liệu cá nhân.

## 1. Kiểm kê và phân quyền

- 19 bảng, 26 FK, 4 view, 2 function, 4 stored procedure, 3 trigger và 7 index bổ sung đều có mặt; trigger/index đang bật.
- 100.003 sinh viên (100.000 benchmark), 10.005 đăng ký (10.000 benchmark), 290 lớp tín chỉ (286 benchmark).
- Triển khai [script phân quyền](../../database/security/01-roles-permissions.sql) trên Benchmark; 5 role, 96 quyền trực tiếp, không thiếu hoặc thừa so với script.
- 55/55 ca kiểm tra quyền có hiệu lực trên 5 principal thử nghiệm không có login. Kiểm tra SELECT TOP(0) thực tế; bốn ca đọc TaiKhoan không được phép trả mã lỗi 229. Các ca EXECUTE được kiểm tra qua HAS_PERMS_BY_NAME, không gọi procedure ghi dữ liệu trong kiểm tra quyền. Các user thử nghiệm được rollback.
- Database chính không được triển khai thêm role; vẫn 0/5 theo lần kiểm tra phân quyền. Không kết luận ứng dụng Java đã dùng tài khoản không quản trị.

## 2. Kiểm thử nghiệp vụ và trigger

Đã đối chiếu 4 procedure, 3 trigger thực tế với các script [03](../../database/programmability/03-procedures-dang-ky-hoc-phi.sql), [04](../../database/programmability/04-procedures-hoa-don-thanh-toan.sql), [05](../../database/programmability/05-triggers.sql) sau chuẩn hóa chú thích, khoảng trắng và cú pháp CREATE; cả 7 định nghĩa khớp. Dữ liệu fixture tự sinh được nhận diện riêng, học kỳ mở đăng ký theo thời điểm thử, không sửa bản ghi cũ. Mỗi ca chạy một lần. Hóa đơn và thanh toán được thực hiện trong giao dịch ngoài rồi rollback.

| Ca | Kết quả quan sát | Trạng thái |
|---|---|---|
| Đăng ký hợp lệ | ID thử nghiệm 10011, DANG_KY | PASS |
| Đăng ký trùng | 51006 | PASS |
| Lớp hết chỗ | 51007 | PASS |
| Hủy đăng ký của người khác | 51013 | PASS |
| Hủy đúng tài khoản | HUY | PASS |
| Lập hóa đơn và snapshot | 3 tín chỉ × 200.000 = 600.000 đồng | PASS |
| Lập hóa đơn trùng | 51105 | PASS |
| Thanh toán thiếu một đồng | 51114 | PASS |
| Thanh toán đủ một lần | 1 giao dịch, DA_THANH_TOAN | PASS |
| Thanh toán lần hai | 51112 | PASS |
| Sửa giao dịch đã thanh toán | Trigger trả 51211 | PASS |

**11/11 PASS.** Khi đơn giá thử nghiệm thay đổi từ 200.000 lên 210.000 đồng, chi tiết hóa đơn vẫn giữ đơn giá snapshot 200.000 và thành tiền 600.000 đồng. Giao dịch thử nghiệm được rollback. Đây không phải kiểm thử tất cả nhánh của hệ thống.

## 3. Tái hiện và xử lý giao dịch đồng thời

Dùng hai kết nối SQL Server độc lập, SPID 60 và 62. Hai kịch bản chỉ sử dụng lớp fixture riêng có sức chứa một chỗ, mỗi kịch bản chạy một lần.

| Kịch bản | Phiên A | Phiên B | Sĩ số cuối |
|---|---|---|---|
| Kiểm tra rồi INSERT trực tiếp, không khóa | Đọc còn một chỗ, INSERT thành công | Đọc còn một chỗ, INSERT thành công | **2/1**, vượt sĩ số |
| Gọi sp_DangKyTinChi | Thành công | Chờ khóa LCK_M_U, sau đó nhận lỗi 51007 | **1/1**, không vượt sĩ số |

Kịch bản thứ nhất cố ý mô phỏng cách truy cập không an toàn, không phải lỗi đã quan sát trong procedure hiện tại. Kịch bản thứ hai xác minh cơ chế khóa/giao dịch của procedure trong tình huống hai phiên tranh chỗ cuối. Chưa phải kiểm thử tải 50 client hoặc nhiều vòng.

## 4. Kiểm toán SQL Server

Truy vấn `sys.fn_get_audit_file` trên file audit đang hoạt động, lọc theo thời điểm, database, ứng dụng thử nghiệm, ID đăng ký fixture và event 1201. Audit ID 65537, trạng thái STARTED. Sáu sự kiện thực tế có succeeded = true, ứng với ID đăng ký thử nghiệm 10011–10014:

| Thao tác | Số sự kiện | Số ID được ghi nhận |
|---|---:|---:|
| INSERT | 4 | 4 |
| UPDATE | 1 | 1 |
| DELETE | 1 | 4 |
| Tổng | 6 | 9 lượt |

Một sự kiện DELETE chứa bốn ID do câu lệnh dọn dẹp nhiều dòng. ID 10011 có cả INSERT, UPDATE và DELETE. Dữ liệu audit giữ lại theo cơ chế SQL Server; không khẳng định audit bao phủ mọi nghiệp vụ, đặc biệt thanh toán.

## 5. Kết quả dọn dẹp và nghiệm thu cơ bản

Fixture được xóa theo thứ tự FK; còn 0 dòng thử nghiệm. Số dòng của 19 bảng nghiệp vụ so với trước kiểm thử đều khớp. Ví dụ:

| Bảng | Trước | Sau |
|---|---:|---:|
| SinhVien | 100.003 | 100.003 |
| TaiKhoan | 6 | 6 |
| HocKy | 2 | 2 |
| HocPhan | 5 | 5 |
| LopTinChi | 290 | 290 |
| DangKyTinChi | 10.005 | 10.005 |
| DonGiaHocPhi | 6 | 6 |
| HoaDonHocPhi | 2 | 2 |
| ChiTietHoaDon | 3 | 3 |
| ThanhToan | 1 | 1 |

Các giá trị IDENTITY đã cấp và sự kiện Audit vẫn được giữ. Không thay đổi database chính, role, schema, trigger hoặc các bản ghi cũ trong đợt thử nghiệm nghiệp vụ.

Chạy lại [23 smoke assertions](../../database/tests/01-kiem-tra-cau-truc-va-toan-ven.sql) sau khi dọn: **23 PASS, 0 FAIL**. Bỏ USE cố định và kiểm tra đúng tên Benchmark trong batch. Không nhầm số ca đạt với tỷ lệ hoàn thành toàn bộ đồ án hoặc 15 test tự động tầng ứng dụng.

## 6. Hạn chế và bước còn lại

- Kiểm tra điều kiện học phần tiên quyết vẫn là TODO trong sp_DangKyTinChi; cần xác định quy tắc điểm đạt phù hợp phạm vi nhóm rồi triển khai và kiểm thử riêng.
- Chưa kiểm thử tải lớn, toàn bộ nhánh ngoại lệ, kết nối Java qua principal tối thiểu quyền, backup/restore phục hồi sau xóa nhầm, migration/Docker hoặc automated tests tầng dữ liệu.
- Cần lưu/chụp thêm transcript hoặc log thực thi đã loại thông tin nhạy cảm để làm phụ lục minh chứng nếu được yêu cầu. Bảng này lưu số liệu quan sát, không tái tạo log giả.
