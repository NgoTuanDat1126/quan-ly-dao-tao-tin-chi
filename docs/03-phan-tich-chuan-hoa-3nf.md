# PHÂN TÍCH CHUẨN HÓA VÀ PHỤ THUỘC HÀM
## Cơ sở dữ liệu Quản lý đào tạo tín chỉ

- Phiên bản: 0.1
- Phạm vi: 19 bảng trong `database/quan-ly-dao-tao-tin-chi.sql`.
- Căn cứ: DDL SQL Server và ERD phiên bản 1.2 đã được duyệt.
- Mục đích: cung cấp cơ sở kiểm tra chuẩn 3NF, xác định khóa và ghi nhận các thuộc tính dẫn xuất/được lưu để chụp dữ liệu tại thời điểm nghiệp vụ.
- Lưu ý: đây là phân tích cấu trúc theo DDL hiện tại; các quy tắc nghiệp vụ liên bảng không tự động trở thành phụ thuộc hàm được CSDL cưỡng chế.

## 1. Nguyên tắc phân tích

Một quan hệ đạt 3NF nếu với mọi phụ thuộc hàm không tầm thường (X \to A), ít nhất một điều kiện đúng:
1. (X) là siêu khóa; hoặc
2. (A) là thuộc tính khóa (prime attribute), tức thuộc ít nhất một khóa ứng viên.

Phân tích dựa trên:
- Khóa chính được khai báo trong DDL.
- UNIQUE constraint và filtered unique index; với filtered index, tính duy nhất chỉ đúng trong miền các dòng thỏa điều kiện lọc.
- Các phụ thuộc nghiệp vụ được nêu rõ là giả định, không tự xem chúng là ràng buộc đã triển khai.

## 2. Phân tích khóa và phụ thuộc hàm theo 19 bảng

| Bảng | Khóa chính | Khóa ứng viên/duy nhất khác | Phụ thuộc hàm chính và nhận xét |
|---|---|---|---|
| `Khoa` | `MaKhoa` | `MaKhoaCode` | Mỗi khóa hoặc mã khoa xác định tên khoa và trạng thái. |
| `HocKy` | `MaHocKy` | `(TenNamHoc, TenHocKy)` | Cặp năm học–học kỳ xác định ngày bắt đầu/kết thúc và các mốc đăng ký. |
| `PhongHoc` | `MaPhong` | `MaPhongCode` | Mã phòng xác định tên, sức chứa và trạng thái. |
| `HocPhan` | `MaHocPhan` | `MaHocPhanCode` | Mã học phần xác định tên, số tín chỉ, nhóm học phần, mô tả và trạng thái. |
| `Nganh` | `MaNganh` | `MaNganhCode` | Mã ngành xác định khoa quản lý và tên ngành. |
| `GiangVien` | `MaGiangVien` | `MaGiangVienCode` | Mã giảng viên xác định khoa, họ tên, liên hệ và trạng thái. |
| `ChuongTrinhHoc` | `MaChuongTrinh` | Chưa khai báo | Mã chương trình xác định ngành, tên, khóa áp dụng và trạng thái. |
| `LopSinhVien` | `MaLop` | `MaLopCode` | Mã lớp xác định chương trình, tên lớp và khóa học. |
| `SinhVien` | `MaSinhVien` | `MaSinhVienCode` | Mã sinh viên xác định lớp và các thông tin hồ sơ. |
| `TaiKhoan` | `MaTaiKhoan` | `TenDangNhap`; FK hồ sơ duy nhất trong miền khác NULL | Tên đăng nhập xác định hash mật khẩu, vai trò, trạng thái và thời điểm tạo. Mỗi hồ sơ sinh viên/giảng viên chỉ gắn tối đa một tài khoản nhờ filtered unique index. |
| `HocPhanTienQuyet` | `(MaHocPhan, MaHocPhanTienQuyet)` | Trùng khóa chính ghép | Quan hệ kết hợp; không có thuộc tính không khóa. CHECK ngăn học phần tự là tiên quyết của chính nó. |
| `HocPhanChuongTrinh` | `(MaChuongTrinh, MaHocPhan)` | Trùng khóa chính ghép | Cặp chương trình–học phần xác định loại học phần và học kỳ dự kiến. |
| `LopTinChi` | `MaLopTinChi` | `(MaHocPhan, MaHocKy, MaNhom)` | Mã lớp tín chỉ hoặc bộ học phần–học kỳ–nhóm xác định giảng viên, sĩ số tối đa và trạng thái. |
| `LichHoc` | `MaLichHoc` | Chưa khai báo | Mã lịch xác định lớp tín chỉ, phòng, thứ, giờ và khoảng ngày áp dụng. |
| `DangKyTinChi` | `MaDangKy` | Không có khóa duy nhất toàn thời gian; filtered unique theo SV/lớp khi trạng thái = DANG_KY | Mã đăng ký xác định sinh viên, lớp tín chỉ, thời điểm, trạng thái, điểm và thông tin cập nhật. Index lọc chỉ ngăn hai đăng ký đang hoạt động cùng SV/lớp. |
| `DonGiaHocPhi` | `MaDonGia` | `(MaHocKy, NhomHocPhan)` | Học kỳ và nhóm học phần xác định đơn giá. |
| `HoaDonHocPhi` | `MaHoaDon` | `(MaSinhVien, MaHocKy)` | Mã hóa đơn hoặc cặp sinh viên–học kỳ xác định ngày lập, hạn thanh toán, tổng tiền, trạng thái và tài khoản lập. |
| `ChiTietHoaDon` | `MaChiTiet` | `MaDangKy` | Mã chi tiết hoặc mã đăng ký xác định hóa đơn, số tín chỉ tính phí, đơn giá áp dụng và thành tiền. |
| `ThanhToan` | `MaThanhToan` | `MaHoaDon` | Mã thanh toán hoặc mã hóa đơn xác định thời điểm, số tiền, phương thức và ghi chú. |

