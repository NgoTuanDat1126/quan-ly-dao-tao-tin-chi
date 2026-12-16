# THIẾT KẾ CƠ SỞ DỮ LIỆU ERD
## Hệ thống quản lý đào tạo theo tín chỉ

- Phiên bản: 1.2
- Trạng thái: Đã được duyệt.
- Nền tảng triển khai: Microsoft SQL Server Database Engine; ứng dụng Java Swing kết nối bằng JDBC.
- Công cụ quản lý CSDL: SQL Server Management Studio (SSMS) 22.
- Quy ước tên: PascalCase, tiếng Việt không dấu, tên bảng phản ánh trực tiếp nghiệp vụ.

## 1. Tổng quan

Cơ sở dữ liệu gồm 19 bảng, chia thành 5 nhóm:

| Nhóm | Bảng |
|---|---|
| Tài khoản và cơ cấu tổ chức | `TaiKhoan`, `Khoa`, `Nganh`, `ChuongTrinhHoc`, `LopSinhVien`, `SinhVien`, `GiangVien` |
| Học phần và chương trình | `HocPhan`, `HocPhanTienQuyet`, `HocPhanChuongTrinh` |
| Học kỳ và tổ chức lớp | `HocKy`, `LopTinChi`, `PhongHoc`, `LichHoc` |
| Đăng ký và kết quả | `DangKyTinChi` |
| Học phí | `DonGiaHocPhi`, `HoaDonHocPhi`, `ChiTietHoaDon`, `ThanhToan` |

### 1.1. Quy ước dữ liệu

- `INT IDENTITY(1,1)`: khóa chính tự tăng.
- `NVARCHAR`: chuỗi Unicode, phù hợp dữ liệu tiếng Việt.
- `VARCHAR`: mã định danh, email hoặc giá trị không cần Unicode.
- `DATE`, `TIME(0)`, `DATETIME2`: ngày, giờ và thời điểm.
- `BIT`: giá trị đúng/sai.
- `DECIMAL`: số điểm và tiền; tránh dùng kiểu số thực dấu phẩy động cho tiền.
- `PK`: khóa chính; `FK`: khóa ngoại; `UQ`: duy nhất; `CK`: kiểm tra; `DF`: giá trị mặc định.
- Các cột bắt buộc dùng `NOT NULL`; cột tùy chọn ghi rõ `NULL`.

## 2. Chi tiết cấu trúc 19 bảng

### Nhóm A – Tài khoản và cơ cấu tổ chức

### 2.1. Bảng `TaiKhoan`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaTaiKhoan | INT | PK, IDENTITY |
| MaSinhVien | INT | FK → SinhVien, NULL |
| MaGiangVien | INT | FK → GiangVien, NULL |
| TenDangNhap | VARCHAR(50) | NOT NULL, UQ |
| MatKhauHash | VARCHAR(255) | NOT NULL |
| VaiTro | VARCHAR(20) | NOT NULL, CK |
| TrangThai | NVARCHAR(30) | NOT NULL |
| NgayTao | DATETIME2 | NOT NULL, DF = SYSDATETIME() |

Giá trị `VaiTro`: `QUAN_TRI`, `SINH_VIEN`, `GIANG_VIEN`.

Quy tắc vai trò và hồ sơ:
- `QUAN_TRI`: `MaSinhVien` và `MaGiangVien` đều NULL.
- `SINH_VIEN`: `MaSinhVien` có giá trị, `MaGiangVien` NULL.
- `GIANG_VIEN`: `MaGiangVien` có giá trị, `MaSinhVien` NULL.
- Tạo filtered unique index riêng trên `MaSinhVien` với điều kiện `MaSinhVien IS NOT NULL` và trên `MaGiangVien` với điều kiện `MaGiangVien IS NOT NULL`; mỗi hồ sơ chỉ gắn tối đa một tài khoản, đồng thời cho phép nhiều tài khoản quản trị có hai FK đều NULL.
- Có thể kiểm tra tổ hợp vai trò và hai FK bằng một CHECK constraint vì tất cả giá trị đều nằm trong cùng bảng.

### 2.2. Bảng `Khoa`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaKhoa | INT | PK, IDENTITY |
| MaKhoaCode | VARCHAR(20) | NOT NULL, UQ |
| TenKhoa | NVARCHAR(150) | NOT NULL |
| TrangThai | NVARCHAR(30) | NOT NULL |

