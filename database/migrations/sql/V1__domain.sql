IF DB_NAME() NOT LIKE N'QLTTC[_]QA[_]Migrate[_]%' THROW 53000,'QA database only',1;
GO
CREATE TABLE dbo.Khoa
(
    MaKhoa INT IDENTITY(1,1) NOT NULL,
    MaKhoaCode VARCHAR(20) NOT NULL,
    TenKhoa NVARCHAR(150) NOT NULL,
    TrangThai NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_Khoa PRIMARY KEY (MaKhoa),
    CONSTRAINT UQ_Khoa_MaKhoaCode UNIQUE (MaKhoaCode)
);
GO

/* 2. HOC KY */
CREATE TABLE dbo.HocKy
(
    MaHocKy INT IDENTITY(1,1) NOT NULL,
    TenNamHoc VARCHAR(9) NOT NULL,
    TenHocKy NVARCHAR(30) NOT NULL,
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NOT NULL,
    MoDangKy DATE NULL,
    DongDangKy DATE NULL,
    HanHuy DATE NULL,
    CONSTRAINT PK_HocKy PRIMARY KEY (MaHocKy),
    CONSTRAINT UQ_HocKy_NamHoc_HocKy UNIQUE (TenNamHoc, TenHocKy),
    CONSTRAINT CK_HocKy_Ngay CHECK (NgayBatDau <= NgayKetThuc),
    CONSTRAINT CK_HocKy_ThoiGianDangKy CHECK (
        (MoDangKy IS NULL OR DongDangKy IS NULL OR MoDangKy <= DongDangKy)
        AND (HanHuy IS NULL OR DongDangKy IS NULL OR HanHuy <= DongDangKy)
    )
);
GO

/* 3. PHONG HOC */
CREATE TABLE dbo.PhongHoc
(
    MaPhong INT IDENTITY(1,1) NOT NULL,
    MaPhongCode VARCHAR(20) NOT NULL,
    TenPhong NVARCHAR(100) NOT NULL,
    SucChua INT NOT NULL,
    TrangThai NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_PhongHoc PRIMARY KEY (MaPhong),
    CONSTRAINT UQ_PhongHoc_MaPhongCode UNIQUE (MaPhongCode),
    CONSTRAINT CK_PhongHoc_SucChua CHECK (SucChua > 0)
);
GO

/* 4. HOC PHAN */
CREATE TABLE dbo.HocPhan
(
    MaHocPhan INT IDENTITY(1,1) NOT NULL,
    MaHocPhanCode VARCHAR(20) NOT NULL,
    TenHocPhan NVARCHAR(150) NOT NULL,
    SoTinChi TINYINT NOT NULL,
    NhomHocPhan NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(500) NULL,
    TrangThai NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_HocPhan PRIMARY KEY (MaHocPhan),
    CONSTRAINT UQ_HocPhan_MaHocPhanCode UNIQUE (MaHocPhanCode),
    CONSTRAINT CK_HocPhan_SoTinChi CHECK (SoTinChi > 0)
);
GO

/* 5. NGANH */
CREATE TABLE dbo.Nganh
(
    MaNganh INT IDENTITY(1,1) NOT NULL,
    MaKhoa INT NOT NULL,
    MaNganhCode VARCHAR(20) NOT NULL,
    TenNganh NVARCHAR(150) NOT NULL,
    CONSTRAINT PK_Nganh PRIMARY KEY (MaNganh),
    CONSTRAINT UQ_Nganh_MaNganhCode UNIQUE (MaNganhCode),
    CONSTRAINT FK_Nganh_Khoa FOREIGN KEY (MaKhoa) REFERENCES dbo.Khoa(MaKhoa)
);
GO

/* 6. GIANG VIEN */
CREATE TABLE dbo.GiangVien
(
    MaGiangVien INT IDENTITY(1,1) NOT NULL,
    MaKhoa INT NOT NULL,
    MaGiangVienCode VARCHAR(20) NOT NULL,
    HoTen NVARCHAR(150) NOT NULL,
    Email VARCHAR(150) NULL,
    SoDienThoai VARCHAR(20) NULL,
    TrangThai NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_GiangVien PRIMARY KEY (MaGiangVien),
    CONSTRAINT UQ_GiangVien_MaGiangVienCode UNIQUE (MaGiangVienCode),
    CONSTRAINT FK_GiangVien_Khoa FOREIGN KEY (MaKhoa) REFERENCES dbo.Khoa(MaKhoa)
);
GO

