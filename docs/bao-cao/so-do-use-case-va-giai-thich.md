# Sơ đồ Use Case và giải thích

**Đề tài số 7: Quản lý đào tạo theo tín chỉ**  
**Trạng thái:** Sơ đồ đặc tả từ phân tích nghiệp vụ đã duyệt, CHỜ DUYỆT trình bày. Không phải minh chứng toàn bộ 21 chức năng đã có giao diện chạy thực tế.  
Nguồn: [Phân tích nghiệp vụ](../01-phan-tich-nghiep-vu.md), [yêu cầu K75](../00-yeu-cau-do-an.md).

## 1. Sơ đồ

![Sơ đồ Use Case gồm 3 tác nhân, 21 chức năng](so-do-use-case.svg)

Sơ đồ chia thành ba góc nhìn của cùng một hệ thống cho dễ đọc trên báo cáo. Đường liên kết liền thể hiện tác nhân tham gia Use Case. Mã UC01, UC02, UC16 và UC19 xuất hiện ở nhiều góc nhìn vì có tác nhân chung, không phải trường hợp sử dụng mới. UC16 có quản trị viên tra cứu theo FR16, giảng viên là tác nhân chính theo danh sách Use Case. Bản nguồn UML tổng thể: [PlantUML](so-do-use-case.puml).

## 2. Giải thích tác nhân

| Tác nhân | Vai trò |
|---|---|
| ACT01 – Quản trị viên/Phòng đào tạo | Quản lý danh mục, cấu trúc đào tạo, mở lớp, lịch, hóa đơn, thanh toán và báo cáo. |
| ACT02 – Giảng viên | Xem danh sách và cập nhật điểm lớp được phân công. |
| ACT03 – Sinh viên | Tra cứu lớp mở, đăng ký/hủy học phần, xem kết quả và học phí của bản thân. |

Cả ba tác nhân cần đăng nhập/đăng xuất và chỉ được thao tác trong phạm vi quyền tương ứng. Không mô hình hóa cổng thanh toán thật hoặc SSO vì ngoài phạm vi đồ án.

## 3. Giải thích 21 Use Case

| Mã | Chức năng | Tác nhân | Kết quả nghiệp vụ |
|---|---|---|---|
| UC01 | Đăng nhập | Quản trị viên, Giảng viên, Sinh viên | Xác thực tài khoản, mở phiên làm việc theo vai trò. |
| UC02 | Đăng xuất | Quản trị viên, Giảng viên, Sinh viên | Kết thúc phiên, trở về màn hình đăng nhập. |
| UC03 | Quản lý danh mục khoa/ngành/lớp | Quản trị viên | Cập nhật khoa, ngành và lớp hành chính; giữ các tham chiếu hợp lệ. |
| UC04 | Quản lý sinh viên | Quản trị viên | Thêm, sửa hoặc tra cứu hồ sơ sinh viên theo quyền. |
| UC05 | Quản lý giảng viên | Quản trị viên | Quản lý và tra cứu hồ sơ giảng viên. |
| UC06 | Quản lý học phần | Quản trị viên | Quản lý mã, tên và số tín chỉ hợp lệ. |
| UC07 | Khai báo học phần tiên quyết | Quản trị viên | Xác định quan hệ học phần cần hoàn thành trước khi đăng ký. |
| UC08 | Quản lý chương trình đào tạo | Quản trị viên | Quản lý chương trình áp dụng cho ngành và khóa. |
| UC09 | Gán học phần vào chương trình | Quản trị viên | Phân loại học phần bắt buộc/tự chọn trong chương trình. |
| UC10 | Quản lý học kỳ | Quản trị viên | Thiết lập học kỳ, năm học và các mốc thời gian. |
| UC11 | Mở lớp học phần | Quản trị viên | Tạo lớp tín chỉ, phân công giảng viên, đặt sĩ số tối đa. |
| UC12 | Xếp lịch và phòng học | Quản trị viên | Gán phòng, ngày/giờ và khoảng thời gian hiệu lực của lịch. |
| UC13 | Tra cứu lớp học phần mở | Sinh viên | Xem danh sách lớp của đợt đăng ký, thông tin học phần và chỗ còn lại. |
| UC14 | Đăng ký học phần | Sinh viên | Kiểm tra trạng thái/thời hạn, đăng ký trùng, tiên quyết, trùng lịch và sĩ số; ghi một đăng ký hợp lệ hoặc từ chối. |
| UC15 | Hủy đăng ký học phần | Sinh viên | Kiểm tra quyền, trạng thái, hạn hủy và điều kiện hóa đơn; chuyển trạng thái HUY, không xóa lịch sử. |
| UC16 | Xem danh sách lớp học phần | Quản trị viên (tra cứu), Giảng viên | Giảng viên xem sinh viên lớp được phân công; quản trị viên tra cứu theo quyền (FR16). |
| UC17 | Nhập/cập nhật điểm | Giảng viên | Giảng viên được phân công lưu điểm tổng kết 0–10, tài khoản và thời điểm cập nhật. |
| UC18 | Xem kết quả học tập | Sinh viên | Sinh viên tra cứu kết quả của bản thân. |
| UC19 | Tính và xem học phí | Quản trị viên, Sinh viên | Quản trị viên phát hành hóa đơn một lần theo học kỳ, lưu chi tiết đơn giá; sinh viên xem hóa đơn cá nhân. |
| UC20 | Ghi nhận thanh toán | Quản trị viên | Quản trị viên ghi nhận đúng tổng tiền, tối đa một lần cho mỗi hóa đơn. |
| UC21 | Xem báo cáo đào tạo | Quản trị viên | Tổng hợp đăng ký, sĩ số, kết quả và học phí phục vụ quản lý. |