### 2.3. Bảng `Nganh`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaNganh | INT | PK, IDENTITY |
| MaKhoa | INT | FK → Khoa, NOT NULL |
| MaNganhCode | VARCHAR(20) | NOT NULL, UQ |
| TenNganh | NVARCHAR(150) | NOT NULL |

### 2.4. Bảng `ChuongTrinhHoc`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaChuongTrinh | INT | PK, IDENTITY |
| MaNganh | INT | FK → Nganh, NOT NULL |
| TenChuongTrinh | NVARCHAR(150) | NOT NULL |
| KhoaApDung | NVARCHAR(30) | NOT NULL |
| TrangThai | NVARCHAR(30) | NOT NULL |

### 2.5. Bảng `LopSinhVien`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaLop | INT | PK, IDENTITY |
| MaChuongTrinh | INT | FK → ChuongTrinhHoc, NOT NULL |
| MaLopCode | VARCHAR(20) | NOT NULL, UQ |
| TenLop | NVARCHAR(100) | NOT NULL |
| KhoaHoc | NVARCHAR(30) | NOT NULL |

Ngành của lớp được suy ra qua chương trình học; không lưu lặp `MaNganh`.

### 2.6. Bảng `SinhVien`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaSinhVien | INT | PK, IDENTITY |
| MaLop | INT | FK → LopSinhVien, NOT NULL |
| MaSinhVienCode | VARCHAR(20) | NOT NULL, UQ |
| HoTen | NVARCHAR(150) | NOT NULL |
| NgaySinh | DATE | NULL |
| GioiTinh | NVARCHAR(10) | NULL |
| Email | VARCHAR(150) | NULL |
| SoDienThoai | VARCHAR(20) | NULL |
| DiaChi | NVARCHAR(300) | NULL |
| TrangThai | NVARCHAR(30) | NOT NULL |

### 2.7. Bảng `GiangVien`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaGiangVien | INT | PK, IDENTITY |
| MaKhoa | INT | FK → Khoa, NOT NULL |
| MaGiangVienCode | VARCHAR(20) | NOT NULL, UQ |
| HoTen | NVARCHAR(150) | NOT NULL |
| Email | VARCHAR(150) | NULL |
| SoDienThoai | VARCHAR(20) | NULL |
| TrangThai | NVARCHAR(30) | NOT NULL |

### Nhóm B – Học phần và chương trình đào tạo

### 2.8. Bảng `HocPhan`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaHocPhan | INT | PK, IDENTITY |
| MaHocPhanCode | VARCHAR(20) | NOT NULL, UQ |
| TenHocPhan | NVARCHAR(150) | NOT NULL |
| SoTinChi | TINYINT | NOT NULL, CK > 0 |
| NhomHocPhan | NVARCHAR(100) | NOT NULL |
| MoTa | NVARCHAR(500) | NULL |
| TrangThai | NVARCHAR(30) | NOT NULL |

`NhomHocPhan` xác định nhóm dùng để tra đơn giá học phí trong từng học kỳ. Ví dụ: `DAI_CUONG`, `CO_SO_NGANH`, `CHUYEN_NGANH`. Giá trị nhóm phải thống nhất với `DonGiaHocPhi.NhomHocPhan`.

### 2.9. Bảng `HocPhanTienQuyet`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaHocPhan | INT | PK (ghép), FK → HocPhan |
| MaHocPhanTienQuyet | INT | PK (ghép), FK → HocPhan |

Hai cột tạo thành khóa chính ghép. Không cho phép một học phần tự làm tiên quyết cho chính nó. Quy tắc tránh chu trình tiên quyết nhiều cấp cần kiểm tra ở tầng nghiệp vụ hoặc bằng logic CSDL phù hợp.

### 2.10. Bảng `HocPhanChuongTrinh`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaChuongTrinh | INT | PK (ghép), FK → ChuongTrinhHoc |
| MaHocPhan | INT | PK (ghép), FK → HocPhan |
| LoaiHocPhan | VARCHAR(20) | NOT NULL |
| HocKyDuKien | TINYINT | NOT NULL |

Khóa chính ghép `(MaChuongTrinh, MaHocPhan)`. `LoaiHocPhan` dự kiến nhận các giá trị như `BAT_BUOC`, `TU_CHON`.

### Nhóm C – Học kỳ, lớp tín chỉ và lịch học