/* 7. CHUONG TRINH HOC */
CREATE TABLE dbo.ChuongTrinhHoc
(
    MaChuongTrinh INT IDENTITY(1,1) NOT NULL,
    MaNganh INT NOT NULL,
    TenChuongTrinh NVARCHAR(150) NOT NULL,
    KhoaApDung NVARCHAR(30) NOT NULL,
    TrangThai NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_ChuongTrinhHoc PRIMARY KEY (MaChuongTrinh),
    CONSTRAINT FK_ChuongTrinhHoc_Nganh FOREIGN KEY (MaNganh) REFERENCES dbo.Nganh(MaNganh)
);
GO

/* 8. LOP SINH VIEN */
CREATE TABLE dbo.LopSinhVien
(
    MaLop INT IDENTITY(1,1) NOT NULL,
    MaChuongTrinh INT NOT NULL,
    MaLopCode VARCHAR(20) NOT NULL,
    TenLop NVARCHAR(100) NOT NULL,
    KhoaHoc NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_LopSinhVien PRIMARY KEY (MaLop),
    CONSTRAINT UQ_LopSinhVien_MaLopCode UNIQUE (MaLopCode),
    CONSTRAINT FK_LopSinhVien_ChuongTrinhHoc FOREIGN KEY (MaChuongTrinh)
        REFERENCES dbo.ChuongTrinhHoc(MaChuongTrinh)
);
GO

/* 9. SINH VIEN */
CREATE TABLE dbo.SinhVien
(
    MaSinhVien INT IDENTITY(1,1) NOT NULL,
    MaLop INT NOT NULL,
    MaSinhVienCode VARCHAR(20) NOT NULL,
    HoTen NVARCHAR(150) NOT NULL,
    NgaySinh DATE NULL,
    GioiTinh NVARCHAR(10) NULL,
    Email VARCHAR(150) NULL,
    SoDienThoai VARCHAR(20) NULL,
    DiaChi NVARCHAR(300) NULL,
    TrangThai NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_SinhVien PRIMARY KEY (MaSinhVien),
    CONSTRAINT UQ_SinhVien_MaSinhVienCode UNIQUE (MaSinhVienCode),
    CONSTRAINT FK_SinhVien_LopSinhVien FOREIGN KEY (MaLop) REFERENCES dbo.LopSinhVien(MaLop)
);
GO

/* 10. TAI KHOAN */
CREATE TABLE dbo.TaiKhoan
(
    MaTaiKhoan INT IDENTITY(1,1) NOT NULL,
    MaSinhVien INT NULL,
    MaGiangVien INT NULL,
    TenDangNhap VARCHAR(50) NOT NULL,
    MatKhauHash VARCHAR(255) NOT NULL,
    VaiTro VARCHAR(20) NOT NULL,
    TrangThai NVARCHAR(30) NOT NULL,
    NgayTao DATETIME2 NOT NULL CONSTRAINT DF_TaiKhoan_NgayTao DEFAULT SYSDATETIME(),
    CONSTRAINT PK_TaiKhoan PRIMARY KEY (MaTaiKhoan),
    CONSTRAINT UQ_TaiKhoan_TenDangNhap UNIQUE (TenDangNhap),
    CONSTRAINT FK_TaiKhoan_SinhVien FOREIGN KEY (MaSinhVien) REFERENCES dbo.SinhVien(MaSinhVien),
    CONSTRAINT FK_TaiKhoan_GiangVien FOREIGN KEY (MaGiangVien) REFERENCES dbo.GiangVien(MaGiangVien),
    CONSTRAINT CK_TaiKhoan_VaiTro CHECK (
        (VaiTro = 'QUAN_TRI' AND MaSinhVien IS NULL AND MaGiangVien IS NULL)
        OR (VaiTro = 'SINH_VIEN' AND MaSinhVien IS NOT NULL AND MaGiangVien IS NULL)
        OR (VaiTro = 'GIANG_VIEN' AND MaSinhVien IS NULL AND MaGiangVien IS NOT NULL)
    )
);
GO

