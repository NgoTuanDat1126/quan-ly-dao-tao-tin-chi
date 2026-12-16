# Rà soát tĩnh SQL – đợt 3

**Ngày:** 17/12/2026  
**Phạm vi:** đọc trực tiếp views, functions, 22 queries, diagnostics, audit setup, 23 smoke assertions, procedures, triggers, indexes và role grants trên nhánh mặc định.  
**Trạng thái:** rà soát mã nguồn; chưa thực thi trên SQL Server.

## 1. Kết luận

- Không phát hiện căn cứ đủ chắc chắn để tự ý sửa schema 19 bảng hoặc các quy tắc nghiệp vụ đã duyệt.
- Đã đối chiếu lại smoke assertion 19 với `sp_HuyDangKyTinChi`: procedure từ chối hủy đăng ký đã nằm trong chi tiết hóa đơn và yêu cầu xử lý điều chỉnh riêng. Vì vậy assertion yêu cầu đăng ký đã lập hóa đơn còn ở trạng thái `DANG_KY` phù hợp với quy trình hiện tại; không sửa assertion này.
- Các script vẫn chỉ ở trạng thái **đã soạn/đã rà soát tĩnh**, chưa được xác nhận compile hoặc chạy thành công trên SQL Server.

## 2. Đối chiếu phạm vi

| Thành phần | Kết quả đọc mã |
|---|---|
| 4 views | Có tổng quan lớp, danh sách đăng ký, chi tiết hóa đơn, thông tin sinh viên cơ bản đã lược bỏ liên lạc |
| 2 functions | Tính tổng tín chỉ đang đăng ký và học phí dự kiến; function học phí trả NULL khi thiếu đơn giá |
| 22 queries | Có JOIN nhiều bảng, OUTER JOIN, GROUP BY/HAVING, NOT EXISTS, CTE đệ quy, window function, division |
| Diagnostics | Chỉ đọc; kiểm tra sĩ số, đối soát hóa đơn, thanh toán, lịch học, đơn giá và tài khoản |
| 23 smoke assertions | Kiểm tra cấu trúc, object, role, audit và một số bất biến dữ liệu; không thay thế automated tests Java |
| Audit setup | Cần đường dẫn file hợp lệ, quyền ghi cho SQL Server service account và quyền quản trị phù hợp |
| 3 triggers | Audit đăng ký; bảo vệ giao dịch thanh toán; kiểm tra/đồng bộ chi tiết hóa đơn |
| 7 indexes | Có điều kiện kiểm tra tồn tại trước khi tạo; hiệu quả chưa được đo |
| 5 database roles | Có GRANT/REVOKE; chưa tạo principal hoặc gán thành viên |

## 3. Rủi ro và điểm còn mở

### R3-01 – Audit payload có thể bị cắt

Trigger audit gom thay đổi nhiều dòng vào JSON rồi cắt chuỗi ở 4.000 ký tự. Một lệnh DML nhiều dòng có thể chỉ lưu được một phần payload. Đây là giới hạn mã nguồn đã thấy, chưa phải lỗi runtime được tái hiện.

**Hướng xử lý:** cần kiểm thử DML nhiều dòng và quyết định có cần audit từng dòng hay không. Chưa tự đổi định dạng audit.

### R3-02 – Audit chưa bao phủ thanh toán

Trigger thanh toán bảo vệ tính toàn vẹn nhưng không ghi sự kiện thanh toán vào cùng luồng audit. Cần xác nhận phạm vi audit yêu cầu của giảng viên/nhóm trước khi mở rộng.

### R3-03 – Phân quyền và danh tính ứng dụng chưa đủ để triển khai dữ liệu thật

Role `role_ung_dung` được cấp EXECUTE các procedure nghiệp vụ; các procedure nhận ID tài khoản/sinh viên qua tham số. Với một SQL login dùng chung, database không tự xác minh người dùng cuối có quyền sở hữu ID truyền vào. Procedure lập hóa đơn cũng mới kiểm tra tài khoản lập tồn tại/hoạt động, chưa ràng buộc vai trò được phép lập hóa đơn.

**Hướng xử lý:** phải chốt mô hình triển khai và vai trò nghiệp vụ trước khi sửa. Không cấp thông tin đăng nhập SQL dùng chung cho người dùng cuối.

### R3-04 – Chưa có quyền đọc dữ liệu cá nhân theo dòng

Role sinh viên/giảng viên hiện chưa có view/procedure lọc hồ sơ, kết quả, hóa đơn hoặc lớp theo đúng danh tính người đang đăng nhập. Không cấp quyền đọc toàn bộ view đăng ký/hóa đơn cho mọi người dùng.

### R3-05 – Hiệu năng chưa có dữ liệu thực nghiệm

Bảy index mới chỉ là ứng viên theo truy vấn. Không thể kết luận tối ưu khi chưa có logical reads, CPU/elapsed time và Actual Execution Plan trước/sau trên cùng bộ dữ liệu.

Đã bổ sung kịch bản đo tại `database/performance/`; kịch bản chưa chạy và bảng kết quả để trống.

## 4. Không thay đổi trong đợt này

- Giữ nguyên 19 bảng và ERD đã duyệt.
- Không đổi quy tắc một hóa đơn/sinh viên/học kỳ, thanh toán đủ một lần.
- Không thay đổi xử lý đăng ký đã đưa vào hóa đơn.
- Không tự thêm vai trò hoặc tự quyết định ai được lập hóa đơn.
- Không tuyên bố views, functions, procedures, triggers, audit, indexes hoặc smoke tests đã chạy thành công.

## 5. Bằng chứng cần thu thập ở SQL Server

1. Kết quả chạy lần lượt toàn bộ script theo `database/README.md`.
2. Kết quả 23 smoke assertions, không chỉ ảnh cấu trúc object.
3. Hai phiên SSMS kiểm tra đồng thời khi chỉ còn một chỗ.
4. Thử quyền bằng các principal riêng: sinh viên, giảng viên, đào tạo, ứng dụng và quản trị.
5. Audit file sau INSERT/UPDATE/DELETE đăng ký và thử DML nhiều dòng.
6. Actual Execution Plan + STATISTICS IO/TIME cho Q06, Q09, Q11 trước/sau index.
7. Kết quả backup/restore trên database thử nghiệm.