### 2.11. Bảng `HocKy`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaHocKy | INT | PK, IDENTITY |
| TenNamHoc | VARCHAR(9) | NOT NULL |
| TenHocKy | NVARCHAR(30) | NOT NULL |
| NgayBatDau | DATE | NOT NULL |
| NgayKetThuc | DATE | NOT NULL |
| MoDangKy | DATE | NULL |
| DongDangKy | DATE | NULL |
| HanHuy | DATE | NULL |

- UNIQUE `(TenNamHoc, TenHocKy)`.
- CHECK `NgayBatDau <= NgayKetThuc`.
- Khi các mốc đăng ký được nhập, kiểm tra thời gian mở trước thời gian đóng và hạn hủy phù hợp.
- Năm học được lưu trực tiếp dưới dạng chuỗi, ví dụ `2026-2027`; thiết kế hiện tại không có bảng `NamHoc` riêng.

### 2.12. Bảng `LopTinChi`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaLopTinChi | INT | PK, IDENTITY |
| MaHocPhan | INT | FK → HocPhan, NOT NULL |
| MaHocKy | INT | FK → HocKy, NOT NULL |
| MaGiangVien | INT | FK → GiangVien, NOT NULL |
| MaNhom | VARCHAR(20) | NOT NULL |
| SiSoToiDa | INT | NOT NULL, CK > 0 |
| TrangThai | NVARCHAR(30) | NOT NULL |

UNIQUE `(MaHocPhan, MaHocKy, MaNhom)`.

### 2.13. Bảng `PhongHoc`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaPhong | INT | PK, IDENTITY |
| MaPhongCode | VARCHAR(20) | NOT NULL, UQ |
| TenPhong | NVARCHAR(100) | NOT NULL |
| SucChua | INT | NOT NULL, CK > 0 |
| TrangThai | NVARCHAR(30) | NOT NULL |

### 2.14. Bảng `LichHoc`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaLichHoc | INT | PK, IDENTITY |
| MaLopTinChi | INT | FK → LopTinChi, NOT NULL |
| MaPhong | INT | FK → PhongHoc, NOT NULL |
| Thu | TINYINT | NOT NULL, CK BETWEEN 2 AND 8 |
| GioBatDau | TIME(0) | NOT NULL |
| GioKetThuc | TIME(0) | NOT NULL |
| NgayBatDau | DATE | NOT NULL |
| NgayKetThuc | DATE | NOT NULL |

Quy ước thứ: 2 = Thứ Hai, 3 = Thứ Ba, 4 = Thứ Tư, 5 = Thứ Năm, 6 = Thứ Sáu, 7 = Thứ Bảy, 8 = Chủ Nhật. Không phụ thuộc thiết lập ngôn ngữ của SQL Server khi tính thứ trong tuần.

CHECK: `GioBatDau < GioKetThuc` và `NgayBatDau <= NgayKetThuc`.

### Nhóm D – Đăng ký và kết quả học tập

### 2.15. Bảng `DangKyTinChi`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaDangKy | INT | PK, IDENTITY |
| MaSinhVien | INT | FK → SinhVien, NOT NULL |
| MaLopTinChi | INT | FK → LopTinChi, NOT NULL |
| NgayDangKy | DATETIME2 | NOT NULL, DF = SYSDATETIME() |
| TrangThai | VARCHAR(20) | NOT NULL |
| DiemTongKet | DECIMAL(4,2) | NULL, CK 0–10 |
| NgayCapNhatDiem | DATETIME2 | NULL |
| MaTaiKhoanCapNhat | INT | FK → TaiKhoan, NULL |

Trạng thái đăng ký:
- `DANG_KY`: đăng ký đang có hiệu lực.
- `HUY`: đăng ký đã hủy.

Quy tắc:
- Tạo filtered unique index trên `(MaSinhVien, MaLopTinChi)` với điều kiện `TrangThai = 'DANG_KY'`. Nhờ đó, một sinh viên chỉ có một đăng ký đang hoạt động cho cùng lớp tín chỉ.
- Khi đăng ký lại sau khi hủy, tạo bản ghi mới; không khôi phục bằng cách ghi đè lịch sử cũ.
- Chỉ nhập điểm tổng kết khi sinh viên hoàn thành lớp học phần; không nhập điểm cho đăng ký đã hủy.
- Điểm tổng kết theo thang 0–10. `MaTaiKhoanCapNhat` lưu tài khoản thực hiện cập nhật gần nhất; nếu cần lịch sử nhiều lần sửa điểm chi tiết, có thể xem xét nhật ký kiểm toán ở giai đoạn mở rộng.