## 3. Chứng minh phụ thuộc hàm trên các bảng tiêu biểu

### 3.1. Bảng SinhVien

Các khóa ứng viên được DDL bảo đảm:
- (K_1 = \{MaSinhVien\}) (PRIMARY KEY).
- (K_2 = \{MaSinhVienCode\}) (UNIQUE).

Phụ thuộc hàm:
- (MaSinhVien \to MaLop, MaSinhVienCode, HoTen, NgaySinh, GioiTinh, Email, SoDienThoai, DiaChi, TrangThai).
- (MaSinhVienCode \to MaSinhVien, MaLop, HoTen, NgaySinh, GioiTinh, Email, SoDienThoai, DiaChi, TrangThai).

Cả hai vế trái đều là khóa ứng viên. DDL không lưu lặp tên lớp, tên chương trình hoặc tên ngành trong bảng sinh viên; các thông tin đó được truy xuất qua khóa ngoại. Vì vậy không phát sinh phụ thuộc bắc cầu kiểu MaSinhVien → MaLop → TenChuongTrinh trong cùng quan hệ SinhVien. Bảng đạt BCNF theo các phụ thuộc hàm đã xác định.

### 3.2. Bảng LopTinChi

Các khóa ứng viên:
- (K_1 = \{MaLopTinChi\}) (PRIMARY KEY).
- (K_2 = \{MaHocPhan, MaHocKy, MaNhom\}) (UNIQUE).

Phụ thuộc hàm:
- (MaLopTinChi \to MaHocPhan, MaHocKy, MaGiangVien, MaNhom, SiSoToiDa, TrangThai).
- ((MaHocPhan, MaHocKy, MaNhom) \to MaLopTinChi, MaGiangVien, SiSoToiDa, TrangThai).

Hai vế trái là khóa ứng viên. Bảng không lưu tên học phần, tên học kỳ hoặc tên giảng viên mà lưu khóa ngoại, tránh lặp các thuộc tính mô tả từ bảng cha. Bảng đạt BCNF theo các phụ thuộc hàm đã xác định, với điều kiện bộ ba học phần–học kỳ–nhóm thực sự là quy tắc định danh lớp theo nghiệp vụ đã duyệt.

### 3.3. Bảng DonGiaHocPhi

