/*
    VIEWS - QUAN LY DAO TAO TIN CHI
    Chay sau database/quan-ly-dao-tao-tin-chi.sql.
    Cac view nay la lop truy van tien ich; phan quyen truy cap can duoc cap rieng.
*/
USE QuanLyDaoTaoTinChi;
GO

CREATE OR ALTER VIEW dbo.vw_TongQuanLopTinChi
AS
SELECT
    LTC.MaLopTinChi,
    HP.MaHocPhanCode,
    HP.TenHocPhan,
    HP.SoTinChi,
    HP.NhomHocPhan,
    HK.MaHocKy,
    HK.TenNamHoc,
    HK.TenHocKy,
    LTC.MaNhom,
    GV.MaGiangVienCode,
    GV.HoTen AS TenGiangVien,
    LTC.SiSoToiDa,
    COUNT_BIG(DK.MaDangKy) AS SiSoHienTai,
    CONVERT(INT, LTC.SiSoToiDa - COUNT_BIG(DK.MaDangKy)) AS SoChoConLai,
    LTC.TrangThai
FROM dbo.LopTinChi AS LTC
JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy AS HK ON HK.MaHocKy = LTC.MaHocKy
JOIN dbo.GiangVien AS GV ON GV.MaGiangVien = LTC.MaGiangVien
LEFT JOIN dbo.DangKyTinChi AS DK
    ON DK.MaLopTinChi = LTC.MaLopTinChi
   AND DK.TrangThai = 'DANG_KY'
GROUP BY
    LTC.MaLopTinChi, HP.MaHocPhanCode, HP.TenHocPhan, HP.SoTinChi,
    HP.NhomHocPhan, HK.MaHocKy, HK.TenNamHoc, HK.TenHocKy,
    LTC.MaNhom, GV.MaGiangVienCode, GV.HoTen,
    LTC.SiSoToiDa, LTC.TrangThai;
GO

CREATE OR ALTER VIEW dbo.vw_DanhSachDangKyTinChi
AS
SELECT
    DK.MaDangKy,
    SV.MaSinhVienCode,
    SV.HoTen AS TenSinhVien,
    LTC.MaLopTinChi,
    HP.MaHocPhanCode,
    HP.TenHocPhan,
    HP.SoTinChi,
    HK.TenNamHoc,
    HK.TenHocKy,
    LTC.MaNhom,
    DK.NgayDangKy,
    DK.TrangThai AS TrangThaiDangKy,
    DK.DiemTongKet,
    DK.NgayCapNhatDiem
FROM dbo.DangKyTinChi AS DK
JOIN dbo.SinhVien AS SV ON SV.MaSinhVien = DK.MaSinhVien
JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy AS HK ON HK.MaHocKy = LTC.MaHocKy;
GO

CREATE OR ALTER VIEW dbo.vw_ChiTietHoaDonHocPhi
AS
SELECT
    HD.MaHoaDon,
    SV.MaSinhVienCode,
    SV.HoTen AS TenSinhVien,
    HK.TenNamHoc,
    HK.TenHocKy,
    HD.NgayLap,
    HD.HanThanhToan,
    HD.TongTien,
    HD.TrangThai AS TrangThaiHoaDon,
    CT.MaChiTiet,
    HP.MaHocPhanCode,
    HP.TenHocPhan,
    CT.SoTinChiTinhPhi,
    CT.DonGiaApDung,
    CT.ThanhTien
FROM dbo.HoaDonHocPhi AS HD
JOIN dbo.SinhVien AS SV ON SV.MaSinhVien = HD.MaSinhVien
JOIN dbo.HocKy AS HK ON HK.MaHocKy = HD.MaHocKy
LEFT JOIN dbo.ChiTietHoaDon AS CT ON CT.MaHoaDon = HD.MaHoaDon
LEFT JOIN dbo.DangKyTinChi AS DK ON DK.MaDangKy = CT.MaDangKy
LEFT JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
LEFT JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan;
GO

/* View du lieu sinh vien da loai bo thong tin lien lac ca nhan.
   Chi cap quyen cho nhom can tra cuu danh sach; khong cap quyen truc tiep bang SinhVien. */
CREATE OR ALTER VIEW dbo.vw_ThongTinSinhVienCoBan
AS
SELECT
    SV.MaSinhVien,
    SV.MaSinhVienCode,
    SV.HoTen,
    SV.TrangThai AS TrangThaiSinhVien,
    LSV.MaLopCode,
    LSV.TenLop,
    LSV.KhoaHoc,
    CTH.TenChuongTrinh,
    N.MaNganhCode,
    N.TenNganh,
    K.MaKhoaCode,
    K.TenKhoa
FROM dbo.SinhVien AS SV
JOIN dbo.LopSinhVien AS LSV ON LSV.MaLop = SV.MaLop
JOIN dbo.ChuongTrinhHoc AS CTH ON CTH.MaChuongTrinh = LSV.MaChuongTrinh
JOIN dbo.Nganh AS N ON N.MaNganh = CTH.MaNganh
JOIN dbo.Khoa AS K ON K.MaKhoa = N.MaKhoa;
GO

/* Kiem tra nhanh */
SELECT TOP (20) * FROM dbo.vw_TongQuanLopTinChi ORDER BY MaHocKy, MaHocPhanCode;
SELECT TOP (20) * FROM dbo.vw_DanhSachDangKyTinChi ORDER BY MaDangKy;
SELECT TOP (20) * FROM dbo.vw_ChiTietHoaDonHocPhi ORDER BY MaHoaDon, MaChiTiet;
GO