### Nhóm E – Học phí và thanh toán

### 2.16. Bảng `DonGiaHocPhi`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaDonGia | INT | PK, IDENTITY |
| MaHocKy | INT | FK → HocKy, NOT NULL |
| NhomHocPhan | NVARCHAR(100) | NOT NULL |
| DonGia | DECIMAL(10,2) | NOT NULL, CK >= 0 |

UNIQUE `(MaHocKy, NhomHocPhan)`. `NhomHocPhan` phải khớp với nhóm đã khai báo tại `HocPhan.NhomHocPhan`. Ví dụ các mã nhóm: `DAI_CUONG`, `CO_SO_NGANH`, `CHUYEN_NGANH`. Khi lập hóa đơn, hệ thống lấy nhóm từ học phần rồi tra đơn giá theo học kỳ và nhóm tương ứng.

### 2.17. Bảng `HoaDonHocPhi`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaHoaDon | INT | PK, IDENTITY |
| MaSinhVien | INT | FK → SinhVien, NOT NULL |
| MaHocKy | INT | FK → HocKy, NOT NULL |
| MaTaiKhoanLap | INT | FK → TaiKhoan, NOT NULL |
| NgayLap | DATETIME2 | NOT NULL |
| HanThanhToan | DATE | NULL |
| TongTien | DECIMAL(12,2) | NOT NULL, CK >= 0 |
| TrangThai | NVARCHAR(30) | NOT NULL |

UNIQUE `(MaSinhVien, MaHocKy)`: mỗi sinh viên tối đa một hóa đơn trong một học kỳ.

`MaTaiKhoanLap` phải là tài khoản có vai trò `QUAN_TRI`; kiểm tra trong tầng nghiệp vụ.

### 2.18. Bảng `ChiTietHoaDon`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaChiTiet | INT | PK, IDENTITY |
| MaHoaDon | INT | FK → HoaDonHocPhi, NOT NULL |
| MaDangKy | INT | FK → DangKyTinChi, NOT NULL, UQ |
| SoTinChiTinhPhi | TINYINT | NOT NULL |
| DonGiaApDung | DECIMAL(10,2) | NOT NULL |
| ThanhTien | DECIMAL(12,2) | NOT NULL |

Công thức: `ThanhTien = SoTinChiTinhPhi * DonGiaApDung`.

- `MaDangKy` UNIQUE: một bản ghi đăng ký không được đưa vào nhiều dòng chi tiết hóa đơn.
- Số tín chỉ và đơn giá được chụp lại tại thời điểm lập hóa đơn; không phụ thuộc thay đổi danh mục học phần hoặc đơn giá sau này.
- Tổng tiền hóa đơn phải bằng tổng `ThanhTien` của các dòng chi tiết. Kiểm tra bằng transaction/tầng nghiệp vụ; CHECK thông thường không kiểm tra được tổng trên nhiều dòng.
- Khi lập hóa đơn, chỉ lấy các đăng ký còn hiệu lực tại thời điểm lập.

### 2.19. Bảng `ThanhToan`

| Thuộc tính | Kiểu dữ liệu | Ràng buộc |
|---|---|---|
| MaThanhToan | INT | PK, IDENTITY |
| MaHoaDon | INT | FK → HoaDonHocPhi, NOT NULL, UQ |
| NgayThanhToan | DATETIME2 | NOT NULL |
| SoTien | DECIMAL(12,2) | NOT NULL, CK > 0 |
| PhuongThuc | NVARCHAR(50) | NOT NULL |
| GhiChu | NVARCHAR(300) | NULL |

UNIQUE `MaHoaDon`: mỗi hóa đơn có tối đa một bản ghi thanh toán. `SoTien` phải bằng toàn bộ `TongTien` của hóa đơn; không hỗ trợ thanh toán một phần. Ghi thanh toán và cập nhật trạng thái hóa đơn trong cùng transaction.

## 3. Sơ đồ quan hệ

