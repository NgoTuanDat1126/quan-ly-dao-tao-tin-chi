# PHỤ LỤC A. TỪ ĐIỂN DỮ LIỆU

**Trạng thái: CHỜ DUYỆT.** Phiên bản nội dung 0.2, ngày 28/12/2026. Phụ lục biên tập từ thiết kế 19 bảng đã duyệt và DDL tại [quan-ly-dao-tao-tin-chi.sql](../../database/quan-ly-dao-tao-tin-chi.sql), blob `90326fbfee2c29394175b4c1eca8778128420169`. Đối chiếu tĩnh với [ERD mục 2](../02-thiet-ke-ERD.md): **19/19 bảng, 116/116 cột có đúng tên và kiểu dữ liệu**. Đã đối chiếu thêm trực tiếp catalog SQL Server trên cả database chính và Benchmark ngày 28/12: 19/19 bảng, 116/116 tên/kiểu cột và 116/116 nullability khớp DDL, không sai lệch. Kiểm tra một số thuộc tính ràng buộc vật lý được nêu ở mục A.20; không truy vấn dữ liệu nghiệp vụ.

- PK: khóa chính; FK: khóa ngoại; UQ: duy nhất; CHECK: điều kiện kiểm tra; DF: mặc định; IDENTITY: tự tăng. NOT NULL/NULL chỉ theo DDL. Các ràng buộc ghép và filtered unique index được ghi ngay dưới bảng, không đánh đồng duy nhất trên tổ hợp với duy nhất từng cột.
- Tất cả 26 FK dùng hành vi mặc định SQL Server NO ACTION khi ON DELETE/UPDATE không được khai báo. Liên kết cha/con cần được bảo toàn theo thiết kế.
- Ví dụ hoàn toàn minh họa, không phải dữ liệu người thật hay một bộ INSERT sẵn chạy; ID cần tồn tại ở bảng cha khi tạo dữ liệu. Giá trị trạng thái không có CHECK là ví dụ sử dụng, không khẳng định danh sách giá trị được DDL giới hạn. Chuỗi băm mật khẩu được lược bỏ, không cung cấp mật khẩu hoặc hash thật.

## A.1. `Khoa` (4 cột)

Danh mục khoa.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaKhoa` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh nội bộ của khoa. | `1` |
| `MaKhoaCode` | `VARCHAR(20)` | NOT NULL; UQ | Mã nghiệp vụ duy nhất của khoa. | `KHOA_MAU` |
| `TenKhoa` | `NVARCHAR(150)` | NOT NULL | Tên khoa. | `Khoa Công nghệ thông tin (mẫu)` |
| `TrangThai` | `NVARCHAR(30)` | NOT NULL | Trạng thái sử dụng của khoa. | `HOAT_DONG` |

**Ràng buộc mức bảng theo DDL:**
- `PK_Khoa`: `PRIMARY KEY (MaKhoa)`.
- `UQ_Khoa_MaKhoaCode`: `UNIQUE (MaKhoaCode)`.

## A.2. `HocKy` (8 cột)

Niên khóa và cửa sổ đăng ký.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaHocKy` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh học kỳ. | `3` |
| `TenNamHoc` | `VARCHAR(9)` | NOT NULL; UQ (ghép) | Tên năm học chứa học kỳ. | `2026-2027` |
| `TenHocKy` | `NVARCHAR(30)` | NOT NULL; UQ (ghép) | Tên hoặc nhãn học kỳ trong năm học. | `Học kỳ 1` |
| `NgayBatDau` | `DATE` | NOT NULL; CHECK CK_HocKy_Ngay | Ngày bắt đầu học kỳ. | `2026-09-01` |
| `NgayKetThuc` | `DATE` | NOT NULL; CHECK CK_HocKy_Ngay | Ngày kết thúc học kỳ. | `2027-01-15` |
| `MoDangKy` | `DATE` | NULL; CHECK CK_HocKy_ThoiGianDangKy | Ngày bắt đầu cho phép đăng ký. | `2026-08-01` |
| `DongDangKy` | `DATE` | NULL; CHECK CK_HocKy_ThoiGianDangKy | Ngày cuối cho phép đăng ký. | `2026-08-25` |
| `HanHuy` | `DATE` | NULL; CHECK CK_HocKy_ThoiGianDangKy | Ngày cuối cho phép hủy đăng ký. | `2026-08-20` |

