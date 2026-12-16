/*
    20 TRUY VAN NGHIEP VU - QUAN LY DAO TAO TIN CHI
    Chay tren database QuanLyDaoTaoTinChi.
    Cac truy van chi doc; ket qua phu thuoc du lieu da nap.
*/
USE QuanLyDaoTaoTinChi;
GO

/* Q01. Danh sach sinh vien kem lop, nganh, khoa */
SELECT SV.MaSinhVienCode, SV.HoTen, LSV.MaLopCode, LSV.TenLop,
       CT.TenChuongTrinh, N.TenNganh, K.TenKhoa
FROM dbo.SinhVien SV
JOIN dbo.LopSinhVien LSV ON LSV.MaLop = SV.MaLop
JOIN dbo.ChuongTrinhHoc CT ON CT.MaChuongTrinh = LSV.MaChuongTrinh
JOIN dbo.Nganh N ON N.MaNganh = CT.MaNganh
JOIN dbo.Khoa K ON K.MaKhoa = N.MaKhoa
ORDER BY K.TenKhoa, N.TenNganh, LSV.MaLopCode, SV.HoTen;
GO

/* Q02. Sinh vien va tai khoan (LEFT JOIN: hien ca sinh vien chua co tai khoan) */
SELECT SV.MaSinhVienCode, SV.HoTen, TK.TenDangNhap, TK.VaiTro, TK.TrangThai AS TrangThaiTaiKhoan
FROM dbo.SinhVien SV
LEFT JOIN dbo.TaiKhoan TK ON TK.MaSinhVien = SV.MaSinhVien
ORDER BY SV.HoTen;
GO

/* Q03. Si so tung lop tin chi */
SELECT * FROM dbo.vw_TongQuanLopTinChi
ORDER BY TenNamHoc, TenHocKy, MaHocPhanCode, MaNhom;
GO

/* Q04. Lop tin chi con cho trong */
SELECT *
FROM dbo.vw_TongQuanLopTinChi
WHERE SoChoConLai > 0 AND TrangThai = N'MO_DANG_KY'
ORDER BY SoChoConLai DESC;
GO

/* Q05. Tong tin chi dang ky cua tung sinh vien trong moi hoc ky */
SELECT SV.MaSinhVienCode, SV.HoTen, HK.TenNamHoc, HK.TenHocKy,
       SUM(HP.SoTinChi) AS TongTinChi
FROM dbo.DangKyTinChi DK
JOIN dbo.SinhVien SV ON SV.MaSinhVien = DK.MaSinhVien
JOIN dbo.LopTinChi LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
JOIN dbo.HocPhan HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy HK ON HK.MaHocKy = LTC.MaHocKy
WHERE DK.TrangThai = 'DANG_KY'
GROUP BY SV.MaSinhVienCode, SV.HoTen, HK.TenNamHoc, HK.TenHocKy
ORDER BY SV.MaSinhVienCode, HK.TenNamHoc, HK.TenHocKy;
GO

/* Q06. Sinh vien co tong so tin chi dang ky >= 12 trong mot hoc ky */
SELECT SV.MaSinhVienCode, SV.HoTen, HK.MaHocKy, HK.TenNamHoc, HK.TenHocKy,
       SUM(HP.SoTinChi) AS TongTinChi
FROM dbo.DangKyTinChi DK
JOIN dbo.SinhVien SV ON SV.MaSinhVien = DK.MaSinhVien
JOIN dbo.LopTinChi LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
JOIN dbo.HocPhan HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy HK ON HK.MaHocKy = LTC.MaHocKy
WHERE DK.TrangThai = 'DANG_KY'
GROUP BY SV.MaSinhVienCode, SV.HoTen, HK.MaHocKy, HK.TenNamHoc, HK.TenHocKy
HAVING SUM(HP.SoTinChi) >= 12;
GO