```mermaid
erDiagram
    TaiKhoan o|--o| SinhVien : tai_khoan
    TaiKhoan o|--o| GiangVien : tai_khoan

    Khoa ||--o{ Nganh : quan_ly
    Khoa ||--o{ GiangVien : quan_ly
    Nganh ||--o{ ChuongTrinhHoc : dao_tao
    ChuongTrinhHoc ||--o{ LopSinhVien : ap_dung
    LopSinhVien ||--o{ SinhVien : bao_gom

    ChuongTrinhHoc ||--o{ HocPhanChuongTrinh : gom
    HocPhan ||--o{ HocPhanChuongTrinh : thuoc
    HocPhan ||--o{ HocPhanTienQuyet : hoc_phan
    HocPhan ||--o{ HocPhanTienQuyet : tien_quyet

    HocPhan ||--o{ LopTinChi : mo_lop
    HocKy ||--o{ LopTinChi : to_chuc
    GiangVien ||--o{ LopTinChi : giang_day
    LopTinChi ||--o{ LichHoc : co_lich
    PhongHoc ||--o{ LichHoc : su_dung

    SinhVien ||--o{ DangKyTinChi : dang_ky
    LopTinChi ||--o{ DangKyTinChi : duoc_dang_ky
    TaiKhoan o|--o{ DangKyTinChi : cap_nhat_diem

    HocKy ||--o{ DonGiaHocPhi : quy_dinh
    SinhVien ||--o{ HoaDonHocPhi : nhan
    HocKy ||--o{ HoaDonHocPhi : phat_hanh
    TaiKhoan ||--o{ HoaDonHocPhi : lap
    HoaDonHocPhi ||--|{ ChiTietHoaDon : bao_gom
    DangKyTinChi ||--o| ChiTietHoaDon : tinh_phi
    HoaDonHocPhi ||--o| ThanhToan : thanh_toan
```

Lưu ý: sơ đồ biểu diễn quan hệ logic; các UNIQUE, CHECK, filtered index và quy tắc nghiệp vụ được đặc tả trong phần chi tiết và phần quy tắc bên dưới.

## 4. Quy tắc nghiệp vụ và ràng buộc toàn vẹn

| Mã | Quy tắc | Cách thực hiện |
|---|---|---|
| DBR01 | Vai trò tài khoản chỉ có ba giá trị hợp lệ | CHECK trên `TaiKhoan.VaiTro` |
| DBR02 | Hồ sơ liên kết phải phù hợp vai trò | CHECK kết hợp NULL/NOT NULL trên cùng bảng |
| DBR03 | Một sinh viên/giảng viên tối đa một tài khoản | Hai filtered unique index trên FK, lọc `IS NOT NULL` |
| DBR04 | Không đăng ký trùng lớp đang hoạt động | Filtered unique index |
| DBR05 | Đăng ký lại sau khi hủy phải tạo bản ghi mới | Tầng nghiệp vụ; giữ bản ghi cũ |
| DBR06 | Không vượt sĩ số khi có đăng ký đồng thời | Transaction SQL Server, khóa/cập nhật có điều kiện |
| DBR07 | Không trùng lịch học của sinh viên | Kiểm tra giao nhau các khoảng lịch trước khi đăng ký |
| DBR08 | Không trùng lịch sử dụng phòng | Kiểm tra lịch phòng khi xếp lịch |
| DBR09 | Sĩ số lớp không vượt sức chứa phòng | Kiểm tra khi xếp lịch |
| DBR10 | Đạt học phần tiên quyết trước khi đăng ký | Kiểm tra kết quả học tập ở tầng nghiệp vụ |
| DBR11 | Điểm tổng kết trong khoảng 0–10 | CHECK trên `DiemTongKet` |
| DBR12 | Mỗi sinh viên tối đa một hóa đơn mỗi học kỳ | UNIQUE `(MaSinhVien, MaHocKy)` |
| DBR13 | Một đăng ký chỉ được tính phí một lần | UNIQUE `MaDangKy` trong `ChiTietHoaDon` |
| DBR14 | Hóa đơn chỉ được thanh toán một lần | UNIQUE `MaHoaDon` trong `ThanhToan` |
| DBR15 | Thanh toán phải bằng toàn bộ hóa đơn | So sánh `SoTien` và `TongTien` trong transaction |
| DBR16 | Tổng hóa đơn bằng tổng chi tiết | Tính/đối chiếu trong transaction |
| DBR17 | Hóa đơn đã phát hành không tự thay đổi | Khóa cập nhật nghiệp vụ; điều chỉnh theo quy trình riêng |
| DBR18 | Hóa đơn do quản trị viên lập | Kiểm tra vai trò của `MaTaiKhoanLap` |

### 4.1. Quy tắc đăng ký và đăng ký lại

