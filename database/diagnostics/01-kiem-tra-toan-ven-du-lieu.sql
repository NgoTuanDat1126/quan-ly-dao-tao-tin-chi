/*
    KIEM TRA TOAN VEN DU LIEU - QUAN LY DAO TAO TIN CHI
    SQL Server
    Muc dich: truy van chan doan chi doc, khong INSERT/UPDATE/DELETE.
    Chay sau database/quan-ly-dao-tao-tin-chi.sql va database/du-lieu-mau.sql.
*/
USE QuanLyDaoTaoTinChi;
GO
SET NOCOUNT ON;
GO

PRINT N'1. So luong ban ghi tren cac bang';
SELECT N'Khoa' AS TenBang, COUNT_BIG(*) AS SoBanGhi FROM dbo.Khoa
UNION ALL SELECT N'Nganh', COUNT_BIG(*) FROM dbo.Nganh
UNION ALL SELECT N'ChuongTrinhHoc', COUNT_BIG(*) FROM dbo.ChuongTrinhHoc
UNION ALL SELECT N'LopSinhVien', COUNT_BIG(*) FROM dbo.LopSinhVien
UNION ALL SELECT N'SinhVien', COUNT_BIG(*) FROM dbo.SinhVien
UNION ALL SELECT N'GiangVien', COUNT_BIG(*) FROM dbo.GiangVien
UNION ALL SELECT N'TaiKhoan', COUNT_BIG(*) FROM dbo.TaiKhoan
UNION ALL SELECT N'HocPhan', COUNT_BIG(*) FROM dbo.HocPhan
UNION ALL SELECT N'HocPhanTienQuyet', COUNT_BIG(*) FROM dbo.HocPhanTienQuyet
UNION ALL SELECT N'HocPhanChuongTrinh', COUNT_BIG(*) FROM dbo.HocPhanChuongTrinh
UNION ALL SELECT N'HocKy', COUNT_BIG(*) FROM dbo.HocKy
UNION ALL SELECT N'LopTinChi', COUNT_BIG(*) FROM dbo.LopTinChi
UNION ALL SELECT N'PhongHoc', COUNT_BIG(*) FROM dbo.PhongHoc
UNION ALL SELECT N'LichHoc', COUNT_BIG(*) FROM dbo.LichHoc
UNION ALL SELECT N'DangKyTinChi', COUNT_BIG(*) FROM dbo.DangKyTinChi
UNION ALL SELECT N'DonGiaHocPhi', COUNT_BIG(*) FROM dbo.DonGiaHocPhi
UNION ALL SELECT N'HoaDonHocPhi', COUNT_BIG(*) FROM dbo.HoaDonHocPhi
UNION ALL SELECT N'ChiTietHoaDon', COUNT_BIG(*) FROM dbo.ChiTietHoaDon
UNION ALL SELECT N'ThanhToan', COUNT_BIG(*) FROM dbo.ThanhToan
ORDER BY TenBang;
GO

PRINT N'2. Dang ky vuot si so toi da';
SELECT
    LTC.MaLopTinChi,
    HP.MaHocPhanCode,
    HP.TenHocPhan,
    HK.TenNamHoc,
    HK.TenHocKy,
    LTC.MaNhom,
    LTC.SiSoToiDa,
    COUNT_BIG(DK.MaDangKy) AS SiSoDangKy
FROM dbo.LopTinChi AS LTC
JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy AS HK ON HK.MaHocKy = LTC.MaHocKy
LEFT JOIN dbo.DangKyTinChi AS DK
    ON DK.MaLopTinChi = LTC.MaLopTinChi
   AND DK.TrangThai = 'DANG_KY'
GROUP BY
    LTC.MaLopTinChi, HP.MaHocPhanCode, HP.TenHocPhan,
    HK.TenNamHoc, HK.TenHocKy, LTC.MaNhom, LTC.SiSoToiDa
HAVING COUNT_BIG(DK.MaDangKy) > LTC.SiSoToiDa;
GO

PRINT N'3. Hoa don co TongTien khong bang tong chi tiet';
SELECT
    HD.MaHoaDon,
    HD.MaSinhVien,
    HD.MaHocKy,
    HD.TongTien,
    COALESCE(SUM(CT.ThanhTien), 0) AS TongChiTiet,
    HD.TongTien - COALESCE(SUM(CT.ThanhTien), 0) AS ChenhLech
FROM dbo.HoaDonHocPhi AS HD
LEFT JOIN dbo.ChiTietHoaDon AS CT ON CT.MaHoaDon = HD.MaHoaDon
GROUP BY HD.MaHoaDon, HD.MaSinhVien, HD.MaHocKy, HD.TongTien
HAVING HD.TongTien <> COALESCE(SUM(CT.ThanhTien), 0);
GO

PRINT N'4. Thanh toan khong bang tong tien hoa don';
SELECT
    TT.MaThanhToan,
    TT.MaHoaDon,
    TT.SoTien AS SoTienThanhToan,
    HD.TongTien AS TongTienHoaDon
FROM dbo.ThanhToan AS TT
JOIN dbo.HoaDonHocPhi AS HD ON HD.MaHoaDon = TT.MaHoaDon
WHERE TT.SoTien <> HD.TongTien;
GO