**Ràng buộc mức bảng theo DDL:**
- `PK_HocKy`: `PRIMARY KEY (MaHocKy)`.
- `UQ_HocKy_NamHoc_HocKy`: `UNIQUE (TenNamHoc, TenHocKy)`.
- `CK_HocKy_Ngay`: `CHECK (NgayBatDau <= NgayKetThuc)`.
- `CK_HocKy_ThoiGianDangKy`: `CHECK ( (MoDangKy IS NULL OR DongDangKy IS NULL OR MoDangKy <= DongDangKy) AND (HanHuy IS NULL OR DongDangKy IS NULL OR HanHuy <= DongDangKy) )`.

## A.3. `PhongHoc` (5 cột)

Danh mục phòng.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaPhong` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh phòng học. | `5` |
| `MaPhongCode` | `VARCHAR(20)` | NOT NULL; UQ | Mã nghiệp vụ duy nhất của phòng. | `P_MAU_01` |
| `TenPhong` | `NVARCHAR(100)` | NOT NULL | Tên hoặc ký hiệu phòng học. | `Phòng thực hành mẫu` |
| `SucChua` | `INT` | NOT NULL; CHECK CK_PhongHoc_SucChua | Sức chứa tối đa của phòng, số người. | `40` |
| `TrangThai` | `NVARCHAR(30)` | NOT NULL | Trạng thái sử dụng phòng. | `HOAT_DONG` |

**Ràng buộc mức bảng theo DDL:**
- `PK_PhongHoc`: `PRIMARY KEY (MaPhong)`.
- `UQ_PhongHoc_MaPhongCode`: `UNIQUE (MaPhongCode)`.
- `CK_PhongHoc_SucChua`: `CHECK (SucChua > 0)`.

## A.4. `HocPhan` (7 cột)

Danh mục học phần.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaHocPhan` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh học phần. | `10` |
| `MaHocPhanCode` | `VARCHAR(20)` | NOT NULL; UQ | Mã học phần dùng trong quản lý đào tạo. | `HP_MAU_01` |
| `TenHocPhan` | `NVARCHAR(150)` | NOT NULL | Tên học phần. | `Cơ sở dữ liệu (mẫu)` |
| `SoTinChi` | `TINYINT` | NOT NULL; CHECK CK_HocPhan_SoTinChi | Số tín chỉ của học phần. | `3` |
| `NhomHocPhan` | `NVARCHAR(100)` | NOT NULL | Nhóm học phần dùng để tra đơn giá theo học kỳ. | `CO_SO_NGANH` |
| `MoTa` | `NVARCHAR(500)` | NULL | Mô tả phạm vi hoặc nội dung học phần. | `Kiến thức cơ bản về CSDL` |
| `TrangThai` | `NVARCHAR(30)` | NOT NULL | Trạng thái sử dụng của học phần. | `HOAT_DONG` |

**Ràng buộc mức bảng theo DDL:**
- `PK_HocPhan`: `PRIMARY KEY (MaHocPhan)`.
- `UQ_HocPhan_MaHocPhanCode`: `UNIQUE (MaHocPhanCode)`.
- `CK_HocPhan_SoTinChi`: `CHECK (SoTinChi > 0)`.

## A.5. `Nganh` (4 cột)

Ngành thuộc khoa.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaNganh` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh ngành. | `2` |
| `MaKhoa` | `INT` | NOT NULL; FK → Khoa.MaKhoa | Khoa quản lý ngành. | `1` |
| `MaNganhCode` | `VARCHAR(20)` | NOT NULL; UQ | Mã nghiệp vụ duy nhất của ngành. | `NG_MAU` |
| `TenNganh` | `NVARCHAR(150)` | NOT NULL | Tên ngành đào tạo. | `Công nghệ thông tin (mẫu)` |

**Ràng buộc mức bảng theo DDL:**
- `PK_Nganh`: `PRIMARY KEY (MaNganh)`.
- `UQ_Nganh_MaNganhCode`: `UNIQUE (MaNganhCode)`.
- `FK_Nganh_Khoa`: `FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa)`.

## A.6. `GiangVien` (7 cột)

Hồ sơ giảng viên.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaGiangVien` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh giảng viên. | `4` |
| `MaKhoa` | `INT` | NOT NULL; FK → Khoa.MaKhoa | Khoa quản lý giảng viên. | `1` |
| `MaGiangVienCode` | `VARCHAR(20)` | NOT NULL; UQ | Mã nghiệp vụ duy nhất của giảng viên. | `GV_MAU_01` |
| `HoTen` | `NVARCHAR(150)` | NOT NULL | Họ tên giảng viên. | `Giảng viên minh họa A` |
| `Email` | `VARCHAR(150)` | NULL | Địa chỉ thư điện tử, nếu có. | `gv_mau@example.invalid` |
| `SoDienThoai` | `VARCHAR(20)` | NULL | Số điện thoại liên hệ, nếu có. | `NULL` |
| `TrangThai` | `NVARCHAR(30)` | NOT NULL | Trạng thái công tác/sử dụng hồ sơ. | `HOAT_DONG` |

