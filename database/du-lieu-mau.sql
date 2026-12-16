/*
    DU LIEU MAU - QUAN LY DAO TAO TIN CHI
    SQL Server | Du kien chay sau khi da tao schema 19 bang.

    LUU Y:
    - Script khong xoa du lieu cu. Moi dong du lieu co ma code de tranh chen trung.
    - MatKhauHash la BCrypt hop le (cost 10); mat khau demo cua cac tai khoan la 123456.
    - Script tao du lieu mau de kiem thu quan he va nghiep vu co ban.
*/
USE QuanLyDaoTaoTinChi;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    /* 1. KHOA */
    IF NOT EXISTS (SELECT 1 FROM Khoa WHERE MaKhoaCode = 'CNTT')
        INSERT INTO Khoa(MaKhoaCode, TenKhoa, TrangThai)
        VALUES ('CNTT', N'Khoa Công nghệ thông tin', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM Khoa WHERE MaKhoaCode = 'KT')
        INSERT INTO Khoa(MaKhoaCode, TenKhoa, TrangThai)
        VALUES ('KT', N'Khoa Kinh tế', N'HOAT_DONG');

    /* 2. NGANH */
    DECLARE @KhoaCNTT INT = (SELECT MaKhoa FROM Khoa WHERE MaKhoaCode='CNTT');
    DECLARE @KhoaKT INT = (SELECT MaKhoa FROM Khoa WHERE MaKhoaCode='KT');

    IF NOT EXISTS (SELECT 1 FROM Nganh WHERE MaNganhCode='CNPM')
        INSERT INTO Nganh(MaKhoa, MaNganhCode, TenNganh)
        VALUES (@KhoaCNTT, 'CNPM', N'Công nghệ phần mềm');
    IF NOT EXISTS (SELECT 1 FROM Nganh WHERE MaNganhCode='QTKD')
        INSERT INTO Nganh(MaKhoa, MaNganhCode, TenNganh)
        VALUES (@KhoaKT, 'QTKD', N'Quản trị kinh doanh');

    DECLARE @NganhCNPM INT = (SELECT MaNganh FROM Nganh WHERE MaNganhCode='CNPM');
    DECLARE @NganhQTKD INT = (SELECT MaNganh FROM Nganh WHERE MaNganhCode='QTKD');

    /* 3. CHUONG TRINH HOC */
    IF NOT EXISTS (SELECT 1 FROM ChuongTrinhHoc WHERE TenChuongTrinh=N'Kỹ sư Công nghệ phần mềm 2025')
        INSERT INTO ChuongTrinhHoc(MaNganh, TenChuongTrinh, KhoaApDung, TrangThai)
        VALUES (@NganhCNPM, N'Kỹ sư Công nghệ phần mềm 2025', N'2025', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM ChuongTrinhHoc WHERE TenChuongTrinh=N'Cử nhân Quản trị kinh doanh 2025')
        INSERT INTO ChuongTrinhHoc(MaNganh, TenChuongTrinh, KhoaApDung, TrangThai)
        VALUES (@NganhQTKD, N'Cử nhân Quản trị kinh doanh 2025', N'2025', N'HOAT_DONG');

    DECLARE @CTCNPM INT = (SELECT MaChuongTrinh FROM ChuongTrinhHoc WHERE TenChuongTrinh=N'Kỹ sư Công nghệ phần mềm 2025');
    DECLARE @CTQTKD INT = (SELECT MaChuongTrinh FROM ChuongTrinhHoc WHERE TenChuongTrinh=N'Cử nhân Quản trị kinh doanh 2025');

    /* 4. LOP SINH VIEN */
    IF NOT EXISTS (SELECT 1 FROM LopSinhVien WHERE MaLopCode='D25PM01')
        INSERT INTO LopSinhVien(MaChuongTrinh, MaLopCode, TenLop, KhoaHoc)
        VALUES (@CTCNPM, 'D25PM01', N'Lớp Công nghệ phần mềm 01', N'K25');
    IF NOT EXISTS (SELECT 1 FROM LopSinhVien WHERE MaLopCode='D25QTKD01')
        INSERT INTO LopSinhVien(MaChuongTrinh, MaLopCode, TenLop, KhoaHoc)
        VALUES (@CTQTKD, 'D25QTKD01', N'Lớp Quản trị kinh doanh 01', N'K25');

    DECLARE @LopPM INT = (SELECT MaLop FROM LopSinhVien WHERE MaLopCode='D25PM01');
    DECLARE @LopKD INT = (SELECT MaLop FROM LopSinhVien WHERE MaLopCode='D25QTKD01');

    /* 5. SINH VIEN */
    IF NOT EXISTS (SELECT 1 FROM SinhVien WHERE MaSinhVienCode='SV25001')
        INSERT INTO SinhVien(MaLop, MaSinhVienCode, HoTen, NgaySinh, GioiTinh, Email, SoDienThoai, DiaChi, TrangThai)
        VALUES (@LopPM, 'SV25001', N'Nguyễn Minh An', '2007-02-15', N'Nam', 'sv001@example.edu.vn', '0900000001', N'Hà Nội', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM SinhVien WHERE MaSinhVienCode='SV25002')
        INSERT INTO SinhVien(MaLop, MaSinhVienCode, HoTen, NgaySinh, GioiTinh, Email, SoDienThoai, DiaChi, TrangThai)
        VALUES (@LopPM, 'SV25002', N'Trần Thu Hà', '2007-06-20', N'Nữ', 'sv002@example.edu.vn', '0900000002', N'Bắc Ninh', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM SinhVien WHERE MaSinhVienCode='SV25003')
        INSERT INTO SinhVien(MaLop, MaSinhVienCode, HoTen, NgaySinh, GioiTinh, Email, SoDienThoai, DiaChi, TrangThai)
        VALUES (@LopKD, 'SV25003', N'Lê Quốc Bảo', '2007-09-10', N'Nam', 'sv003@example.edu.vn', '0900000003', N'Hải Dương', N'HOAT_DONG');

    DECLARE @SV1 INT = (SELECT MaSinhVien FROM SinhVien WHERE MaSinhVienCode='SV25001');
    DECLARE @SV2 INT = (SELECT MaSinhVien FROM SinhVien WHERE MaSinhVienCode='SV25002');
    DECLARE @SV3 INT = (SELECT MaSinhVien FROM SinhVien WHERE MaSinhVienCode='SV25003');

    /* 6. GIANG VIEN */
    IF NOT EXISTS (SELECT 1 FROM GiangVien WHERE MaGiangVienCode='GV0001')
        INSERT INTO GiangVien(MaKhoa, MaGiangVienCode, HoTen, Email, SoDienThoai, TrangThai)
        VALUES (@KhoaCNTT, 'GV0001', N'Phạm Văn Nam', 'gv001@example.edu.vn', '0910000001', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM GiangVien WHERE MaGiangVienCode='GV0002')
        INSERT INTO GiangVien(MaKhoa, MaGiangVienCode, HoTen, Email, SoDienThoai, TrangThai)
        VALUES (@KhoaKT, 'GV0002', N'Đỗ Ngọc Mai', 'gv002@example.edu.vn', '0910000002', N'HOAT_DONG');

    DECLARE @GV1 INT = (SELECT MaGiangVien FROM GiangVien WHERE MaGiangVienCode='GV0001');
    DECLARE @GV2 INT = (SELECT MaGiangVien FROM GiangVien WHERE MaGiangVienCode='GV0002');

    /* 7. TAI KHOAN: cac tai khoan demo deu dung mat khau 123456 */
    IF NOT EXISTS (SELECT 1 FROM TaiKhoan WHERE TenDangNhap='admin')
        INSERT INTO TaiKhoan(TenDangNhap, MatKhauHash, VaiTro, TrangThai)
        VALUES ('admin', '$2a$10$lt77CqDvlS93377swldDqe5Uk1h.h5NUhDQi2.XBgalSsHVJgtOLC', 'QUAN_TRI', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM TaiKhoan WHERE TenDangNhap='sv001')
        INSERT INTO TaiKhoan(MaSinhVien, TenDangNhap, MatKhauHash, VaiTro, TrangThai)
        VALUES (@SV1, 'sv001', '$2a$10$lt77CqDvlS93377swldDqe5Uk1h.h5NUhDQi2.XBgalSsHVJgtOLC', 'SINH_VIEN', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM TaiKhoan WHERE TenDangNhap='sv002')
        INSERT INTO TaiKhoan(MaSinhVien, TenDangNhap, MatKhauHash, VaiTro, TrangThai)
        VALUES (@SV2, 'sv002', '$2a$10$lt77CqDvlS93377swldDqe5Uk1h.h5NUhDQi2.XBgalSsHVJgtOLC', 'SINH_VIEN', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM TaiKhoan WHERE TenDangNhap='sv003')
        INSERT INTO TaiKhoan(MaSinhVien, TenDangNhap, MatKhauHash, VaiTro, TrangThai)
        VALUES (@SV3, 'sv003', '$2a$10$lt77CqDvlS93377swldDqe5Uk1h.h5NUhDQi2.XBgalSsHVJgtOLC', 'SINH_VIEN', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM TaiKhoan WHERE TenDangNhap='gv001')
        INSERT INTO TaiKhoan(MaGiangVien, TenDangNhap, MatKhauHash, VaiTro, TrangThai)
        VALUES (@GV1, 'gv001', '$2a$10$lt77CqDvlS93377swldDqe5Uk1h.h5NUhDQi2.XBgalSsHVJgtOLC', 'GIANG_VIEN', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM TaiKhoan WHERE TenDangNhap='gv002')
        INSERT INTO TaiKhoan(MaGiangVien, TenDangNhap, MatKhauHash, VaiTro, TrangThai)
        VALUES (@GV2, 'gv002', '$2a$10$lt77CqDvlS93377swldDqe5Uk1h.h5NUhDQi2.XBgalSsHVJgtOLC', 'GIANG_VIEN', N'HOAT_DONG');

    /* 8. HOC PHAN */
    IF NOT EXISTS (SELECT 1 FROM HocPhan WHERE MaHocPhanCode='CTDL')
        INSERT INTO HocPhan(MaHocPhanCode, TenHocPhan, SoTinChi, NhomHocPhan, MoTa, TrangThai)
        VALUES ('CTDL', N'Cấu trúc dữ liệu và giải thuật', 3, N'CO_SO_NGANH', N'Học phần cơ sở ngành', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM HocPhan WHERE MaHocPhanCode='LTC')
        INSERT INTO HocPhan(MaHocPhanCode, TenHocPhan, SoTinChi, NhomHocPhan, MoTa, TrangThai)
        VALUES ('LTC', N'Lập trình C', 3, N'CO_SO_NGANH', N'Học phần lập trình cơ bản', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM HocPhan WHERE MaHocPhanCode='CSDL')
        INSERT INTO HocPhan(MaHocPhanCode, TenHocPhan, SoTinChi, NhomHocPhan, MoTa, TrangThai)
        VALUES ('CSDL', N'Cơ sở dữ liệu', 3, N'CHUYEN_NGANH', N'Học phần cơ sở dữ liệu', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM HocPhan WHERE MaHocPhanCode='TOANCC')
        INSERT INTO HocPhan(MaHocPhanCode, TenHocPhan, SoTinChi, NhomHocPhan, MoTa, TrangThai)
        VALUES ('TOANCC', N'Toán cao cấp', 3, N'DAI_CUONG', N'Học phần đại cương', N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM HocPhan WHERE MaHocPhanCode='JAVA')
        INSERT INTO HocPhan(MaHocPhanCode, TenHocPhan, SoTinChi, NhomHocPhan, MoTa, TrangThai)
        VALUES ('JAVA', N'Lập trình Java', 4, N'CHUYEN_NGANH', N'Học phần chuyên ngành', N'HOAT_DONG');

    DECLARE @HPCTDL INT = (SELECT MaHocPhan FROM HocPhan WHERE MaHocPhanCode='CTDL');
    DECLARE @HPLTC INT = (SELECT MaHocPhan FROM HocPhan WHERE MaHocPhanCode='LTC');
    DECLARE @HPCSDL INT = (SELECT MaHocPhan FROM HocPhan WHERE MaHocPhanCode='CSDL');
    DECLARE @HPTOAN INT = (SELECT MaHocPhan FROM HocPhan WHERE MaHocPhanCode='TOANCC');
    DECLARE @HPJAVA INT = (SELECT MaHocPhan FROM HocPhan WHERE MaHocPhanCode='JAVA');

    /* 9. HOC PHAN TIEN QUYET va HOC PHAN CHUONG TRINH */
    IF NOT EXISTS (SELECT 1 FROM HocPhanTienQuyet WHERE MaHocPhan=@HPJAVA AND MaHocPhanTienQuyet=@HPLTC)
        INSERT INTO HocPhanTienQuyet(MaHocPhan, MaHocPhanTienQuyet) VALUES (@HPJAVA, @HPLTC);

    IF NOT EXISTS (SELECT 1 FROM HocPhanChuongTrinh WHERE MaChuongTrinh=@CTCNPM AND MaHocPhan=@HPTOAN)
        INSERT INTO HocPhanChuongTrinh VALUES (@CTCNPM, @HPTOAN, 'BAT_BUOC', 1);
    IF NOT EXISTS (SELECT 1 FROM HocPhanChuongTrinh WHERE MaChuongTrinh=@CTCNPM AND MaHocPhan=@HPLTC)
        INSERT INTO HocPhanChuongTrinh VALUES (@CTCNPM, @HPLTC, 'BAT_BUOC', 1);
    IF NOT EXISTS (SELECT 1 FROM HocPhanChuongTrinh WHERE MaChuongTrinh=@CTCNPM AND MaHocPhan=@HPCTDL)
        INSERT INTO HocPhanChuongTrinh VALUES (@CTCNPM, @HPCTDL, 'BAT_BUOC', 2);
    IF NOT EXISTS (SELECT 1 FROM HocPhanChuongTrinh WHERE MaChuongTrinh=@CTCNPM AND MaHocPhan=@HPCSDL)
        INSERT INTO HocPhanChuongTrinh VALUES (@CTCNPM, @HPCSDL, 'BAT_BUOC', 3);
    IF NOT EXISTS (SELECT 1 FROM HocPhanChuongTrinh WHERE MaChuongTrinh=@CTCNPM AND MaHocPhan=@HPJAVA)
        INSERT INTO HocPhanChuongTrinh VALUES (@CTCNPM, @HPJAVA, 'BAT_BUOC', 3);

    /* 10. HOC KY */
    IF NOT EXISTS (SELECT 1 FROM HocKy WHERE TenNamHoc='2026-2027' AND TenHocKy=N'Học kỳ 1')
        INSERT INTO HocKy(TenNamHoc, TenHocKy, NgayBatDau, NgayKetThuc, MoDangKy, DongDangKy, HanHuy)
        VALUES ('2026-2027', N'Học kỳ 1', '2026-09-01', '2027-01-15', '2026-08-01', '2026-08-25', '2026-08-20');
    IF NOT EXISTS (SELECT 1 FROM HocKy WHERE TenNamHoc='2026-2027' AND TenHocKy=N'Học kỳ 2')
        INSERT INTO HocKy(TenNamHoc, TenHocKy, NgayBatDau, NgayKetThuc, MoDangKy, DongDangKy, HanHuy)
        VALUES ('2026-2027', N'Học kỳ 2', '2027-02-01', '2027-06-15', '2027-01-05', '2027-01-25', '2027-01-20');

    DECLARE @HK1 INT = (SELECT MaHocKy FROM HocKy WHERE TenNamHoc='2026-2027' AND TenHocKy=N'Học kỳ 1');
    DECLARE @HK2 INT = (SELECT MaHocKy FROM HocKy WHERE TenNamHoc='2026-2027' AND TenHocKy=N'Học kỳ 2');

    /* 11. PHONG HOC */
    IF NOT EXISTS (SELECT 1 FROM PhongHoc WHERE MaPhongCode='A101')
        INSERT INTO PhongHoc(MaPhongCode, TenPhong, SucChua, TrangThai) VALUES ('A101', N'Phòng A101', 40, N'HOAT_DONG');
    IF NOT EXISTS (SELECT 1 FROM PhongHoc WHERE MaPhongCode='B202')
        INSERT INTO PhongHoc(MaPhongCode, TenPhong, SucChua, TrangThai) VALUES ('B202', N'Phòng B202', 35, N'HOAT_DONG');

    DECLARE @PhongA INT = (SELECT MaPhong FROM PhongHoc WHERE MaPhongCode='A101');
    DECLARE @PhongB INT = (SELECT MaPhong FROM PhongHoc WHERE MaPhongCode='B202');

    /* 12. LOP TIN CHI */
    IF NOT EXISTS (SELECT 1 FROM LopTinChi WHERE MaHocPhan=@HPLTC AND MaHocKy=@HK1 AND MaNhom='01')
        INSERT INTO LopTinChi(MaHocPhan, MaHocKy, MaGiangVien, MaNhom, SiSoToiDa, TrangThai)
        VALUES (@HPLTC, @HK1, @GV1, '01', 35, N'MO_DANG_KY');
    IF NOT EXISTS (SELECT 1 FROM LopTinChi WHERE MaHocPhan=@HPTOAN AND MaHocKy=@HK1 AND MaNhom='01')
        INSERT INTO LopTinChi(MaHocPhan, MaHocKy, MaGiangVien, MaNhom, SiSoToiDa, TrangThai)
        VALUES (@HPTOAN, @HK1, @GV2, '01', 35, N'MO_DANG_KY');
    IF NOT EXISTS (SELECT 1 FROM LopTinChi WHERE MaHocPhan=@HPCTDL AND MaHocKy=@HK1 AND MaNhom='01')
        INSERT INTO LopTinChi(MaHocPhan, MaHocKy, MaGiangVien, MaNhom, SiSoToiDa, TrangThai)
        VALUES (@HPCTDL, @HK1, @GV1, '01', 30, N'MO_DANG_KY');
    IF NOT EXISTS (SELECT 1 FROM LopTinChi WHERE MaHocPhan=@HPCSDL AND MaHocKy=@HK2 AND MaNhom='01')
        INSERT INTO LopTinChi(MaHocPhan, MaHocKy, MaGiangVien, MaNhom, SiSoToiDa, TrangThai)
        VALUES (@HPCSDL, @HK2, @GV1, '01', 30, N'MO_DANG_KY');

    DECLARE @LTC_LTC INT = (SELECT MaLopTinChi FROM LopTinChi WHERE MaHocPhan=@HPLTC AND MaHocKy=@HK1 AND MaNhom='01');
    DECLARE @LTC_TOAN INT = (SELECT MaLopTinChi FROM LopTinChi WHERE MaHocPhan=@HPTOAN AND MaHocKy=@HK1 AND MaNhom='01');
    DECLARE @LTC_CTDL INT = (SELECT MaLopTinChi FROM LopTinChi WHERE MaHocPhan=@HPCTDL AND MaHocKy=@HK1 AND MaNhom='01');
    DECLARE @LTC_CSDL INT = (SELECT MaLopTinChi FROM LopTinChi WHERE MaHocPhan=@HPCSDL AND MaHocKy=@HK2 AND MaNhom='01');

    /* 13. LICH HOC - cac tiet khong trung phong va khong trung gio */
    IF NOT EXISTS (SELECT 1 FROM LichHoc WHERE MaLopTinChi=@LTC_LTC)
        INSERT INTO LichHoc(MaLopTinChi, MaPhong, Thu, GioBatDau, GioKetThuc, NgayBatDau, NgayKetThuc)
        VALUES (@LTC_LTC, @PhongA, 2, '07:30', '09:30', '2026-09-01', '2027-01-15');
    IF NOT EXISTS (SELECT 1 FROM LichHoc WHERE MaLopTinChi=@LTC_TOAN)
        INSERT INTO LichHoc(MaLopTinChi, MaPhong, Thu, GioBatDau, GioKetThuc, NgayBatDau, NgayKetThuc)
        VALUES (@LTC_TOAN, @PhongB, 3, '09:30', '11:30', '2026-09-01', '2027-01-15');
    IF NOT EXISTS (SELECT 1 FROM LichHoc WHERE MaLopTinChi=@LTC_CTDL)
        INSERT INTO LichHoc(MaLopTinChi, MaPhong, Thu, GioBatDau, GioKetThuc, NgayBatDau, NgayKetThuc)
        VALUES (@LTC_CTDL, @PhongA, 4, '13:00', '15:00', '2026-09-01', '2027-01-15');
    IF NOT EXISTS (SELECT 1 FROM LichHoc WHERE MaLopTinChi=@LTC_CSDL)
        INSERT INTO LichHoc(MaLopTinChi, MaPhong, Thu, GioBatDau, GioKetThuc, NgayBatDau, NgayKetThuc)
        VALUES (@LTC_CSDL, @PhongA, 2, '07:30', '09:30', '2027-02-01', '2027-06-15');

    /* 14. DON GIA HOC PHI */
    IF NOT EXISTS (SELECT 1 FROM DonGiaHocPhi WHERE MaHocKy=@HK1 AND NhomHocPhan=N'DAI_CUONG')
        INSERT INTO DonGiaHocPhi(MaHocKy, NhomHocPhan, DonGia) VALUES (@HK1, N'DAI_CUONG', 350000);
    IF NOT EXISTS (SELECT 1 FROM DonGiaHocPhi WHERE MaHocKy=@HK1 AND NhomHocPhan=N'CO_SO_NGANH')
        INSERT INTO DonGiaHocPhi(MaHocKy, NhomHocPhan, DonGia) VALUES (@HK1, N'CO_SO_NGANH', 400000);
    IF NOT EXISTS (SELECT 1 FROM DonGiaHocPhi WHERE MaHocKy=@HK1 AND NhomHocPhan=N'CHUYEN_NGANH')
        INSERT INTO DonGiaHocPhi(MaHocKy, NhomHocPhan, DonGia) VALUES (@HK1, N'CHUYEN_NGANH', 450000);
    IF NOT EXISTS (SELECT 1 FROM DonGiaHocPhi WHERE MaHocKy=@HK2 AND NhomHocPhan=N'DAI_CUONG')
        INSERT INTO DonGiaHocPhi(MaHocKy, NhomHocPhan, DonGia) VALUES (@HK2, N'DAI_CUONG', 360000);
    IF NOT EXISTS (SELECT 1 FROM DonGiaHocPhi WHERE MaHocKy=@HK2 AND NhomHocPhan=N'CO_SO_NGANH')
        INSERT INTO DonGiaHocPhi(MaHocKy, NhomHocPhan, DonGia) VALUES (@HK2, N'CO_SO_NGANH', 410000);
    IF NOT EXISTS (SELECT 1 FROM DonGiaHocPhi WHERE MaHocKy=@HK2 AND NhomHocPhan=N'CHUYEN_NGANH')
        INSERT INTO DonGiaHocPhi(MaHocKy, NhomHocPhan, DonGia) VALUES (@HK2, N'CHUYEN_NGANH', 460000);

    /* 15. DANG KY: co dang ky huy va dang ky lai bang dong moi */
    IF NOT EXISTS (SELECT 1 FROM DangKyTinChi WHERE MaSinhVien=@SV1 AND MaLopTinChi=@LTC_LTC AND TrangThai='DANG_KY')
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM DangKyTinChi WHERE MaSinhVien=@SV1 AND MaLopTinChi=@LTC_LTC AND TrangThai='HUY')
            INSERT INTO DangKyTinChi(MaSinhVien, MaLopTinChi, TrangThai)
            VALUES (@SV1, @LTC_LTC, 'HUY');
        INSERT INTO DangKyTinChi(MaSinhVien, MaLopTinChi, TrangThai)
        VALUES (@SV1, @LTC_LTC, 'DANG_KY');
    END;

    IF NOT EXISTS (SELECT 1 FROM DangKyTinChi WHERE MaSinhVien=@SV1 AND MaLopTinChi=@LTC_TOAN AND TrangThai='DANG_KY')
        INSERT INTO DangKyTinChi(MaSinhVien, MaLopTinChi, TrangThai)
        VALUES (@SV1, @LTC_TOAN, 'DANG_KY');
    IF NOT EXISTS (SELECT 1 FROM DangKyTinChi WHERE MaSinhVien=@SV2 AND MaLopTinChi=@LTC_LTC AND TrangThai='DANG_KY')
        INSERT INTO DangKyTinChi(MaSinhVien, MaLopTinChi, TrangThai)
        VALUES (@SV2, @LTC_LTC, 'DANG_KY');
    IF NOT EXISTS (SELECT 1 FROM DangKyTinChi WHERE MaSinhVien=@SV3 AND MaLopTinChi=@LTC_TOAN AND TrangThai='DANG_KY')
        INSERT INTO DangKyTinChi(MaSinhVien, MaLopTinChi, TrangThai)
        VALUES (@SV3, @LTC_TOAN, 'DANG_KY');

    /* 16. HOA DON va CHI TIET: hoa don SV1 co 2 dong hoc phi */
    DECLARE @TKAdmin INT = (SELECT MaTaiKhoan FROM TaiKhoan WHERE TenDangNhap='admin');
    DECLARE @HoaDon1 INT, @HoaDon2 INT;
    DECLARE @DK1 INT = (
        SELECT TOP 1 dk.MaDangKy FROM DangKyTinChi dk
        WHERE dk.MaSinhVien=@SV1 AND dk.MaLopTinChi=@LTC_LTC AND dk.TrangThai='DANG_KY'
        ORDER BY dk.MaDangKy DESC
    );
    DECLARE @DK2 INT = (
        SELECT TOP 1 dk.MaDangKy FROM DangKyTinChi dk
        WHERE dk.MaSinhVien=@SV1 AND dk.MaLopTinChi=@LTC_TOAN AND dk.TrangThai='DANG_KY'
        ORDER BY dk.MaDangKy DESC
    );
    DECLARE @DK3 INT = (
        SELECT TOP 1 dk.MaDangKy FROM DangKyTinChi dk
        WHERE dk.MaSinhVien=@SV2 AND dk.MaLopTinChi=@LTC_LTC AND dk.TrangThai='DANG_KY'
        ORDER BY dk.MaDangKy DESC
    );

    IF NOT EXISTS (SELECT 1 FROM HoaDonHocPhi WHERE MaSinhVien=@SV1 AND MaHocKy=@HK1)
        INSERT INTO HoaDonHocPhi(MaSinhVien, MaHocKy, MaTaiKhoanLap, HanThanhToan, TongTien, TrangThai)
        VALUES (@SV1, @HK1, @TKAdmin, '2027-01-15', 2250000, N'DA_THANH_TOAN');
    SET @HoaDon1 = (SELECT MaHoaDon FROM HoaDonHocPhi WHERE MaSinhVien=@SV1 AND MaHocKy=@HK1);

    IF NOT EXISTS (SELECT 1 FROM ChiTietHoaDon WHERE MaDangKy=@DK1)
        INSERT INTO ChiTietHoaDon(MaHoaDon, MaDangKy, SoTinChiTinhPhi, DonGiaApDung, ThanhTien)
        VALUES (@HoaDon1, @DK1, 3, 400000, 1200000);
    IF NOT EXISTS (SELECT 1 FROM ChiTietHoaDon WHERE MaDangKy=@DK2)
        INSERT INTO ChiTietHoaDon(MaHoaDon, MaDangKy, SoTinChiTinhPhi, DonGiaApDung, ThanhTien)
        VALUES (@HoaDon1, @DK2, 3, 350000, 1050000);

    IF NOT EXISTS (SELECT 1 FROM ThanhToan WHERE MaHoaDon=@HoaDon1)
        INSERT INTO ThanhToan(MaHoaDon, SoTien, PhuongThuc, GhiChu)
        VALUES (@HoaDon1, 2250000, N'TIEN_MAT', N'Thanh toán đủ một lần - dữ liệu mẫu');

    /* Hoa don SV2: chua thanh toan, mot dong chi tiet */
    IF NOT EXISTS (SELECT 1 FROM HoaDonHocPhi WHERE MaSinhVien=@SV2 AND MaHocKy=@HK1)
        INSERT INTO HoaDonHocPhi(MaSinhVien, MaHocKy, MaTaiKhoanLap, HanThanhToan, TongTien, TrangThai)
        VALUES (@SV2, @HK1, @TKAdmin, '2027-01-15', 1200000, N'CHUA_THANH_TOAN');
    SET @HoaDon2 = (SELECT MaHoaDon FROM HoaDonHocPhi WHERE MaSinhVien=@SV2 AND MaHocKy=@HK1);

    IF NOT EXISTS (SELECT 1 FROM ChiTietHoaDon WHERE MaDangKy=@DK3)
        INSERT INTO ChiTietHoaDon(MaHoaDon, MaDangKy, SoTinChiTinhPhi, DonGiaApDung, ThanhTien)
        VALUES (@HoaDon2, @DK3, 3, 400000, 1200000);

    COMMIT TRANSACTION;

    PRINT N'Đã thêm dữ liệu mẫu thành công.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/* KIEM TRA NHANH SO LUONG DU LIEU */