/* Q07. Hoc phan chua co lop tin chi mo trong hoc ky duoc chon */
DECLARE @HocKyQ07 INT = (SELECT TOP (1) MaHocKy FROM dbo.HocKy ORDER BY NgayBatDau DESC);
SELECT HP.MaHocPhanCode, HP.TenHocPhan
FROM dbo.HocPhan HP
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.LopTinChi LTC
    WHERE LTC.MaHocPhan = HP.MaHocPhan
      AND LTC.MaHocKy = @HocKyQ07
      AND LTC.TrangThai = N'MO_DANG_KY'
);
GO

/* Q08. Sinh vien chua dang ky lop tin chi nao trong hoc ky moi nhat */
DECLARE @HocKyQ08 INT = (SELECT TOP (1) MaHocKy FROM dbo.HocKy ORDER BY NgayBatDau DESC);
SELECT SV.MaSinhVienCode, SV.HoTen
FROM dbo.SinhVien SV
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.DangKyTinChi DK
    JOIN dbo.LopTinChi LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
    WHERE DK.MaSinhVien = SV.MaSinhVien
      AND LTC.MaHocKy = @HocKyQ08
      AND DK.TrangThai = 'DANG_KY'
);
GO

/* Q09. Lop tin chi khong co sinh vien dang ky (OUTER JOIN) */
SELECT LTC.MaLopTinChi, HP.TenHocPhan, HK.TenNamHoc, HK.TenHocKy, COUNT(DK.MaDangKy) AS SiSo
FROM dbo.LopTinChi LTC
JOIN dbo.HocPhan HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy HK ON HK.MaHocKy = LTC.MaHocKy
LEFT JOIN dbo.DangKyTinChi DK
  ON DK.MaLopTinChi = LTC.MaLopTinChi AND DK.TrangThai = 'DANG_KY'
GROUP BY LTC.MaLopTinChi, HP.TenHocPhan, HK.TenNamHoc, HK.TenHocKy
HAVING COUNT(DK.MaDangKy) = 0;
GO

/* Q10. Ket qua hoc tap cua sinh vien theo hoc phan */
SELECT SV.MaSinhVienCode, SV.HoTen, HP.MaHocPhanCode, HP.TenHocPhan,
       HK.TenNamHoc, HK.TenHocKy, DK.DiemTongKet, DK.NgayCapNhatDiem
FROM dbo.DangKyTinChi DK
JOIN dbo.SinhVien SV ON SV.MaSinhVien = DK.MaSinhVien
JOIN dbo.LopTinChi LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
JOIN dbo.HocPhan HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy HK ON HK.MaHocKy = LTC.MaHocKy
WHERE DK.DiemTongKet IS NOT NULL
ORDER BY SV.MaSinhVienCode, HK.NgayBatDau, HP.TenHocPhan;
GO

/* Q11. Diem trung binh cua tung sinh vien (trung binh cac hoc phan co diem) */
SELECT SV.MaSinhVienCode, SV.HoTen, AVG(CONVERT(DECIMAL(5,2), DK.DiemTongKet)) AS DiemTrungBinh
FROM dbo.SinhVien SV
JOIN dbo.DangKyTinChi DK ON DK.MaSinhVien = SV.MaSinhVien
WHERE DK.TrangThai = 'DANG_KY' AND DK.DiemTongKet IS NOT NULL
GROUP BY SV.MaSinhVienCode, SV.HoTen;
GO

/* Q12. Xep hang ket qua theo diem trong tung hoc ky (window function) */
WITH DiemTheoKy AS
(
    SELECT SV.MaSinhVienCode, SV.HoTen, HK.MaHocKy, HK.TenNamHoc, HK.TenHocKy,
           AVG(CONVERT(DECIMAL(5,2), DK.DiemTongKet)) AS DiemTB
    FROM dbo.DangKyTinChi DK
    JOIN dbo.SinhVien SV ON SV.MaSinhVien = DK.MaSinhVien
    JOIN dbo.LopTinChi LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
    JOIN dbo.HocKy HK ON HK.MaHocKy = LTC.MaHocKy
    WHERE DK.TrangThai = 'DANG_KY' AND DK.DiemTongKet IS NOT NULL
    GROUP BY SV.MaSinhVienCode, SV.HoTen, HK.MaHocKy, HK.TenNamHoc, HK.TenHocKy
)
SELECT *, DENSE_RANK() OVER (PARTITION BY MaHocKy ORDER BY DiemTB DESC) AS XepHang
FROM DiemTheoKy;
GO

