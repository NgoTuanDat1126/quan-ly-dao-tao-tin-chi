/*
    20+ TRUY VAN NGHIEP VU - QUAN LY DAO TAO TIN CHI
    Chay sau schema va cac script views/functions.
    Cac bien ID ben duoi la vi du: thay bang ID co that trong database test.
*/
USE QuanLyDaoTaoTinChi;
GO

/* Q01. Danh sach lop tin chi va so cho con lai */
SELECT *
FROM dbo.vw_TongQuanLopTinChi
ORDER BY TenNamHoc DESC, TenHocKy, MaHocPhanCode, MaNhom;
GO

/* Q02. Thoi khoa bieu theo lop tin chi */
SELECT
    LTC.MaLopTinChi, HP.MaHocPhanCode, HP.TenHocPhan,
    HK.TenNamHoc, HK.TenHocKy, LTC.MaNhom,
    LH.Thu, LH.GioBatDau, LH.GioKetThuc,
    LH.NgayBatDau, LH.NgayKetThuc,
    PH.MaPhongCode, PH.TenPhong
FROM dbo.LopTinChi AS LTC
JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy AS HK ON HK.MaHocKy = LTC.MaHocKy
JOIN dbo.LichHoc AS LH ON LH.MaLopTinChi = LTC.MaLopTinChi
JOIN dbo.PhongHoc AS PH ON PH.MaPhong = LH.MaPhong
ORDER BY HK.NgayBatDau DESC, LH.Thu, LH.GioBatDau;
GO

/* Q03. Cac dang ky dang hoat dong cua mot sinh vien */
DECLARE @MaSinhVien_Q03 INT = 1;
SELECT *
FROM dbo.vw_DanhSachDangKyTinChi
WHERE EXISTS
(
    SELECT 1 FROM dbo.DangKyTinChi DK
    WHERE DK.MaDangKy = vw_DanhSachDangKyTinChi.MaDangKy
      AND DK.MaSinhVien = @MaSinhVien_Q03
      AND DK.TrangThai = 'DANG_KY'
)
ORDER BY TenNamHoc DESC, TenHocKy, MaHocPhanCode;
GO

/* Q04. Lich su dang ky va huy cua mot sinh vien */
DECLARE @MaSinhVien_Q04 INT = 1;
SELECT
    DK.MaDangKy, SV.MaSinhVienCode, SV.HoTen,
    HP.MaHocPhanCode, HP.TenHocPhan,
    HK.TenNamHoc, HK.TenHocKy,
    DK.NgayDangKy, DK.TrangThai, DK.DiemTongKet
FROM dbo.DangKyTinChi AS DK
JOIN dbo.SinhVien AS SV ON SV.MaSinhVien = DK.MaSinhVien
JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy AS HK ON HK.MaHocKy = LTC.MaHocKy
WHERE DK.MaSinhVien = @MaSinhVien_Q04
ORDER BY DK.NgayDangKy DESC, DK.MaDangKy DESC;
GO

/* Q05. Sinh vien chua dang ky lop tin chi nao trong hoc ky */
DECLARE @MaHocKy_Q05 INT = 1;
SELECT SV.MaSinhVien, SV.MaSinhVienCode, SV.HoTen, LSV.MaLopCode
FROM dbo.SinhVien AS SV
JOIN dbo.LopSinhVien AS LSV ON LSV.MaLop = SV.MaLop
WHERE SV.TrangThai = N'HOAT_DONG'
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.DangKyTinChi AS DK
      JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
      WHERE DK.MaSinhVien = SV.MaSinhVien
        AND LTC.MaHocKy = @MaHocKy_Q05
        AND DK.TrangThai = 'DANG_KY'
  )
ORDER BY LSV.MaLopCode, SV.MaSinhVienCode;
GO

/* Q06. Top 10 lop tin chi co si so dang ky cao nhat */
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

/* Q07. Ty le lap day cua cac lop trong mot hoc ky */
DECLARE @MaHocKy_Q07 INT = 1;
SELECT
    MaLopTinChi, MaHocPhanCode, TenHocPhan, MaNhom,
    SiSoHienTai, SiSoToiDa, SoChoConLai,
    CAST(100.0 * SiSoHienTai / NULLIF(SiSoToiDa, 0) AS DECIMAL(6,2)) AS TyLeLapDay
FROM dbo.vw_TongQuanLopTinChi
WHERE MaHocKy = @MaHocKy_Q07
ORDER BY TyLeLapDay DESC;
GO

/* Q08. Danh sach sinh vien cua mot lop tin chi */
DECLARE @MaLopTinChi_Q08 INT = 1;
SELECT
    SV.MaSinhVienCode, SV.HoTen, LSV.MaLopCode,
    DK.NgayDangKy, DK.TrangThai, DK.DiemTongKet