Các khóa ứng viên:
- (K_1 = \{MaDonGia\}) (PRIMARY KEY).
- (K_2 = \{MaHocKy, NhomHocPhan\}) (UNIQUE).

Phụ thuộc hàm:
- (MaDonGia \to MaHocKy, NhomHocPhan, DonGia).
- ((MaHocKy, NhomHocPhan) \to MaDonGia, DonGia).

Hai vế trái đều là khóa ứng viên. Mỗi nhóm học phần có một đơn giá trong một học kỳ; đơn giá không được lặp vào từng học phần. Bảng đạt BCNF theo DDL hiện tại.

### 3.4. Bảng HocPhanChuongTrinh

Khóa ứng viên duy nhất được khai báo là ((MaChuongTrinh, MaHocPhan)). Phụ thuộc hàm:
((MaChuongTrinh, MaHocPhan) \to LoaiHocPhan, HocKyDuKien).

Không có phụ thuộc bộ phận từ riêng MaChuongTrinh hoặc MaHocPhan được xác định bởi mô hình. Hai thuộc tính không khóa phụ thuộc đầy đủ vào khóa ghép. Bảng đạt 3NF (và BCNF theo các phụ thuộc hàm đã mô hình hóa).

### 3.5. Bảng TaiKhoan

Các khóa ứng viên:
- ({MaTaiKhoan}).
- ({TenDangNhap}).
- ({MaSinhVien}) trong tập dòng có MaSinhVien khác NULL.
- ({MaGiangVien}) trong tập dòng có MaGiangVien khác NULL.

Phụ thuộc hàm áp dụng trong miền tương ứng:
- (MaTaiKhoan \to MaSinhVien, MaGiangVien, TenDangNhap, MatKhauHash, VaiTro, TrangThai, NgayTao).
- (TenDangNhap \to MaTaiKhoan) và các thuộc tính còn lại.
- Mỗi MaSinhVien khác NULL xác định tối đa một tài khoản; tương tự với MaGiangVien.

Hai filtered unique index là cần thiết vì nhiều tài khoản quản trị được phép có cả hai FK hồ sơ là NULL. CHECK VaiTro bảo đảm tổ hợp vai trò và FK hợp lệ trong từng dòng.

## 4. Đánh giá 3NF và thuộc tính dẫn xuất

### 4.1. Kết luận theo từng nhóm

- Các bảng danh mục có khóa đơn và mã nghiệp vụ UNIQUE: Khoa, PhongHoc, HocPhan, Nganh, GiangVien, LopSinhVien, SinhVien.
- Các bảng kết hợp có khóa ghép: HocPhanTienQuyet và HocPhanChuongTrinh.
- Các bảng nghiệp vụ có khóa chính và/hoặc khóa ứng viên được nêu trong DDL: HocKy, ChuongTrinhHoc, TaiKhoan, LopTinChi, LichHoc, DangKyTinChi, DonGiaHocPhi, HoaDonHocPhi, ChiTietHoaDon, ThanhToan.
- Theo các phụ thuộc hàm được xác định từ khóa và quy tắc nghiệp vụ hiện có, cấu trúc được thiết kế theo 3NF; nhiều bảng đạt BCNF. Không phát hiện thuộc tính mô tả của bảng cha bị lưu lặp trong bảng con.

### 4.2. Thành tiền trong ChiTietHoaDon

`ThanhTien` được tính bằng `SoTinChiTinhPhi * DonGiaApDung` và có CHECK constraint cùng dòng để giữ công thức nhất quán. Đây là giá trị dẫn xuất được lưu có kiểm soát, không phải dữ liệu được nhập độc lập. Khi thuyết minh 3NF cần công khai đây là quyết định lưu giá trị tính toán để truy vấn/in hóa đơn thuận tiện; CHECK ngăn giá trị lệch công thức. Phương án kỹ thuật khác là dùng computed column trong SQL Server, nhưng việc đổi cột hiện tại cần migration và kiểm thử trước khi thay đổi.

### 4.3. Tổng tiền trong HoaDonHocPhi