/* 11. HOC PHAN TIEN QUYET */
CREATE TABLE dbo.HocPhanTienQuyet
(
    MaHocPhan INT NOT NULL,
    MaHocPhanTienQuyet INT NOT NULL,
    CONSTRAINT PK_HocPhanTienQuyet PRIMARY KEY (MaHocPhan, MaHocPhanTienQuyet),
    CONSTRAINT FK_HocPhanTienQuyet_HocPhan FOREIGN KEY (MaHocPhan) REFERENCES dbo.HocPhan(MaHocPhan),
    CONSTRAINT FK_HocPhanTienQuyet_HocPhanTienQuyet FOREIGN KEY (MaHocPhanTienQuyet) REFERENCES dbo.HocPhan(MaHocPhan),
    CONSTRAINT CK_HocPhanTienQuyet_KhacNhau CHECK (MaHocPhan <> MaHocPhanTienQuyet)
);
GO

/* 12. HOC PHAN CHUONG TRINH */
CREATE TABLE dbo.HocPhanChuongTrinh
(
    MaChuongTrinh INT NOT NULL,
    MaHocPhan INT NOT NULL,
    LoaiHocPhan VARCHAR(20) NOT NULL,
    HocKyDuKien TINYINT NOT NULL,
    CONSTRAINT PK_HocPhanChuongTrinh PRIMARY KEY (MaChuongTrinh, MaHocPhan),
    CONSTRAINT FK_HocPhanChuongTrinh_ChuongTrinhHoc FOREIGN KEY (MaChuongTrinh)
        REFERENCES dbo.ChuongTrinhHoc(MaChuongTrinh),
    CONSTRAINT FK_HocPhanChuongTrinh_HocPhan FOREIGN KEY (MaHocPhan)
        REFERENCES dbo.HocPhan(MaHocPhan),
    CONSTRAINT CK_HocPhanChuongTrinh_Loai CHECK (LoaiHocPhan IN ('BAT_BUOC', 'TU_CHON')),
    CONSTRAINT CK_HocPhanChuongTrinh_HocKy CHECK (HocKyDuKien > 0)
);
GO

/* 13. LOP TIN CHI */
CREATE TABLE dbo.LopTinChi
(
    MaLopTinChi INT IDENTITY(1,1) NOT NULL,
    MaHocPhan INT NOT NULL,
    MaHocKy INT NOT NULL,
    MaGiangVien INT NOT NULL,
    MaNhom VARCHAR(20) NOT NULL,
    SiSoToiDa INT NOT NULL,
    TrangThai NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_LopTinChi PRIMARY KEY (MaLopTinChi),
    CONSTRAINT UQ_LopTinChi_HocPhan_HocKy_Nhom UNIQUE (MaHocPhan, MaHocKy, MaNhom),
    CONSTRAINT FK_LopTinChi_HocPhan FOREIGN KEY (MaHocPhan) REFERENCES dbo.HocPhan(MaHocPhan),
    CONSTRAINT FK_LopTinChi_HocKy FOREIGN KEY (MaHocKy) REFERENCES dbo.HocKy(MaHocKy),
    CONSTRAINT FK_LopTinChi_GiangVien FOREIGN KEY (MaGiangVien) REFERENCES dbo.GiangVien(MaGiangVien),
    CONSTRAINT CK_LopTinChi_SiSo CHECK (SiSoToiDa > 0)
);
GO