1. Sinh viên đăng ký lớp tín chỉ khi lớp mở đăng ký và đáp ứng các điều kiện.
2. Hệ thống kiểm tra tiên quyết, lịch trùng, trạng thái lớp và sĩ số.
3. Nếu đăng ký hợp lệ, tạo bản ghi mới trong `DangKyTinChi`.
4. Khi hủy, cập nhật `TrangThai = 'HUY'`; không xóa bản ghi.
5. Nếu đăng ký lại, tạo một `MaDangKy` mới. Filtered unique index chỉ ngăn trùng đăng ký đang hoạt động.
6. Sĩ số chỉ tính các đăng ký có trạng thái đang hoạt động.

### 4.2. Quy tắc lập hóa đơn và thanh toán

1. Quản trị viên lập tối đa một hóa đơn cho một sinh viên trong một học kỳ.
2. Tại thời điểm lập, hệ thống lấy các đăng ký còn hiệu lực và xác định đơn giá tương ứng.
3. Mỗi học phần được tính thành một dòng trong `ChiTietHoaDon`, lưu số tín chỉ, đơn giá áp dụng và thành tiền.
4. Tổng tiền hóa đơn bằng tổng thành tiền của các dòng chi tiết.
5. Sau khi phát hành, hóa đơn và chi tiết không tự động thay đổi khi sinh viên hủy hoặc thay đổi đăng ký.
6. Nếu cần điều chỉnh sau khi phát hành, quản trị viên thực hiện quy trình điều chỉnh riêng; hóa đơn gốc và chi tiết gốc phải được giữ lại. Thiết kế hiện tại chưa bổ sung bảng điều chỉnh.
7. Mỗi hóa đơn chỉ được thanh toán một lần, toàn bộ số tiền. Ghi thanh toán và cập nhật trạng thái hóa đơn phải nằm trong cùng transaction.

## 5. Quan hệ chính và bội số

| Quan hệ | Bội số | Diễn giải |
|---|---|---|
| Khoa – Nganh | 1 – N | Một khoa quản lý nhiều ngành |
| Nganh – ChuongTrinhHoc | 1 – N | Một ngành có thể có nhiều chương trình |
| ChuongTrinhHoc – LopSinhVien | 1 – N | Một chương trình áp dụng cho nhiều lớp |
| LopSinhVien – SinhVien | 1 – N | Một lớp có nhiều sinh viên |
| ChuongTrinhHoc – HocPhan | N – N | Qua HocPhanChuongTrinh |
| HocPhan – HocPhan | N – N | Qua HocPhanTienQuyet |
| HocPhan – LopTinChi | 1 – N | Một học phần được mở thành nhiều lớp tín chỉ |
| HocKy – LopTinChi | 1 – N | Một học kỳ có nhiều lớp tín chỉ |
| GiangVien – LopTinChi | 1 – N | Một giảng viên có thể dạy nhiều lớp tín chỉ |
| LopTinChi – LichHoc | 1 – N | Một lớp có thể có nhiều buổi lịch |
| PhongHoc – LichHoc | 1 – N | Một phòng được sử dụng ở nhiều lịch khác nhau |
| SinhVien – DangKyTinChi | 1 – N | Sinh viên có nhiều lần đăng ký |
| LopTinChi – DangKyTinChi | 1 – N | Một lớp tín chỉ có nhiều đăng ký |
| DangKyTinChi – ChiTietHoaDon | 1 – 0..1 | Một đăng ký được tính phí tối đa một lần |
| SinhVien – HoaDonHocPhi | 1 – N | Mỗi sinh viên có hóa đơn ở các học kỳ khác nhau |
| HoaDonHocPhi – ChiTietHoaDon | 1 – N | Một hóa đơn gồm các dòng chi tiết |
| HoaDonHocPhi – ThanhToan | 1 – 0..1 | Hóa đơn có tối đa một thanh toán |
| TaiKhoan – SinhVien/GiangVien | 1 – 0..1 theo hồ sơ | Tài khoản cá nhân gắn tối đa một hồ sơ thuộc đúng vai trò |

## 6. Những điểm cần kiểm tra khi triển khai SQL Server