FROM dbo.DangKyTinChi AS DK
JOIN dbo.SinhVien AS SV ON SV.MaSinhVien = DK.MaSinhVien
JOIN dbo.LopSinhVien AS LSV ON LSV.MaLop = SV.MaLop
WHERE DK.MaLopTinChi = @MaLopTinChi_Q08
  AND DK.TrangThai = 'DANG_KY'
ORDER BY SV.MaSinhVienCode;
GO

/* Q09. Tong tin chi dang ky theo tung sinh vien trong mot hoc ky */
DECLARE @MaHocKy_Q09 INT = 1;
SELECT
    SV.MaSinhVienCode, SV.HoTen,
    dbo.fn_TongTinChiDangKy(SV.MaSinhVien, @MaHocKy_Q09) AS TongTinChiDangKy
FROM dbo.SinhVien AS SV
WHERE SV.TrangThai = N'HOAT_DONG'
ORDER BY TongTinChiDangKy DESC, SV.MaSinhVienCode;
GO

/* Q10. Xep hang sinh vien theo tong tin chi dang ky trong hoc ky (window function) */
DECLARE @MaHocKy_Q10 INT = 1;
WITH TongTinChi AS
(
    SELECT
        SV.MaSinhVien, SV.MaSinhVienCode, SV.HoTen,
        SUM(CONVERT(INT, HP.SoTinChi)) AS TongTinChi
    FROM dbo.SinhVien AS SV
    JOIN dbo.DangKyTinChi AS DK
        ON DK.MaSinhVien = SV.MaSinhVien
       AND DK.TrangThai = 'DANG_KY'
    JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
    JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
    WHERE LTC.MaHocKy = @MaHocKy_Q10
    GROUP BY SV.MaSinhVien, SV.MaSinhVienCode, SV.HoTen
)
SELECT
    MaSinhVienCode, HoTen, TongTinChi,
    DENSE_RANK() OVER (ORDER BY TongTinChi DESC) AS XepHang
FROM TongTinChi
ORDER BY XepHang, MaSinhVienCode;
GO

/* Q11. Hoa don chua thanh toan */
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

/* Q12. Tong tien da thu theo hoc ky */
SELECT
    HK.MaHocKy, HK.TenNamHoc, HK.TenHocKy,
    COUNT_BIG(TT.MaThanhToan) AS SoHoaDonDaThanhToan,
    SUM(TT.SoTien) AS TongTienDaThu
FROM dbo.ThanhToan AS TT
JOIN dbo.HoaDonHocPhi AS HD ON HD.MaHoaDon = TT.MaHoaDon
JOIN dbo.HocKy AS HK ON HK.MaHocKy = HD.MaHocKy
GROUP BY HK.MaHocKy, HK.TenNamHoc, HK.TenHocKy
ORDER BY HK.TenNamHoc DESC, HK.TenHocKy;
GO

/* Q13. Doi soat tong hoa don voi tong chi tiet */
SELECT
    HD.MaHoaDon, SV.MaSinhVienCode, HD.TongTien,
    COALESCE(SUM(CT.ThanhTien), 0) AS TongChiTiet,
    HD.TongTien - COALESCE(SUM(CT.ThanhTien), 0) AS ChenhLech
FROM dbo.HoaDonHocPhi AS HD
JOIN dbo.SinhVien AS SV ON SV.MaSinhVien = HD.MaSinhVien
LEFT JOIN dbo.ChiTietHoaDon AS CT ON CT.MaHoaDon = HD.MaHoaDon
GROUP BY HD.MaHoaDon, SV.MaSinhVienCode, HD.TongTien
HAVING HD.TongTien <> COALESCE(SUM(CT.ThanhTien), 0);
GO

/* Q14. Doanh thu hoc phi theo nhom hoc phan va hoc ky */
SELECT
    HK.TenNamHoc, HK.TenHocKy, HP.NhomHocPhan,
    SUM(CT.SoTinChiTinhPhi) AS TongTinChiTinhPhi,
    SUM(CT.ThanhTien) AS TongHocPhiTheoNhom
FROM dbo.ChiTietHoaDon AS CT
JOIN dbo.HoaDonHocPhi AS HD ON HD.MaHoaDon = CT.MaHoaDon
JOIN dbo.DangKyTinChi AS DK ON DK.MaDangKy = CT.MaDangKy
JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
JOIN dbo.HocKy AS HK ON HK.MaHocKy = HD.MaHocKy
GROUP BY HK.TenNamHoc, HK.TenHocKy, HP.NhomHocPhan
ORDER BY HK.TenNamHoc, HK.TenHocKy, HP.NhomHocPhan;
GO