**Ràng buộc mức bảng theo DDL:**
- `PK_GiangVien`: `PRIMARY KEY (MaGiangVien)`.
- `UQ_GiangVien_MaGiangVienCode`: `UNIQUE (MaGiangVienCode)`.
- `FK_GiangVien_Khoa`: `FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa)`.

## A.7. `ChuongTrinhHoc` (5 cột)

Chương trình đào tạo.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaChuongTrinh` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh chương trình đào tạo. | `6` |
| `MaNganh` | `INT` | NOT NULL; FK → Nganh.MaNganh | Ngành đào tạo của chương trình. | `2` |
| `TenChuongTrinh` | `NVARCHAR(150)` | NOT NULL | Tên chương trình đào tạo. | `Chương trình CNTT mẫu` |
| `KhoaApDung` | `NVARCHAR(30)` | NOT NULL | Khóa tuyển sinh áp dụng chương trình. | `K75` |
| `TrangThai` | `NVARCHAR(30)` | NOT NULL | Trạng thái áp dụng chương trình. | `HOAT_DONG` |

**Ràng buộc mức bảng theo DDL:**
- `PK_ChuongTrinhHoc`: `PRIMARY KEY (MaChuongTrinh)`.
- `FK_ChuongTrinhHoc_Nganh`: `FOREIGN KEY (MaNganh) REFERENCES Nganh(MaNganh)`.

## A.8. `LopSinhVien` (5 cột)

Lớp hành chính.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaLop` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh lớp sinh viên (lớp hành chính). | `7` |
| `MaChuongTrinh` | `INT` | NOT NULL; FK → ChuongTrinhHoc.MaChuongTrinh | Chương trình đào tạo áp dụng cho lớp. | `6` |
| `MaLopCode` | `VARCHAR(20)` | NOT NULL; UQ | Mã nghiệp vụ duy nhất của lớp sinh viên. | `LOP_MAU_01` |
| `TenLop` | `NVARCHAR(100)` | NOT NULL | Tên lớp hành chính. | `Lớp CNTT mẫu A` |
| `KhoaHoc` | `NVARCHAR(30)` | NOT NULL | Khóa học hoặc niên khóa của lớp. | `K75` |

**Ràng buộc mức bảng theo DDL:**
- `PK_LopSinhVien`: `PRIMARY KEY (MaLop)`.
- `UQ_LopSinhVien_MaLopCode`: `UNIQUE (MaLopCode)`.
- `FK_LopSinhVien_ChuongTrinhHoc`: `FOREIGN KEY (MaChuongTrinh) REFERENCES ChuongTrinhHoc(MaChuongTrinh)`.

## A.9. `SinhVien` (10 cột)

Hồ sơ sinh viên.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaSinhVien` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh sinh viên. | `12` |
| `MaLop` | `INT` | NOT NULL; FK → LopSinhVien.MaLop | Lớp hành chính của sinh viên. | `7` |
| `MaSinhVienCode` | `VARCHAR(20)` | NOT NULL; UQ | Mã sinh viên nghiệp vụ duy nhất. | `SV_MAU_01` |
| `HoTen` | `NVARCHAR(150)` | NOT NULL | Họ tên sinh viên. | `Sinh viên minh họa A` |
| `NgaySinh` | `DATE` | NULL | Ngày sinh, nếu có. | `2006-01-01` |
| `GioiTinh` | `NVARCHAR(10)` | NULL | Giới tính, nếu có. | `NULL` |
| `Email` | `VARCHAR(150)` | NULL | Địa chỉ thư điện tử, nếu có. | `sv_mau@example.invalid` |
| `SoDienThoai` | `VARCHAR(20)` | NULL | Số điện thoại liên hệ, nếu có. | `NULL` |
| `DiaChi` | `NVARCHAR(300)` | NULL | Địa chỉ liên hệ, nếu có. | `NULL` |
| `TrangThai` | `NVARCHAR(30)` | NOT NULL | Trạng thái học tập/sử dụng hồ sơ. | `HOAT_DONG` |

**Ràng buộc mức bảng theo DDL:**
- `PK_SinhVien`: `PRIMARY KEY (MaSinhVien)`.
- `UQ_SinhVien_MaSinhVienCode`: `UNIQUE (MaSinhVienCode)`.
- `FK_SinhVien_LopSinhVien`: `FOREIGN KEY (MaLop) REFERENCES LopSinhVien(MaLop)`.

## A.10. `TaiKhoan` (8 cột)

Tài khoản và vai trò nghiệp vụ.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaTaiKhoan` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh tài khoản. | `15` |
| `MaSinhVien` | `INT` | NULL; FK → SinhVien.MaSinhVien; CHECK CK_TaiKhoan_VaiTro; UQ có điều kiện | Hồ sơ sinh viên liên kết nếu vai trò sinh viên. | `12` |
| `MaGiangVien` | `INT` | NULL; FK → GiangVien.MaGiangVien; CHECK CK_TaiKhoan_VaiTro; UQ có điều kiện | Hồ sơ giảng viên liên kết nếu vai trò giảng viên. | `NULL` |
| `TenDangNhap` | `VARCHAR(50)` | NOT NULL; UQ | Tên đăng nhập duy nhất. | `sv_mau_01` |
| `MatKhauHash` | `VARCHAR(255)` | NOT NULL | Chuỗi băm mật khẩu do ứng dụng tạo; không lưu mật khẩu gốc. | `[BCrypt hash mẫu đã lược bỏ]` |
| `VaiTro` | `VARCHAR(20)` | NOT NULL; CHECK CK_TaiKhoan_VaiTro | Vai trò ứng dụng của tài khoản. | `SINH_VIEN` |
| `TrangThai` | `NVARCHAR(30)` | NOT NULL | Trạng thái tài khoản. | `HOAT_DONG` |
| `NgayTao` | `DATETIME2` | NOT NULL; DF: SYSDATETIME() | Thời điểm tạo tài khoản. | `2026-08-01 08:00:00` |