/* Q13. Hoc phan tien quyet truc tiep cua moi hoc phan */
SELECT HP.MaHocPhanCode, HP.TenHocPhan,
       HPTQ.MaHocPhanCode AS MaHocPhanTienQuyet,
       HPTQ.TenHocPhan AS TenHocPhanTienQuyet
FROM dbo.HocPhanTienQuyet Q
JOIN dbo.HocPhan HP ON HP.MaHocPhan = Q.MaHocPhan
JOIN dbo.HocPhan HPTQ ON HPTQ.MaHocPhan = Q.MaHocPhanTienQuyet;
GO

/* Q14. CTE de quy: truy vet chuoi hoc phan tien quyet */
;WITH ChuoiTienQuyet AS
(
    SELECT MaHocPhan, MaHocPhanTienQuyet, 1 AS CapDo,
           CAST(CONCAT('/', MaHocPhan, '/', MaHocPhanTienQuyet, '/') AS VARCHAR(MAX)) AS DuongDi
    FROM dbo.HocPhanTienQuyet
    UNION ALL
    SELECT C.MaHocPhan, Q.MaHocPhanTienQuyet, C.CapDo + 1,
           CAST(CONCAT(C.DuongDi, Q.MaHocPhanTienQuyet, '/') AS VARCHAR(MAX))
    FROM ChuoiTienQuyet C
    JOIN dbo.HocPhanTienQuyet Q ON Q.MaHocPhan = C.MaHocPhanTienQuyet
    WHERE C.DuongDi NOT LIKE CONCAT('%/', Q.MaHocPhanTienQuyet, '/%')
)
SELECT C.MaHocPhan, HP.TenHocPhan, C.MaHocPhanTienQuyet,
       HPTQ.TenHocPhan AS TenHocPhanTienQuyet, C.CapDo
FROM ChuoiTienQuyet C
JOIN dbo.HocPhan HP ON HP.MaHocPhan = C.MaHocPhan
JOIN dbo.HocPhan HPTQ ON HPTQ.MaHocPhan = C.MaHocPhanTienQuyet
ORDER BY C.MaHocPhan, C.CapDo
OPTION (MAXRECURSION 100);
GO

/* Q15. Hoa don va trang thai thanh toan */
SELECT HD.MaHoaDon, SV.MaSinhVienCode, SV.HoTen, HK.TenNamHoc, HK.TenHocKy,
       HD.NgayLap, HD.HanThanhToan, HD.TongTien, HD.TrangThai,
       TT.NgayThanhToan, TT.SoTien, TT.PhuongThuc
FROM dbo.HoaDonHocPhi HD
JOIN dbo.SinhVien SV ON SV.MaSinhVien = HD.MaSinhVien
JOIN dbo.HocKy HK ON HK.MaHocKy = HD.MaHocKy
LEFT JOIN dbo.ThanhToan TT ON TT.MaHoaDon = HD.MaHoaDon
ORDER BY HD.NgayLap DESC;
GO

/* Q16. Tong doanh thu da thanh toan theo hoc ky */
SELECT HK.TenNamHoc, HK.TenHocKy, COUNT(TT.MaThanhToan) AS SoHoaDonDaThu,
       SUM(TT.SoTien) AS TongTienDaThu
FROM dbo.ThanhToan TT
JOIN dbo.HoaDonHocPhi HD ON HD.MaHoaDon = TT.MaHoaDon
JOIN dbo.HocKy HK ON HK.MaHocKy = HD.MaHocKy
GROUP BY HK.TenNamHoc, HK.TenHocKy
ORDER BY HK.TenNamHoc, HK.TenHocKy;
GO