/* 14. LICH HOC */
CREATE TABLE dbo.LichHoc
(
    MaLichHoc INT IDENTITY(1,1) NOT NULL,
    MaLopTinChi INT NOT NULL,
    MaPhong INT NOT NULL,
    Thu TINYINT NOT NULL,
    GioBatDau TIME(0) NOT NULL,
    GioKetThuc TIME(0) NOT NULL,
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NOT NULL,
    CONSTRAINT PK_LichHoc PRIMARY KEY (MaLichHoc),
    CONSTRAINT FK_LichHoc_LopTinChi FOREIGN KEY (MaLopTinChi) REFERENCES dbo.LopTinChi(MaLopTinChi),
    CONSTRAINT FK_LichHoc_PhongHoc FOREIGN KEY (MaPhong) REFERENCES dbo.PhongHoc(MaPhong),
    CONSTRAINT CK_LichHoc_Thu CHECK (Thu BETWEEN 2 AND 8),
    CONSTRAINT CK_LichHoc_Gio CHECK (GioBatDau < GioKetThuc),
    CONSTRAINT CK_LichHoc_Ngay CHECK (NgayBatDau <= NgayKetThuc)
);
GO

/* 15. DANG KY TIN CHI */
CREATE TABLE dbo.DangKyTinChi
(
    MaDangKy INT IDENTITY(1,1) NOT NULL,
    MaSinhVien INT NOT NULL,
    MaLopTinChi INT NOT NULL,
    NgayDangKy DATETIME2 NOT NULL CONSTRAINT DF_DangKyTinChi_NgayDangKy DEFAULT SYSDATETIME(),
    TrangThai VARCHAR(20) NOT NULL,
    DiemTongKet DECIMAL(4,2) NULL,
    NgayCapNhatDiem DATETIME2 NULL,
    MaTaiKhoanCapNhat INT NULL,
    CONSTRAINT PK_DangKyTinChi PRIMARY KEY (MaDangKy),
    CONSTRAINT FK_DangKyTinChi_SinhVien FOREIGN KEY (MaSinhVien) REFERENCES dbo.SinhVien(MaSinhVien),
    CONSTRAINT FK_DangKyTinChi_LopTinChi FOREIGN KEY (MaLopTinChi) REFERENCES dbo.LopTinChi(MaLopTinChi),
    CONSTRAINT FK_DangKyTinChi_TaiKhoan FOREIGN KEY (MaTaiKhoanCapNhat) REFERENCES dbo.TaiKhoan(MaTaiKhoan),
    CONSTRAINT CK_DangKyTinChi_TrangThai CHECK (TrangThai IN ('DANG_KY', 'HUY')),
    CONSTRAINT CK_DangKyTinChi_Diem CHECK (DiemTongKet IS NULL OR DiemTongKet BETWEEN 0 AND 10)
);
GO

/* 16. DON GIA HOC PHI */
CREATE TABLE dbo.DonGiaHocPhi
(
    MaDonGia INT IDENTITY(1,1) NOT NULL,
    MaHocKy INT NOT NULL,
    NhomHocPhan NVARCHAR(100) NOT NULL,
    DonGia DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_DonGiaHocPhi PRIMARY KEY (MaDonGia),
    CONSTRAINT UQ_DonGiaHocPhi_HocKy_Nhom UNIQUE (MaHocKy, NhomHocPhan),
    CONSTRAINT FK_DonGiaHocPhi_HocKy FOREIGN KEY (MaHocKy) REFERENCES dbo.HocKy(MaHocKy),
    CONSTRAINT CK_DonGiaHocPhi_DonGia CHECK (DonGia >= 0)
);
GO

/* 17. HOA DON HOC PHI */
CREATE TABLE dbo.HoaDonHocPhi
(
    MaHoaDon INT IDENTITY(1,1) NOT NULL,
    MaSinhVien INT NOT NULL,
    MaHocKy INT NOT NULL,
    MaTaiKhoanLap INT NOT NULL,
    NgayLap DATETIME2 NOT NULL CONSTRAINT DF_HoaDonHocPhi_NgayLap DEFAULT SYSDATETIME(),
    HanThanhToan DATE NULL,
    TongTien DECIMAL(12,2) NOT NULL,
    TrangThai NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_HoaDonHocPhi PRIMARY KEY (MaHoaDon),
    CONSTRAINT UQ_HoaDonHocPhi_SinhVien_HocKy UNIQUE (MaSinhVien, MaHocKy),
    CONSTRAINT FK_HoaDonHocPhi_SinhVien FOREIGN KEY (MaSinhVien) REFERENCES dbo.SinhVien(MaSinhVien),
    CONSTRAINT FK_HoaDonHocPhi_HocKy FOREIGN KEY (MaHocKy) REFERENCES dbo.HocKy(MaHocKy),
    CONSTRAINT FK_HoaDonHocPhi_TaiKhoan FOREIGN KEY (MaTaiKhoanLap) REFERENCES dbo.TaiKhoan(MaTaiKhoan),
    CONSTRAINT CK_HoaDonHocPhi_TongTien CHECK (TongTien >= 0),
    CONSTRAINT CK_HoaDonHocPhi_HanThanhToan CHECK (
        HanThanhToan IS NULL OR HanThanhToan >= CAST(NgayLap AS DATE)
    )
);
GO