**Ràng buộc mức bảng theo DDL:**
- `PK_TaiKhoan`: `PRIMARY KEY (MaTaiKhoan)`.
- `UQ_TaiKhoan_TenDangNhap`: `UNIQUE (TenDangNhap)`.
- `FK_TaiKhoan_SinhVien`: `FOREIGN KEY (MaSinhVien) REFERENCES SinhVien(MaSinhVien)`.
- `FK_TaiKhoan_GiangVien`: `FOREIGN KEY (MaGiangVien) REFERENCES GiangVien(MaGiangVien)`.
- `CK_TaiKhoan_VaiTro`: `CHECK ( (VaiTro = 'QUAN_TRI' AND MaSinhVien IS NULL AND MaGiangVien IS NULL) OR (VaiTro = 'SINH_VIEN' AND MaSinhVien IS NOT NULL AND MaGiangVien IS NULL) OR (VaiTro = 'GIANG_VIEN' AND MaSinhVien IS NULL AND MaGiangVien IS NOT NULL) )`.
- `UX_TaiKhoan_MaSinhVien`: UNIQUE INDEX (MaSinhVien), điều kiện `MaSinhVien IS NOT NULL`.
- `UX_TaiKhoan_MaGiangVien`: UNIQUE INDEX (MaGiangVien), điều kiện `MaGiangVien IS NOT NULL`.

## A.11. `HocPhanTienQuyet` (2 cột)

Quan hệ tiên quyết giữa học phần.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaHocPhan` | `INT` | NOT NULL; PK (ghép); FK → HocPhan.MaHocPhan; CHECK CK_HocPhanTienQuyet_KhacNhau | Học phần yêu cầu điều kiện tiên quyết. | `10` |
| `MaHocPhanTienQuyet` | `INT` | NOT NULL; PK (ghép); FK → HocPhan.MaHocPhan; CHECK CK_HocPhanTienQuyet_KhacNhau | Học phần phải đạt trước khi đăng ký học phần yêu cầu. | `9` |

**Ràng buộc mức bảng theo DDL:**
- `PK_HocPhanTienQuyet`: `PRIMARY KEY (MaHocPhan, MaHocPhanTienQuyet)`.
- `FK_HocPhanTienQuyet_HocPhan`: `FOREIGN KEY (MaHocPhan) REFERENCES HocPhan(MaHocPhan)`.
- `FK_HocPhanTienQuyet_HocPhanTienQuyet`: `FOREIGN KEY (MaHocPhanTienQuyet) REFERENCES HocPhan(MaHocPhan)`.
- `CK_HocPhanTienQuyet_KhacNhau`: `CHECK (MaHocPhan <> MaHocPhanTienQuyet)`.
- CHECK ngăn tự làm tiên quyết; chưa có ràng buộc DDL ngăn chu trình nhiều cấp. Procedure đăng ký kiểm tra các tiên quyết trực tiếp theo BR06.

## A.12. `HocPhanChuongTrinh` (4 cột)

Bảng kết hợp chương trình–học phần.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaChuongTrinh` | `INT` | NOT NULL; PK (ghép); FK → ChuongTrinhHoc.MaChuongTrinh | Chương trình đào tạo chứa học phần. | `6` |
| `MaHocPhan` | `INT` | NOT NULL; PK (ghép); FK → HocPhan.MaHocPhan | Học phần thuộc chương trình. | `10` |
| `LoaiHocPhan` | `VARCHAR(20)` | NOT NULL; CHECK CK_HocPhanChuongTrinh_Loai | Phân loại học phần bắt buộc hoặc tự chọn. | `BAT_BUOC` |
| `HocKyDuKien` | `TINYINT` | NOT NULL; CHECK CK_HocPhanChuongTrinh_HocKy | Học kỳ dự kiến học học phần trong chương trình. | `3` |