/* Q15. CTE de quy liet ke chuoi hoc phan tien quyet cua mot hoc phan */
DECLARE @MaHocPhan_Q15 INT = 1;
WITH ChuoiTienQuyet AS
(
    SELECT
        HPTQ.MaHocPhan,
        HPTQ.MaHocPhanTienQuyet,
        1 AS CapDo,
        CAST(CONCAT(N'|', HPTQ.MaHocPhan, N'|', HPTQ.MaHocPhanTienQuyet, N'|') AS NVARCHAR(MAX)) AS DuongDan
    FROM dbo.HocPhanTienQuyet AS HPTQ
    WHERE HPTQ.MaHocPhan = @MaHocPhan_Q15

    UNION ALL

    SELECT
        CTPQ.MaHocPhan,
        TQ.MaHocPhanTienQuyet,
        CTPQ.CapDo + 1,
        CAST(CONCAT(CTPQ.DuongDan, TQ.MaHocPhanTienQuyet, N'|') AS NVARCHAR(MAX))
    FROM ChuoiTienQuyet AS CTPQ
    JOIN dbo.HocPhanTienQuyet AS TQ
        ON TQ.MaHocPhan = CTPQ.MaHocPhanTienQuyet
    WHERE CHARINDEX(CONCAT(N'|', TQ.MaHocPhanTienQuyet, N'|'), CTPQ.DuongDan) = 0
)
SELECT
    CTPQ.CapDo,
    HP.MaHocPhanCode AS HocPhan,
    HP.TenHocPhan,
    HPTQ.MaHocPhanCode AS HocPhanTienQuyet,
    HPTQ.TenHocPhan AS TenHocPhanTienQuyet
FROM ChuoiTienQuyet AS CTPQ
JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = CTPQ.MaHocPhan
JOIN dbo.HocPhan AS HPTQ ON HPTQ.MaHocPhan = CTPQ.MaHocPhanTienQuyet
ORDER BY CTPQ.CapDo, HPTQ.MaHocPhanCode
OPTION (MAXRECURSION 100);
GO

/* Q16. Danh sach hoc phan va so hoc phan tien quyet truc tiep */
SELECT
    HP.MaHocPhanCode, HP.TenHocPhan,
    COUNT(HPTQ.MaHocPhanTienQuyet) AS SoHocPhanTienQuyet
FROM dbo.HocPhan AS HP
LEFT JOIN dbo.HocPhanTienQuyet AS HPTQ ON HPTQ.MaHocPhan = HP.MaHocPhan
GROUP BY HP.MaHocPhanCode, HP.TenHocPhan
ORDER BY HP.MaHocPhanCode;
GO

/* Q17. Kiem tra trung lich phong hoc */
SELECT
    LH1.MaLichHoc AS LichA, LH2.MaLichHoc AS LichB,
    PH.MaPhongCode, LH1.Thu,
    LH1.GioBatDau AS BatDauA, LH1.GioKetThuc AS KetThucA,
    LH2.GioBatDau AS BatDauB, LH2.GioKetThuc AS KetThucB
FROM dbo.LichHoc AS LH1
JOIN dbo.LichHoc AS LH2
    ON LH1.MaLichHoc < LH2.MaLichHoc
   AND LH1.MaPhong = LH2.MaPhong
   AND LH1.Thu = LH2.Thu
   AND LH1.NgayBatDau <= LH2.NgayKetThuc
   AND LH2.NgayBatDau <= LH1.NgayKetThuc
   AND LH1.GioBatDau < LH2.GioKetThuc
   AND LH2.GioBatDau < LH1.GioKetThuc
JOIN dbo.PhongHoc AS PH ON PH.MaPhong = LH1.MaPhong;
GO

/* Q18. Kiem tra trung lich hoc cua sinh vien trong cac lop dang ky */
SELECT
    DK1.MaSinhVien,
    DK1.MaLopTinChi AS LopA, LH1.MaLichHoc AS LichA,
    DK2.MaLopTinChi AS LopB, LH2.MaLichHoc AS LichB,
    LH1.Thu, LH1.GioBatDau AS BatDauA, LH1.GioKetThuc AS KetThucA,
    LH2.GioBatDau AS BatDauB, LH2.GioKetThuc AS KetThucB
FROM dbo.DangKyTinChi AS DK1
JOIN dbo.DangKyTinChi AS DK2
    ON DK1.MaSinhVien = DK2.MaSinhVien
   AND DK1.MaLopTinChi < DK2.MaLopTinChi
   AND DK1.TrangThai = 'DANG_KY'
   AND DK2.TrangThai = 'DANG_KY'