/* Q17. Hoa don chua thanh toan da qua han */
SELECT HD.MaHoaDon, SV.MaSinhVienCode, SV.HoTen, HD.HanThanhToan, HD.TongTien
FROM dbo.HoaDonHocPhi HD
JOIN dbo.SinhVien SV ON SV.MaSinhVien = HD.MaSinhVien
WHERE HD.TrangThai = N'CHUA_THANH_TOAN'
  AND HD.HanThanhToan < CAST(SYSDATETIME() AS DATE);
GO

/* Q18. Hoc phan trong chuong trinh nhung chua mo lop trong hoc ky moi nhat */
DECLARE @HocKyQ18 INT = (SELECT TOP (1) MaHocKy FROM dbo.HocKy ORDER BY NgayBatDau DESC);
SELECT CT.TenChuongTrinh, HP.MaHocPhanCode, HP.TenHocPhan, HPC.HocKyDuKien
FROM dbo.HocPhanChuongTrinh HPC
JOIN dbo.ChuongTrinhHoc CT ON CT.MaChuongTrinh = HPC.MaChuongTrinh
JOIN dbo.HocPhan HP ON HP.MaHocPhan = HPC.MaHocPhan
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.LopTinChi LTC
    WHERE LTC.MaHocPhan = HPC.MaHocPhan AND LTC.MaHocKy = @HocKyQ18
);
GO

/* Q19. Sinh vien da dang ky du tat ca hoc phan bat buoc cua mot chuong trinh
        trong hoc ky moi nhat (relational division bang NOT EXISTS).
        Chuong trinh duoc suy ra tu lop sinh vien. */
DECLARE @HocKyQ19 INT = (SELECT TOP (1) MaHocKy FROM dbo.HocKy ORDER BY NgayBatDau DESC);
SELECT SV.MaSinhVienCode, SV.HoTen, CT.TenChuongTrinh
FROM dbo.SinhVien SV
JOIN dbo.LopSinhVien LSV ON LSV.MaLop = SV.MaLop
JOIN dbo.ChuongTrinhHoc CT ON CT.MaChuongTrinh = LSV.MaChuongTrinh
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.HocPhanChuongTrinh HPC
    WHERE HPC.MaChuongTrinh = CT.MaChuongTrinh
      AND HPC.LoaiHocPhan = 'BAT_BUOC'
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.DangKyTinChi DK
          JOIN dbo.LopTinChi LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
          WHERE DK.MaSinhVien = SV.MaSinhVien
            AND DK.TrangThai = 'DANG_KY'
            AND LTC.MaHocKy = @HocKyQ19
            AND LTC.MaHocPhan = HPC.MaHocPhan
      )
);
GO

/* Q20. So sanh hoc phi du kien va tong tien da lap theo sinh vien/hoc ky */
SELECT SV.MaSinhVienCode, SV.HoTen, HK.MaHocKy, HK.TenNamHoc, HK.TenHocKy,
       dbo.fn_HocPhiDuKien(SV.MaSinhVien, HK.MaHocKy) AS HocPhiDuKien,
       HD.TongTien AS TongTienHoaDon,
       HD.TrangThai AS TrangThaiHoaDon
FROM dbo.SinhVien SV
CROSS JOIN dbo.HocKy HK
LEFT JOIN dbo.HoaDonHocPhi HD
  ON HD.MaSinhVien = SV.MaSinhVien AND HD.MaHocKy = HK.MaHocKy
WHERE EXISTS
(
    SELECT 1 FROM dbo.DangKyTinChi DK
    JOIN dbo.LopTinChi LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
    WHERE DK.MaSinhVien = SV.MaSinhVien
      AND LTC.MaHocKy = HK.MaHocKy
      AND DK.TrangThai = 'DANG_KY'
)
ORDER BY SV.MaSinhVienCode, HK.NgayBatDau;
GO