**Ràng buộc mức bảng theo DDL:**
- `PK_HocPhanChuongTrinh`: `PRIMARY KEY (MaChuongTrinh, MaHocPhan)`.
- `FK_HocPhanChuongTrinh_ChuongTrinhHoc`: `FOREIGN KEY (MaChuongTrinh) REFERENCES ChuongTrinhHoc(MaChuongTrinh)`.
- `FK_HocPhanChuongTrinh_HocPhan`: `FOREIGN KEY (MaHocPhan) REFERENCES HocPhan(MaHocPhan)`.
- `CK_HocPhanChuongTrinh_Loai`: `CHECK (LoaiHocPhan IN ('BAT_BUOC', 'TU_CHON'))`.
- `CK_HocPhanChuongTrinh_HocKy`: `CHECK (HocKyDuKien > 0)`.

## A.13. `LopTinChi` (7 cột)

Lớp mở theo học phần và học kỳ.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaLopTinChi` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh lớp tín chỉ. | `20` |
| `MaHocPhan` | `INT` | NOT NULL; UQ (ghép); FK → HocPhan.MaHocPhan | Học phần được tổ chức giảng dạy. | `10` |
| `MaHocKy` | `INT` | NOT NULL; UQ (ghép); FK → HocKy.MaHocKy | Học kỳ mở lớp. | `3` |
| `MaGiangVien` | `INT` | NOT NULL; FK → GiangVien.MaGiangVien | Giảng viên phụ trách lớp. | `4` |
| `MaNhom` | `VARCHAR(20)` | NOT NULL; UQ (ghép) | Mã nhóm lớp trong tổ hợp học phần và học kỳ. | `N01` |
| `SiSoToiDa` | `INT` | NOT NULL; CHECK CK_LopTinChi_SiSo | Số sinh viên đăng ký tối đa. | `35` |
| `TrangThai` | `NVARCHAR(30)` | NOT NULL | Trạng thái lớp tín chỉ. | `MO_DANG_KY` |

**Ràng buộc mức bảng theo DDL:**
- `PK_LopTinChi`: `PRIMARY KEY (MaLopTinChi)`.
- `UQ_LopTinChi_HocPhan_HocKy_Nhom`: `UNIQUE (MaHocPhan, MaHocKy, MaNhom)`.
- `FK_LopTinChi_HocPhan`: `FOREIGN KEY (MaHocPhan) REFERENCES HocPhan(MaHocPhan)`.
- `FK_LopTinChi_HocKy`: `FOREIGN KEY (MaHocKy) REFERENCES HocKy(MaHocKy)`.
- `FK_LopTinChi_GiangVien`: `FOREIGN KEY (MaGiangVien) REFERENCES GiangVien(MaGiangVien)`.
- `CK_LopTinChi_SiSo`: `CHECK (SiSoToiDa > 0)`.

## A.14. `LichHoc` (8 cột)

Lịch học theo ngày và giờ.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaLichHoc` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh một buổi/khung lịch lặp của lớp. | `25` |
| `MaLopTinChi` | `INT` | NOT NULL; FK → LopTinChi.MaLopTinChi | Lớp tín chỉ được xếp lịch. | `20` |
| `MaPhong` | `INT` | NOT NULL; FK → PhongHoc.MaPhong | Phòng học dùng cho lịch này. | `5` |
| `Thu` | `TINYINT` | NOT NULL; CHECK CK_LichHoc_Thu | Thứ học theo quy ước 2–8. | `2` |
| `GioBatDau` | `TIME(0)` | NOT NULL; CHECK CK_LichHoc_Gio | Giờ bắt đầu buổi học. | `08:00:00` |
| `GioKetThuc` | `TIME(0)` | NOT NULL; CHECK CK_LichHoc_Gio | Giờ kết thúc buổi học. | `10:00:00` |
| `NgayBatDau` | `DATE` | NOT NULL; CHECK CK_LichHoc_Ngay | Ngày đầu áp dụng khung lịch. | `2026-09-01` |
| `NgayKetThuc` | `DATE` | NOT NULL; CHECK CK_LichHoc_Ngay | Ngày cuối áp dụng khung lịch. | `2026-12-15` |