/* 18. CHI TIET HOA DON */
CREATE TABLE dbo.ChiTietHoaDon
(
    MaChiTiet INT IDENTITY(1,1) NOT NULL,
    MaHoaDon INT NOT NULL,
    MaDangKy INT NOT NULL,
    SoTinChiTinhPhi TINYINT NOT NULL,
    DonGiaApDung DECIMAL(10,2) NOT NULL,
    ThanhTien DECIMAL(12,2) NOT NULL,
    CONSTRAINT PK_ChiTietHoaDon PRIMARY KEY (MaChiTiet),
    CONSTRAINT UQ_ChiTietHoaDon_MaDangKy UNIQUE (MaDangKy),
    CONSTRAINT FK_ChiTietHoaDon_HoaDonHocPhi FOREIGN KEY (MaHoaDon) REFERENCES dbo.HoaDonHocPhi(MaHoaDon),
    CONSTRAINT FK_ChiTietHoaDon_DangKyTinChi FOREIGN KEY (MaDangKy) REFERENCES dbo.DangKyTinChi(MaDangKy),
    CONSTRAINT CK_ChiTietHoaDon_SoTinChi CHECK (SoTinChiTinhPhi > 0),
    CONSTRAINT CK_ChiTietHoaDon_DonGia CHECK (DonGiaApDung >= 0),
    CONSTRAINT CK_ChiTietHoaDon_ThanhTien CHECK (ThanhTien = SoTinChiTinhPhi * DonGiaApDung)
);
GO

/* 19. THANH TOAN */
CREATE TABLE dbo.ThanhToan
(
    MaThanhToan INT IDENTITY(1,1) NOT NULL,
    MaHoaDon INT NOT NULL,
    NgayThanhToan DATETIME2 NOT NULL CONSTRAINT DF_ThanhToan_NgayThanhToan DEFAULT SYSDATETIME(),
    SoTien DECIMAL(12,2) NOT NULL,
    PhuongThuc NVARCHAR(50) NOT NULL,
    GhiChu NVARCHAR(300) NULL,
    CONSTRAINT PK_ThanhToan PRIMARY KEY (MaThanhToan),
    CONSTRAINT UQ_ThanhToan_MaHoaDon UNIQUE (MaHoaDon),
    CONSTRAINT FK_ThanhToan_HoaDonHocPhi FOREIGN KEY (MaHoaDon) REFERENCES dbo.HoaDonHocPhi(MaHoaDon),
    CONSTRAINT CK_ThanhToan_SoTien CHECK (SoTien > 0)
);
GO

/* FILTERED UNIQUE INDEX: moi sinh vien toi da mot tai khoan */
CREATE UNIQUE INDEX UX_TaiKhoan_MaSinhVien
ON dbo.TaiKhoan(MaSinhVien)
WHERE MaSinhVien IS NOT NULL;
GO

/* FILTERED UNIQUE INDEX: moi giang vien toi da mot tai khoan */
CREATE UNIQUE INDEX UX_TaiKhoan_MaGiangVien
ON dbo.TaiKhoan(MaGiangVien)
WHERE MaGiangVien IS NOT NULL;
GO

/* Moi sinh vien chi co mot dang ky dang hoat dong cho mot lop tin chi */
CREATE UNIQUE INDEX UX_DangKyTinChi_SinhVien_LopTinChi_DangKy
ON dbo.DangKyTinChi(MaSinhVien, MaLopTinChi)
WHERE TrangThai = 'DANG_KY';
GO