PRINT N'5. Dang ky duoc dua vao chi tiet hoa don nhung khong thuoc sinh vien/hoc ky cua hoa don';
SELECT
    CT.MaChiTiet,
    CT.MaHoaDon,
    CT.MaDangKy,
    HD.MaSinhVien AS SinhVienTrenHoaDon,
    HD.MaHocKy AS HocKyTrenHoaDon,
    DK.MaSinhVien AS SinhVienTrenDangKy,
    LTC.MaHocKy AS HocKyCuaLopTinChi
FROM dbo.ChiTietHoaDon AS CT
JOIN dbo.HoaDonHocPhi AS HD ON HD.MaHoaDon = CT.MaHoaDon
JOIN dbo.DangKyTinChi AS DK ON DK.MaDangKy = CT.MaDangKy
JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
WHERE HD.MaSinhVien <> DK.MaSinhVien
   OR HD.MaHocKy <> LTC.MaHocKy;
GO

PRINT N'6. Lich hoc trung phong trong cung khoang ngay va gio';
SELECT
    A.MaLichHoc AS MaLichHocA,
    B.MaLichHoc AS MaLichHocB,
    A.MaPhong,
    A.Thu,
    A.GioBatDau AS GioBatDauA,
    A.GioKetThuc AS GioKetThucA,
    B.GioBatDau AS GioBatDauB,
    B.GioKetThuc AS GioKetThucB
FROM dbo.LichHoc AS A
JOIN dbo.LichHoc AS B
    ON A.MaLichHoc < B.MaLichHoc
   AND A.MaPhong = B.MaPhong
   AND A.Thu = B.Thu
   AND A.NgayBatDau <= B.NgayKetThuc
   AND B.NgayBatDau <= A.NgayKetThuc
   AND A.GioBatDau < B.GioKetThuc
   AND B.GioBatDau < A.GioKetThuc;
GO

PRINT N'7. Sinh vien co lich hoc trung nhau giua cac lop dang ky';
SELECT
    DK1.MaSinhVien,
    DK1.MaLopTinChi AS LopTinChiA,
    LA.MaLichHoc AS LichA,
    DK2.MaLopTinChi AS LopTinChiB,
    LB.MaLichHoc AS LichB,
    LA.Thu,
    LA.GioBatDau AS GioBatDauA,
    LA.GioKetThuc AS GioKetThucA,
    LB.GioBatDau AS GioBatDauB,
    LB.GioKetThuc AS GioKetThucB
FROM dbo.DangKyTinChi AS DK1
JOIN dbo.DangKyTinChi AS DK2
    ON DK1.MaSinhVien = DK2.MaSinhVien
   AND DK1.MaLopTinChi < DK2.MaLopTinChi
   AND DK1.TrangThai = 'DANG_KY'
   AND DK2.TrangThai = 'DANG_KY'
JOIN dbo.LichHoc AS LA ON LA.MaLopTinChi = DK1.MaLopTinChi
JOIN dbo.LichHoc AS LB
    ON LB.MaLopTinChi = DK2.MaLopTinChi
   AND LB.Thu = LA.Thu
   AND LA.NgayBatDau <= LB.NgayKetThuc
   AND LB.NgayBatDau <= LA.NgayKetThuc
   AND LA.GioBatDau < LB.GioKetThuc
   AND LB.GioBatDau < LA.GioKetThuc;
GO

PRINT N'8. Don gia hoc phi con thieu cho hoc phan cua lop tin chi';
SELECT DISTINCT
    LTC.MaHocKy,
    HP.NhomHocPhan
FROM dbo.LopTinChi AS LTC
JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
LEFT JOIN dbo.DonGiaHocPhi AS DG
    ON DG.MaHocKy = LTC.MaHocKy
   AND DG.NhomHocPhan = HP.NhomHocPhan
WHERE DG.MaDonGia IS NULL;
GO

PRINT N'9. Tai khoan co vai tro ho so khong khop (kiem tra du lieu hien tai)';
SELECT
    TK.MaTaiKhoan,
    TK.TenDangNhap,
    TK.VaiTro,
    TK.MaSinhVien,
    TK.MaGiangVien
FROM dbo.TaiKhoan AS TK
WHERE (TK.VaiTro = 'QUAN_TRI' AND (TK.MaSinhVien IS NOT NULL OR TK.MaGiangVien IS NOT NULL))
   OR (TK.VaiTro = 'SINH_VIEN' AND (TK.MaSinhVien IS NULL OR TK.MaGiangVien IS NOT NULL))
   OR (TK.VaiTro = 'GIANG_VIEN' AND (TK.MaSinhVien IS NOT NULL OR TK.MaGiangVien IS NULL));
GO

PRINT N'10. Dang ky hoat dong nam ngoai khoang dang ky (can doi chieu quy che)';
SELECT
    DK.MaDangKy,
    DK.MaSinhVien,
    DK.MaLopTinChi,
    DK.NgayDangKy,
    HK.MoDangKy,
    HK.DongDangKy
FROM dbo.DangKyTinChi AS DK
JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
JOIN dbo.HocKy AS HK ON HK.MaHocKy = LTC.MaHocKy
WHERE DK.TrangThai = 'DANG_KY'
  AND (
       (HK.MoDangKy IS NOT NULL AND DK.NgayDangKy < CAST(HK.MoDangKy AS DATETIME2))
    OR (HK.DongDangKy IS NOT NULL AND DK.NgayDangKy >= DATEADD(DAY, 1, CAST(HK.DongDangKy AS DATETIME2)))
  );
GO

PRINT N'Hoan tat kiem tra. Moi ket qua tra ve can duoc dieu tra; khong tu dong sua du lieu.';
GO