SELECT 'Khoa' AS TenBang, COUNT(*) AS SoDong FROM Khoa
UNION ALL SELECT 'Nganh', COUNT(*) FROM Nganh
UNION ALL SELECT 'ChuongTrinhHoc', COUNT(*) FROM ChuongTrinhHoc
UNION ALL SELECT 'LopSinhVien', COUNT(*) FROM LopSinhVien
UNION ALL SELECT 'SinhVien', COUNT(*) FROM SinhVien
UNION ALL SELECT 'GiangVien', COUNT(*) FROM GiangVien
UNION ALL SELECT 'TaiKhoan', COUNT(*) FROM TaiKhoan
UNION ALL SELECT 'HocPhan', COUNT(*) FROM HocPhan
UNION ALL SELECT 'HocKy', COUNT(*) FROM HocKy
UNION ALL SELECT 'LopTinChi', COUNT(*) FROM LopTinChi
UNION ALL SELECT 'DangKyTinChi', COUNT(*) FROM DangKyTinChi
UNION ALL SELECT 'HoaDonHocPhi', COUNT(*) FROM HoaDonHocPhi
UNION ALL SELECT 'ChiTietHoaDon', COUNT(*) FROM ChiTietHoaDon
UNION ALL SELECT 'ThanhToan', COUNT(*) FROM ThanhToan
ORDER BY TenBang;
GO

/* DOI CHIEU TONG HOA DON VOI CHI TIET */
SELECT hd.MaHoaDon, sv.MaSinhVienCode, hk.TenNamHoc, hk.TenHocKy,
       hd.TongTien, COALESCE(SUM(ct.ThanhTien), 0) AS TongChiTiet,
       hd.TrangThai
FROM HoaDonHocPhi hd
JOIN SinhVien sv ON sv.MaSinhVien=hd.MaSinhVien
JOIN HocKy hk ON hk.MaHocKy=hd.MaHocKy
LEFT JOIN ChiTietHoaDon ct ON ct.MaHoaDon=hd.MaHoaDon
GROUP BY hd.MaHoaDon, sv.MaSinhVienCode, hk.TenNamHoc, hk.TenHocKy,
         hd.TongTien, hd.TrangThai
ORDER BY hd.MaHoaDon;
GO