- Filtered unique index phải lọc đúng `TrangThai = 'DANG_KY'`; thống nhất cách viết trạng thái ở mọi tầng.
- Không dùng UNIQUE constraint thông thường trên FK nullable của `TaiKhoan`: SQL Server xem NULL là một giá trị khi kiểm tra tính duy nhất và có thể chỉ cho phép một dòng NULL. Dùng filtered unique index với điều kiện `IS NOT NULL` cho từng FK để cho phép nhiều tài khoản quản trị.
- Khi tạo bảng, cần xử lý thứ tự phụ thuộc khóa ngoại. Có thể tạo `TaiKhoan` sau `SinhVien` và `GiangVien`, hoặc tạo bảng trước rồi bổ sung FK bằng ALTER TABLE.
- Kiểm tra trùng lịch cần xét cả thứ trong tuần, khoảng giờ và khoảng ngày hiệu lực.
- Kiểm tra sức chứa phòng và sĩ số lớp phải thực hiện nhất quán trong nghiệp vụ quản trị.
- Kiểm tra sĩ số khi nhiều sinh viên đăng ký đồng thời phải dùng transaction và chiến lược khóa phù hợp; chỉ đếm số dòng trước khi insert là chưa đủ.
- Không thể dùng CHECK constraint thông thường để so sánh tổng tiền hóa đơn với tổng nhiều dòng chi tiết.
- Ghi thanh toán và đổi trạng thái hóa đơn trong cùng transaction; nếu một thao tác lỗi thì rollback toàn bộ.
- Mật khẩu lưu dưới dạng hash an toàn; không lưu mật khẩu thuần.

## 7. Giới hạn và giả định hiện tại

1. Vai trò được lưu trực tiếp trong `TaiKhoan` vì phạm vi chỉ có ba vai trò cố định; nếu cần quản trị vai trò động, phân quyền chi tiết theo chức năng thì có thể tách lại bảng vai trò.
2. Năm học được lưu trong `HocKy.TenNamHoc`; không quản lý thực thể năm học riêng.
3. Kết quả học tập chỉ lưu điểm tổng kết cuối cùng trong `DangKyTinChi`; không lưu điểm thành phần.
4. Nhóm học phần được lưu trực tiếp tại `HocPhan.NhomHocPhan`; `DonGiaHocPhi.NhomHocPhan` sử dụng cùng mã nhóm để tra cứu đơn giá. Chưa tách bảng danh mục nhóm học phần.
5. Thiết kế chưa có bảng lịch sử nhiều lần chỉnh sửa điểm. Bảng đăng ký lưu tài khoản và thời điểm cập nhật gần nhất.
6. Thiết kế chưa có bảng điều chỉnh/hoàn học phí. Nếu cần nghiệp vụ này ở phiên bản sau, phải bổ sung quy trình và cấu trúc lưu vết, không sửa hoặc xóa hóa đơn gốc.
7. Cần xác nhận chính sách chính thức của nhà trường về tiên quyết, đăng ký học lại, giới hạn tín chỉ, lịch học, thời hạn hủy và cách phân nhóm đơn giá trước khi hoàn thiện dữ liệu mẫu.

## 8. Danh sách kiểm tra trước khi tạo script CSDL

- [ ] Tạo đủ 19 bảng và đúng thứ tự phụ thuộc khóa ngoại.
- [ ] Khai báo PK, FK, UNIQUE, CHECK và DEFAULT theo tài liệu.
- [ ] Tạo filtered unique index cho đăng ký đang hoạt động.
- [ ] Kiểm tra vai trò và hồ sơ tài khoản.
- [ ] Kiểm thử đăng ký, hủy và đăng ký lại.
- [ ] Kiểm thử đăng ký đồng thời không vượt sĩ số.
- [ ] Kiểm thử tiên quyết và trùng lịch.
- [ ] Kiểm thử lập hóa đơn, chi tiết và tổng tiền.
- [ ] Kiểm thử thanh toán một lần, đủ tiền.
- [ ] Kiểm thử hóa đơn không bị tự thay đổi sau khi phát hành.

## 9. Lịch sử thay đổi

- 1.0: Tạo thiết kế ERD 19 bảng theo phương án đã được duyệt; thống nhất tên bảng, thuộc tính, khóa và quy tắc nghiệp vụ chính.
- 1.1: Bổ sung `HocPhan.NhomHocPhan` để xác định nhóm tính học phí; thống nhất mã nhóm với `DonGiaHocPhi.NhomHocPhan`.
- 1.2: Đồng bộ kiểu dữ liệu, độ dài, khả năng NULL và ghi chú ràng buộc trong ERD theo script SQL Server đã triển khai.