## 4. Các luồng trọng tâm và điều kiện

| Use Case | Tiền điều kiện | Luồng chính | Ngoại lệ và hậu điều kiện |
|---|---|---|---|
| UC14 – Đăng ký | Sinh viên đã xác thực; lớp mở đúng đợt | Chọn lớp → gọi stored procedure → kiểm tra BR04–09 trong giao dịch → ghi đăng ký | Sai điều kiện thì từ chối, không ghi dở dang; không vượt sĩ số. |
| UC15 – Hủy | Đăng ký thuộc sinh viên, đang hợp lệ | Chọn đăng ký → kiểm tra hạn và điều kiện → cập nhật HUY | Hết hạn/không có quyền/đã liên kết hóa đơn bị từ chối; lịch sử được giữ. |
| UC17 – Điểm | Giảng viên được phân công; đăng ký hoạt động | Chọn lớp/sinh viên → nhập điểm 0–10 → lưu điểm, người và thời điểm cập nhật | Từ chối không thuộc lớp, đã hủy hoặc điểm sai; đây là luồng dự kiến, chưa có minh chứng Swing. |
| UC19 – Học phí | Có đăng ký hiệu lực, đơn giá; quản trị viên phát hành | Tạo hóa đơn và các dòng snapshot theo đăng ký hợp lệ tại thời điểm lập → sinh viên tra cứu | Không cấp hóa đơn trùng; không tự sửa hóa đơn đã phát hành. Điều chỉnh sau phát hành nằm ngoài luồng hiện tại. |
| UC20 – Thanh toán | Hóa đơn chưa thanh toán | Nhập đúng tổng tiền → gọi procedure thanh toán → ghi một giao dịch, cập nhật trạng thái | Từ chối thiếu tiền hoặc lần hai; không có thanh toán từng phần. |

## 5. Đối chiếu với triển khai

- Tiêu chí phân tích K75: tối thiểu 3 tác nhân, 15 Use Case, 10 BR. Sơ đồ có 3 tác nhân, 21 Use Case và tham chiếu 16 BR đã đặc tả. Không tăng số Use Case chỉ để đạt ngưỡng.
- Các nhánh đăng ký/hủy, hóa đơn/thanh toán đã có ca SQL kiểm chứng. Ngày 29/12, sáu luồng được chọn đã chạy qua DAO/service với JDBC riêng; cửa sổ login mở. Chưa xác minh đủ sáu thao tác GUI trực tiếp. [Kết quả](ket-qua-kiem-thu-ung-dung-2026-12-29.md).
- Đề xuất ưu tiên 6 luồng ứng dụng có ý nghĩa: UC13, UC14, UC15, UC17, UC19, UC20; đăng nhập/đăng xuất và danh sách lớp đi kèm để thao tác đúng vai trò. Các chức năng còn lại tiếp tục theo phạm vi đã duyệt; chỉ đánh dấu hoàn thành khi chạy thật.
- Khi biên tập báo cáo, đưa sơ đồ và phần giải thích tác nhân vào chương 2, bảng giải thích Use Case sau sơ đồ. Luồng SQL và kết quả thử nghiệm đặt ở chương 4–6, giao diện thực tế đặt chương 7. Không gọi sơ đồ là kết quả app.