**Ràng buộc mức bảng theo DDL:**
- `PK_LichHoc`: `PRIMARY KEY (MaLichHoc)`.
- `FK_LichHoc_LopTinChi`: `FOREIGN KEY (MaLopTinChi) REFERENCES LopTinChi(MaLopTinChi)`.
- `FK_LichHoc_PhongHoc`: `FOREIGN KEY (MaPhong) REFERENCES PhongHoc(MaPhong)`.
- `CK_LichHoc_Thu`: `CHECK (Thu BETWEEN 2 AND 8)`.
- `CK_LichHoc_Gio`: `CHECK (GioBatDau < GioKetThuc)`.
- `CK_LichHoc_Ngay`: `CHECK (NgayBatDau <= NgayKetThuc)`.

## A.15. `DangKyTinChi` (8 cột)

Đăng ký, hủy và điểm.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaDangKy` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh bản ghi đăng ký. | `30` |
| `MaSinhVien` | `INT` | NOT NULL; FK → SinhVien.MaSinhVien; UQ có điều kiện | Sinh viên thực hiện đăng ký. | `12` |
| `MaLopTinChi` | `INT` | NOT NULL; FK → LopTinChi.MaLopTinChi; UQ có điều kiện | Lớp tín chỉ được đăng ký. | `20` |
| `NgayDangKy` | `DATETIME2` | NOT NULL; DF: SYSDATETIME() | Thời điểm ghi nhận đăng ký. | `2026-08-10 09:00:00` |
| `TrangThai` | `VARCHAR(20)` | NOT NULL; CHECK CK_DangKyTinChi_TrangThai; Điều kiện của UQ lọc | Trạng thái đăng ký; hủy không xóa lịch sử. | `DANG_KY` |
| `DiemTongKet` | `DECIMAL(4,2)` | NULL; CHECK CK_DangKyTinChi_Diem | Điểm tổng kết thang 0–10, chưa có điểm thì NULL. | `8.50` |
| `NgayCapNhatDiem` | `DATETIME2` | NULL | Thời điểm cập nhật điểm, nếu có. | `2026-12-20 14:00:00` |
| `MaTaiKhoanCapNhat` | `INT` | NULL; FK → TaiKhoan.MaTaiKhoan | Tài khoản ghi nhận/cập nhật điểm, nếu có. | `16` |

**Ràng buộc mức bảng theo DDL:**
- `PK_DangKyTinChi`: `PRIMARY KEY (MaDangKy)`.
- `FK_DangKyTinChi_SinhVien`: `FOREIGN KEY (MaSinhVien) REFERENCES SinhVien(MaSinhVien)`.
- `FK_DangKyTinChi_LopTinChi`: `FOREIGN KEY (MaLopTinChi) REFERENCES LopTinChi(MaLopTinChi)`.
- `FK_DangKyTinChi_TaiKhoan`: `FOREIGN KEY (MaTaiKhoanCapNhat) REFERENCES TaiKhoan(MaTaiKhoan)`.
- `CK_DangKyTinChi_TrangThai`: `CHECK (TrangThai IN ('DANG_KY', 'HUY'))`.
- `CK_DangKyTinChi_Diem`: `CHECK (DiemTongKet IS NULL OR DiemTongKet BETWEEN 0 AND 10)`.
- `UX_DangKyTinChi_SinhVien_LopTinChi_DangKy`: UNIQUE INDEX (MaSinhVien, MaLopTinChi), điều kiện `TrangThai = 'DANG_KY'`.

## A.16. `DonGiaHocPhi` (4 cột)

Mức thu trên tín chỉ theo học kỳ/nhóm.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaDonGia` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh bản ghi đơn giá. | `40` |
| `MaHocKy` | `INT` | NOT NULL; UQ (ghép); FK → HocKy.MaHocKy | Học kỳ áp dụng mức thu. | `3` |
| `NhomHocPhan` | `NVARCHAR(100)` | NOT NULL; UQ (ghép) | Nhóm học phần được áp dụng mức thu. | `CO_SO_NGANH` |
| `DonGia` | `DECIMAL(10,2)` | NOT NULL; CHECK CK_DonGiaHocPhi_DonGia | Số tiền VND cho một tín chỉ thuộc nhóm. | `200000.00` |