`TongTien` là tổng hợp từ nhiều dòng `ChiTietHoaDon`. Đây là giá trị tổng hợp liên bảng được lưu tại thời điểm phát hành hóa đơn để bảo toàn số tiền phải thu, kể cả khi danh mục học phần/đơn giá thay đổi về sau. DDL hiện tại mới có CHECK `TongTien >= 0`, chưa có cơ chế trong script gốc tự bảo đảm `TongTien = SUM(ChiTietHoaDon.ThanhTien)`. Cần bảo đảm bằng stored procedure lập hóa đơn trong một transaction và kiểm tra đối chiếu; không dùng CHECK constraint thông thường cho phép tổng hợp nhiều dòng.

### 4.4. Ảnh chụp đơn giá và số tín chỉ

`SoTinChiTinhPhi` và `DonGiaApDung` trong ChiTietHoaDon là snapshot tại thời điểm lập hóa đơn. Việc không tham chiếu động đến số tín chỉ/đơn giá hiện hành giúp giữ lịch sử tài chính. Không thay các snapshot này bằng phép JOIN đến giá hiện tại khi xem hóa đơn cũ.

## 5. Những giới hạn toàn vẹn phát hiện trong DDL hiện tại

Các nội dung dưới đây là quy tắc liên bảng hoặc quy tắc nhiều dòng; chúng không được bảo đảm chỉ bằng PK/FK/UNIQUE/CHECK hiện tại:

1. `ThanhToan.SoTien` phải bằng `HoaDonHocPhi.TongTien`; DDL mới kiểm tra SoTien > 0 và UNIQUE MaHoaDon.
2. `HoaDonHocPhi.TongTien` phải bằng tổng chi tiết; DDL mới kiểm tra TongTien >= 0.
3. Chi tiết hóa đơn phải thuộc đúng sinh viên và học kỳ của hóa đơn, đồng thời đăng ký liên quan phải thuộc đúng sinh viên/học kỳ; các FK riêng lẻ chưa bảo đảm sự khớp này.
4. Chỉ tài khoản QUAN_TRI được lập hóa đơn; ERD nêu kiểm tra nghiệp vụ nhưng DDL chưa có FK/constraint liên bảng thực hiện điều đó.
5. Sĩ số lớp, trùng lịch, sức chứa phòng, tiên quyết và cửa sổ thời gian đăng ký cần xử lý trong transaction/procedure hoặc tầng nghiệp vụ.
6. Filtered unique index trên DangKyTinChi chỉ ngăn trùng đăng ký đang hoạt động theo đúng chuỗi trạng thái `DANG_KY`; ứng dụng phải thống nhất giá trị này.

Các giới hạn này không đồng nghĩa phải thêm bảng hoặc thay đổi ERD đã duyệt. Ưu tiên triển khai logic trong stored procedure/transaction, kèm kiểm thử đồng thời và kiểm thử vi phạm.

## 6. Khóa ngoại và hành động xóa/cập nhật

Script DDL hiện khai báo 26 khóa ngoại nhưng không chỉ định `ON DELETE` hoặc `ON UPDATE`. Theo hành vi mặc định của SQL Server, các FK này dùng `NO ACTION`: không cho xóa/cập nhật khóa cha nếu còn bản ghi con tham chiếu. Đây là chính sách an toàn để tránh xóa dây chuyền hồ sơ học tập, đăng ký và chứng từ tài chính. Nếu sau này cần cascade ở một quan hệ cụ thể, phải đánh giá riêng và cập nhật migration/tài liệu; không tự bật cascade hàng loạt.

## 7. Kết luận

Thiết kế 19 bảng tách các thực thể danh mục, quan hệ kết hợp và nghiệp vụ; khóa ứng viên được khai báo rõ ở các bảng có mã nghiệp vụ hoặc tổ hợp định danh. Phân tích trên cung cấp chứng minh phụ thuộc hàm cho ít nhất ba bảng và ghi nhận rõ các giá trị dẫn xuất được lưu có kiểm soát. Trước khi tuyên bố hoàn tất toàn bộ tiêu chí CSDL, cần bổ sung stored procedure/transaction và test để cưỡng chế các quy tắc liên bảng ở Mục 5, đồng thời kiểm tra dữ liệu thực tế bằng các truy vấn đối chiếu.