JOIN dbo.LichHoc AS LH1 ON LH1.MaLopTinChi = DK1.MaLopTinChi
JOIN dbo.LichHoc AS LH2
    ON LH2.MaLopTinChi = DK2.MaLopTinChi
   AND LH1.Thu = LH2.Thu
   AND LH1.NgayBatDau <= LH2.NgayKetThuc
   AND LH2.NgayBatDau <= LH1.NgayKetThuc
   AND LH1.GioBatDau < LH2.GioKetThuc
   AND LH2.GioBatDau < LH1.GioKetThuc;
GO

/* Q19. Khoi luong giang day theo giang vien va hoc ky */
SELECT
    GV.MaGiangVienCode, GV.HoTen,
    HK.TenNamHoc, HK.TenHocKy,
    COUNT(DISTINCT LTC.MaLopTinChi) AS SoLopTinChi,
    COUNT(DISTINCT LTC.MaHocPhan) AS SoHocPhanPhuTrach
FROM dbo.GiangVien AS GV
JOIN dbo.LopTinChi AS LTC ON LTC.MaGiangVien = GV.MaGiangVien
JOIN dbo.HocKy AS HK ON HK.MaHocKy = LTC.MaHocKy
GROUP BY GV.MaGiangVienCode, GV.HoTen, HK.TenNamHoc, HK.TenHocKy
ORDER BY HK.TenNamHoc DESC, HK.TenHocKy, GV.MaGiangVienCode;
GO

/* Q20. Hoc phan bat buoc trong chuong trinh chua duoc mo lop trong hoc ky */
DECLARE @MaHocKy_Q20 INT = 1;
DECLARE @MaChuongTrinh_Q20 INT = 1;
SELECT
    HP.MaHocPhanCode, HP.TenHocPhan, HP.SoTinChi, HPC.HocKyDuKien
FROM dbo.HocPhanChuongTrinh AS HPC
JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = HPC.MaHocPhan
WHERE HPC.MaChuongTrinh = @MaChuongTrinh_Q20
  AND HPC.LoaiHocPhan = 'BAT_BUOC'
  AND NOT EXISTS
  (
      SELECT 1 FROM dbo.LopTinChi AS LTC
      WHERE LTC.MaHocPhan = HPC.MaHocPhan
        AND LTC.MaHocKy = @MaHocKy_Q20
  )
ORDER BY HPC.HocKyDuKien, HP.MaHocPhanCode;
GO

/* Q21. Sinh vien da dang ky tat ca hoc phan bat buoc duoc mo trong hoc ky (division / NOT EXISTS) */
DECLARE @MaHocKy_Q21 INT = 1;
DECLARE @MaChuongTrinh_Q21 INT = 1;
SELECT SV.MaSinhVien, SV.MaSinhVienCode, SV.HoTen
FROM dbo.SinhVien AS SV
JOIN dbo.LopSinhVien AS LSV ON LSV.MaLop = SV.MaLop
WHERE EXISTS
(
    SELECT 1 FROM dbo.ChuongTrinhHoc AS CTH
    WHERE CTH.MaChuongTrinh = @MaChuongTrinh_Q21
      AND CTH.MaChuongTrinh = LSV.MaChuongTrinh
)
AND NOT EXISTS
(
    SELECT 1
    FROM dbo.HocPhanChuongTrinh AS HPC
    WHERE HPC.MaChuongTrinh = @MaChuongTrinh_Q21
      AND HPC.LoaiHocPhan = 'BAT_BUOC'
      AND EXISTS
      (
          SELECT 1 FROM dbo.LopTinChi AS LTC
          WHERE LTC.MaHocPhan = HPC.MaHocPhan
            AND LTC.MaHocKy = @MaHocKy_Q21
      )
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.DangKyTinChi AS DK
          JOIN dbo.LopTinChi AS LTC2 ON LTC2.MaLopTinChi = DK.MaLopTinChi
          WHERE DK.MaSinhVien = SV.MaSinhVien
            AND DK.TrangThai = 'DANG_KY'
            AND LTC2.MaHocKy = @MaHocKy_Q21
            AND LTC2.MaHocPhan = HPC.MaHocPhan
      )
)
ORDER BY SV.MaSinhVienCode;
GO

/* Q22. Hoc phi du kien theo sinh vien trong mot hoc ky */
DECLARE @MaHocKy_Q22 INT = 1;
SELECT
    SV.MaSinhVienCode, SV.HoTen,
    dbo.fn_HocPhiDuKien(SV.MaSinhVien, @MaHocKy_Q22) AS HocPhiDuKien
FROM dbo.SinhVien AS SV
WHERE SV.TrangThai = N'HOAT_DONG'
ORDER BY HocPhiDuKien DESC, SV.MaSinhVienCode;
GO