**Ràng buộc mức bảng theo DDL:**
- `PK_DonGiaHocPhi`: `PRIMARY KEY (MaDonGia)`.
- `UQ_DonGiaHocPhi_HocKy_Nhom`: `UNIQUE (MaHocKy, NhomHocPhan)`.
- `FK_DonGiaHocPhi_HocKy`: `FOREIGN KEY (MaHocKy) REFERENCES HocKy(MaHocKy)`.
- `CK_DonGiaHocPhi_DonGia`: `CHECK (DonGia >= 0)`.

## A.17. `HoaDonHocPhi` (8 cột)

Chứng từ học phí.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaHoaDon` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh hóa đơn học phí. | `50` |
| `MaSinhVien` | `INT` | NOT NULL; UQ (ghép); FK → SinhVien.MaSinhVien | Sinh viên có nghĩa vụ thanh toán. | `12` |
| `MaHocKy` | `INT` | NOT NULL; UQ (ghép); FK → HocKy.MaHocKy | Học kỳ tính học phí. | `3` |
| `MaTaiKhoanLap` | `INT` | NOT NULL; FK → TaiKhoan.MaTaiKhoan | Tài khoản lập hóa đơn. | `17` |
| `NgayLap` | `DATETIME2` | NOT NULL; DF: SYSDATETIME(); CHECK CK_HoaDonHocPhi_HanThanhToan | Thời điểm phát hành hóa đơn. | `2026-08-26 08:00:00` |
| `HanThanhToan` | `DATE` | NULL; CHECK CK_HoaDonHocPhi_HanThanhToan | Ngày hạn thanh toán, nếu có. | `2026-09-15` |
| `TongTien` | `DECIMAL(12,2)` | NOT NULL; CHECK CK_HoaDonHocPhi_TongTien | Tổng tiền hóa đơn tính từ các dòng chi tiết, đơn vị VND. | `600000.00` |
| `TrangThai` | `NVARCHAR(30)` | NOT NULL | Trạng thái thanh toán hóa đơn. | `DA_THANH_TOAN` |

**Ràng buộc mức bảng theo DDL:**
- `PK_HoaDonHocPhi`: `PRIMARY KEY (MaHoaDon)`.
- `UQ_HoaDonHocPhi_SinhVien_HocKy`: `UNIQUE (MaSinhVien, MaHocKy)`.
- `FK_HoaDonHocPhi_SinhVien`: `FOREIGN KEY (MaSinhVien) REFERENCES SinhVien(MaSinhVien)`.
- `FK_HoaDonHocPhi_HocKy`: `FOREIGN KEY (MaHocKy) REFERENCES HocKy(MaHocKy)`.
- `FK_HoaDonHocPhi_TaiKhoan`: `FOREIGN KEY (MaTaiKhoanLap) REFERENCES TaiKhoan(MaTaiKhoan)`.
- `CK_HoaDonHocPhi_TongTien`: `CHECK (TongTien >= 0)`.
- `CK_HoaDonHocPhi_HanThanhToan`: `CHECK ( HanThanhToan IS NULL OR HanThanhToan >= CAST(NgayLap AS DATE) )`.
- Tổng hóa đơn khớp chi tiết và việc lập hóa đơn đúng nghiệp vụ cần procedure/trigger; CHECK chỉ ràng buộc trong một dòng.

## A.18. `ChiTietHoaDon` (6 cột)

Dòng học phí snapshot.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaChiTiet` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh dòng chi tiết hóa đơn. | `60` |
| `MaHoaDon` | `INT` | NOT NULL; FK → HoaDonHocPhi.MaHoaDon | Hóa đơn chứa dòng chi tiết này. | `50` |
| `MaDangKy` | `INT` | NOT NULL; UQ; FK → DangKyTinChi.MaDangKy | Đăng ký tín chỉ được tính phí, tối đa một lần. | `30` |
| `SoTinChiTinhPhi` | `TINYINT` | NOT NULL; CHECK CK_ChiTietHoaDon_SoTinChi; CHECK CK_ChiTietHoaDon_ThanhTien | Số tín chỉ tính phí được chụp tại thời điểm lập. | `3` |
| `DonGiaApDung` | `DECIMAL(10,2)` | NOT NULL; CHECK CK_ChiTietHoaDon_DonGia; CHECK CK_ChiTietHoaDon_ThanhTien | Đơn giá mỗi tín chỉ tại thời điểm lập hóa đơn, VND. | `200000.00` |
| `ThanhTien` | `DECIMAL(12,2)` | NOT NULL; CHECK CK_ChiTietHoaDon_ThanhTien | Thành tiền của dòng, bằng tín chỉ tính phí nhân đơn giá, VND. | `600000.00` |

