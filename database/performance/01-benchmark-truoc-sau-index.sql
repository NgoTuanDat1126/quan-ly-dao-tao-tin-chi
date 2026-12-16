/*
    BENCHMARK TRUY VAN TRUOC/SAU INDEX
    Chi chay tren database THU NGHIEM co cung bo du lieu cho ca hai lan do.
    Lan 1: tren ban sao chua ap dung database/programmability/06-indexes.sql.
    Lan 2: sau khi ap dung indexes tren cung ban sao.
    Khong tu dong DROP/CREATE index; khong thay doi du lieu nghiep vu.
    Bat Actual Execution Plan trong SSMS (Ctrl+M) truoc khi chay.
*/
USE QuanLyDaoTaoTinChi;
GO
SET NOCOUNT ON;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

DECLARE @MaHocKy INT = 1;

PRINT N'BENCHMARK Q06 - Top 10 lop tin chi co si so dang ky cao nhat';
SELECT TOP (10)
    LTC.MaLopTinChi, HP.MaHocPhanCode, HP.TenHocPhan,
    HK.TenNamHoc, HK.TenHocKy, LTC.MaNhom,
    COUNT_BIG(DK.MaDangKy) AS SiSoDangKy
FROM dbo.LopTinChi AS LTC
JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy AS HK ON HK.MaHocKy = LTC.MaHocKy
LEFT JOIN dbo.DangKyTinChi AS DK
    ON DK.MaLopTinChi = LTC.MaLopTinChi
   AND DK.TrangThai = 'DANG_KY'
GROUP BY LTC.MaLopTinChi, HP.MaHocPhanCode, HP.TenHocPhan,
         HK.TenNamHoc, HK.TenHocKy, LTC.MaNhom
ORDER BY COUNT_BIG(DK.MaDangKy) DESC, LTC.MaLopTinChi;
GO

PRINT N'BENCHMARK Q09 - Tong tin chi dang ky theo sinh vien trong hoc ky';
SELECT
    SV.MaSinhVienCode, SV.HoTen,
    dbo.fn_TongTinChiDangKy(SV.MaSinhVien, @MaHocKy) AS TongTinChiDangKy
FROM dbo.SinhVien AS SV
WHERE SV.TrangThai = N'HOAT_DONG'
ORDER BY TongTinChiDangKy DESC, SV.MaSinhVienCode;
GO

PRINT N'BENCHMARK Q11 - Hoa don chua thanh toan';
SELECT
    HD.MaHoaDon, SV.MaSinhVienCode, SV.HoTen,
    HK.TenNamHoc, HK.TenHocKy,
    HD.NgayLap, HD.HanThanhToan, HD.TongTien, HD.TrangThai
FROM dbo.HoaDonHocPhi AS HD
JOIN dbo.SinhVien AS SV ON SV.MaSinhVien = HD.MaSinhVien
JOIN dbo.HocKy AS HK ON HK.MaHocKy = HD.MaHocKy
WHERE HD.TrangThai = N'CHUA_THANH_TOAN'
ORDER BY HD.HanThanhToan, HD.MaHoaDon;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
