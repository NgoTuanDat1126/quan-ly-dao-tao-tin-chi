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

- Tại thời điểm đợt kiểm thử mục 2–5, tiên quyết vẫn là TODO; sau đó ngày 28/12 đã duyệt và triển khai trên Benchmark, xem mục 7.
- Chưa kiểm thử tải lớn, toàn bộ nhánh ngoại lệ, kết nối Java qua principal tối thiểu quyền, backup/restore toàn bộ database đồ án, migration/Docker hoặc automated tests tầng dữ liệu.
- Cần lưu/chụp thêm transcript hoặc log thực thi đã loại thông tin nhạy cảm để làm phụ lục minh chứng nếu được yêu cầu. Bảng này lưu số liệu quan sát, không tái tạo log giả.

## 7. Kiểm thử tiên quyết sau khi bổ sung BR06 (cùng ngày)

Mỗi học phần tiên quyết trực tiếp phải có ít nhất một đăng ký hợp lệ (DANG_KY), điểm tổng kết ≥ 4,00/10 ở học kỳ đã kết thúc trước ngày bắt đầu học kỳ đích và không muộn hơn ngày hiện tại. Đăng ký đã hủy, điểm NULL, điểm dưới 4,00 hoặc kết quả cùng kỳ/tương lai không được tính; nếu học lại, một lần đạt hợp lệ là đủ. Đây là quy tắc mô phỏng đã được người dùng duyệt ngày 28/12/2026, không thay thế toàn bộ quy chế và ngoại lệ của trường.

Procedure đăng ký được triển khai trên Benchmark theo [script cập nhật](../../database/programmability/03-procedures-dang-ky-hoc-phi.sql) và trả 51010 khi không đầy đủ điều kiện. Mỗi trường hợp dùng dữ liệu QATEST riêng, chạy một lần.

| Ca kiểm thử | Kết quả quan sát |
|---|---|
| Không có tiên quyết | Đăng ký thành công |
| Chưa có kết quả | 51010 |
| Điểm NULL | 51010 |
| Điểm 3,99 | 51010 |
| Điểm 4,00 kỳ trước | Đăng ký thành công |
| Đăng ký tiên quyết đã hủy | 51010 |
| Kết quả cùng kỳ | 51010 |
| Kết quả kỳ tương lai | 51010 |
| Hai tiên quyết, thiếu một | 51010 |
| Hai tiên quyết, đạt cả hai | Đăng ký thành công |
| Học lại, từng đạt 4,00 rồi đạt 3,99 | Đăng ký thành công |
| Kỳ tiên quyết chưa kết thúc hôm nay | 51010 |
| Kỳ tiên quyết kết thúc hôm nay, trước kỳ đích | Đăng ký thành công |
| Kỳ tiên quyết kết thúc đúng ngày bắt đầu kỳ đích trong tương lai | 51010 |

**14/14 PASS:** năm ca hợp lệ tạo một đăng ký DANG_KY; chín ca từ chối trả đúng 51010, không chèn đăng ký lớp đích. Hồi quy hai phiên (SPID 65/67) tranh chỗ cuối với lớp không tiên quyết: 1/1, phiên thứ hai thực sự chờ LCK_M_U và nhận 51007.

Định nghĩa procedure trên Benchmark khớp bản duyệt sau chuẩn hóa cú pháp CREATE OR ALTER và xuống dòng; procedure hủy và database chính không đổi. Quyền EXECUTE của role ứng dụng và role quản trị giữ nguyên. 5/5 role, 23/23 smoke test, 0 bản ghi fixture; số dòng cả 19 bảng trước/sau khớp (100.003 sinh viên, 10.005 đăng ký, 290 lớp, 5 học phần, 1 quan hệ tiên quyết). Các IDENTITY và sự kiện Audit vẫn được giữ theo cơ chế SQL Server.

## 8. Kiểm thử trùng lịch

Mỗi ca một lần trên Benchmark, bằng fixture riêng, hai phòng học khác nhau và học phần không có tiên quyết. Các ca từ chối không chèn đăng ký lớp đích.

| Ca kiểm thử | Kết quả |
|---|---|
| Cùng thứ, khoảng ngày giao nhau, 08:00–10:00 và 09:00–11:00 | 51008, 0 đăng ký |
| Giờ liền kề 08:00–10:00 và 10:00–11:00 | 1 đăng ký |
| Cùng giờ, khác thứ | 1 đăng ký |
| Cùng thứ/giờ, khoảng ngày không giao nhau | 1 đăng ký |
| Lịch trùng nhưng đăng ký cũ đã hủy | 1 đăng ký |
| Lớp có hai buổi, chỉ buổi thứ hai trùng lịch | 51008, 0 đăng ký |

**6/6 PASS.** Rollback fixture; số dòng cả 19 bảng trước/sau khớp (100.003 sinh viên, 10.005 đăng ký, 290 lớp, 4 LichHoc, 2 PhongHoc, 5 học phần, 2 học kỳ). Vẫn 23/23 smoke test. Không thay đổi procedure trong đợt này.

## 9. Demo backup/restore sau xóa nhầm

Thực nghiệm độc lập trên database nhỏ, chỉ có bảng Khoa và một marker tổng hợp. Không dùng database chính hoặc Benchmark. Đã kiểm tra dung lượng và đường dẫn SQL Server trước khi chạy; model 8 MiB data + 8 MiB log, backup 3.629.056 byte (khoảng 3,46 MiB), tổng hai DB và backup khoảng 35,46 MiB.

| Thao tác | Kết quả quan sát |
|---|---|
| Full backup COPY_ONLY, CHECKSUM | PASS |
| RESTORE VERIFYONLY, FILELISTONLY | PASS, hai file |
| Marker trước xóa | 1 dòng |
| Mô phỏng xóa một marker tại nguồn | 0 dòng |
| RESTORE sang database tên mới với MOVE, CHECKSUM | PASS |
| Marker tại database phục hồi | 1 dòng |
| Marker trực tiếp tại nguồn sau restore | 0 dòng |
| Trạng thái database phục hồi | ONLINE |
| DBCC CHECKDB | Không báo lỗi |

**Chuỗi 1 → 0 → 1 đã được chứng minh.** Hai database thử nghiệm, bốn file MDF/LDF và file backup phát sinh đã được dọn đúng tên riêng, sau khi xác minh. Lịch sử backup/restore trong msdb có thể vẫn tồn tại. Không thay đổi thiết lập, ACL hoặc database đồ án; không sao lưu/restore toàn bộ đồ án trong demo này.

Có [kịch bản SQL tái lập](../../database/backup/01-demo-sao-luu-phuc-hoi.sql) soạn từ các bước đã chạy, dùng tên DB/file ngẫu nhiên có guard. Toàn bộ wrapper chưa được chạy lại như một file độc lập; không xem là minh chứng đã chạy toàn bộ wrapper. Không công bố đường dẫn máy cá nhân.