**Ràng buộc mức bảng theo DDL:**
- `PK_ChiTietHoaDon`: `PRIMARY KEY (MaChiTiet)`.
- `UQ_ChiTietHoaDon_MaDangKy`: `UNIQUE (MaDangKy)`.
- `FK_ChiTietHoaDon_HoaDonHocPhi`: `FOREIGN KEY (MaHoaDon) REFERENCES HoaDonHocPhi(MaHoaDon)`.
- `FK_ChiTietHoaDon_DangKyTinChi`: `FOREIGN KEY (MaDangKy) REFERENCES DangKyTinChi(MaDangKy)`.
- `CK_ChiTietHoaDon_SoTinChi`: `CHECK (SoTinChiTinhPhi > 0)`.
- `CK_ChiTietHoaDon_DonGia`: `CHECK (DonGiaApDung >= 0)`.
- `CK_ChiTietHoaDon_ThanhTien`: `CHECK (ThanhTien = SoTinChiTinhPhi * DonGiaApDung)`.
- Số tín chỉ và đơn giá là snapshot, không phải giá hiện tại; tính nhất quán liên bảng được kiểm tra bằng trigger/procedure.

## A.19. `ThanhToan` (6 cột)

Giao dịch thanh toán một lần.

| Cột | Kiểu dữ liệu | Ràng buộc | Ý nghĩa | Ví dụ giả lập |
|---|---|---|---|---|
| `MaThanhToan` | `INT` | NOT NULL; IDENTITY(1,1); PK | Khóa định danh giao dịch thanh toán. | `70` |
| `MaHoaDon` | `INT` | NOT NULL; UQ; FK → HoaDonHocPhi.MaHoaDon | Hóa đơn được thanh toán, tối đa một giao dịch. | `50` |
| `NgayThanhToan` | `DATETIME2` | NOT NULL; DF: SYSDATETIME() | Thời điểm ghi nhận thanh toán. | `2026-09-10 10:00:00` |
| `SoTien` | `DECIMAL(12,2)` | NOT NULL; CHECK CK_ThanhToan_SoTien | Số tiền thanh toán, VND; quy tắc nghiệp vụ yêu cầu bằng tổng hóa đơn. | `600000.00` |
| `PhuongThuc` | `NVARCHAR(50)` | NOT NULL | Phương thức thanh toán được ghi nhận. | `TIEN_MAT` |
| `GhiChu` | `NVARCHAR(300)` | NULL | Ghi chú giao dịch, nếu có. | `Giao dịch mô phỏng` |

**Ràng buộc mức bảng theo DDL:**
- `PK_ThanhToan`: `PRIMARY KEY (MaThanhToan)`.
- `UQ_ThanhToan_MaHoaDon`: `UNIQUE (MaHoaDon)`.
- `FK_ThanhToan_HoaDonHocPhi`: `FOREIGN KEY (MaHoaDon) REFERENCES HoaDonHocPhi(MaHoaDon)`.
- `CK_ThanhToan_SoTien`: `CHECK (SoTien > 0)`.
- UNIQUE trên MaHoaDon đảm bảo tối đa một giao dịch; thanh toán đúng toàn bộ tổng tiền và không sửa/xóa giao dịch là quy tắc procedure/trigger.

## A.20. Kết quả đối chiếu

| Hạng mục | Kết quả |
|---|---:|
| Bảng | 19/19 |
| Tên và kiểu dữ liệu cột | 116/116 |
| Nullability | 116/116 (18 cột NULL) |
| IDENTITY(1,1) | 17/17 |
| DEFAULT SYSDATETIME() | 4/4 |
| PK | 19/19 |
| UNIQUE | 14/14 |
| CHECK | 21/21 |
| FK | 26/26 |
| Filtered unique index | 3/3 |

Cả hai database đều ONLINE; 26 FK đều NO ACTION cho DELETE/UPDATE, enabled và trusted; 21 CHECK đều enabled và trusted. Index hỗ trợ 19 PK, 14 UQ đang bật; ba filtered unique index khớp tên, cột khóa, thứ tự và điều kiện lọc. Đã chuẩn hóa NVARCHAR (độ dài byte/2), DATETIME2(7), DECIMAL(p,s), TIME(0) và ngoặc biểu thức mặc định khi đối chiếu. Đây là kiểm tra catalog về các thuộc tính nêu trên, không phải kiểm thử hành vi của mọi constraint.

Bản phụ lục không thay đổi lược đồ, không thêm bảng và không đặt chính sách nghiệp vụ mới. Trước khi tích hợp vào Word/PDF, nhóm rà soát lại nghĩa và ví dụ, giữ bản này đồng bộ nếu lược đồ thay đổi.
