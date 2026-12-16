/*
    FUNCTIONS - QUAN LY DAO TAO TIN CHI
    Luu y:
    - fn_TongTinChiDangKy chi tinh tong tin chi cua cac dang ky DANG_KY.
    - fn_HocPhiDuKien tinh theo don gia hien tai; khong dung de tinh lai hoa don da phat hanh.
    - fn_HocPhiDuKien tra NULL neu co hoc phan chua duoc khai bao don gia.
*/
USE QuanLyDaoTaoTinChi;
GO

CREATE OR ALTER FUNCTION dbo.fn_TongTinChiDangKy
(
    @MaSinhVien INT,
    @MaHocKy INT
)
RETURNS INT
AS
BEGIN
    DECLARE @TongTinChi INT;

    SELECT @TongTinChi = COALESCE(SUM(CONVERT(INT, HP.SoTinChi)), 0)
    FROM dbo.DangKyTinChi AS DK
    JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
    JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
    WHERE DK.MaSinhVien = @MaSinhVien
      AND LTC.MaHocKy = @MaHocKy
      AND DK.TrangThai = 'DANG_KY';

    RETURN @TongTinChi;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_HocPhiDuKien
(
    @MaSinhVien INT,
    @MaHocKy INT
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @TongHocPhi DECIMAL(12,2);

    IF EXISTS
    (
        SELECT 1
        FROM dbo.DangKyTinChi AS DK
        JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
        JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
        LEFT JOIN dbo.DonGiaHocPhi AS DG
            ON DG.MaHocKy = LTC.MaHocKy
           AND DG.NhomHocPhan = HP.NhomHocPhan
        WHERE DK.MaSinhVien = @MaSinhVien
          AND LTC.MaHocKy = @MaHocKy
          AND DK.TrangThai = 'DANG_KY'
          AND DG.MaDonGia IS NULL
    )
        RETURN NULL;

    SELECT @TongHocPhi = COALESCE(
        SUM(CONVERT(DECIMAL(12,2), HP.SoTinChi) * DG.DonGia), 0
    )
    FROM dbo.DangKyTinChi AS DK
    JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
    JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
    JOIN dbo.DonGiaHocPhi AS DG
        ON DG.MaHocKy = LTC.MaHocKy
       AND DG.NhomHocPhan = HP.NhomHocPhan
    WHERE DK.MaSinhVien = @MaSinhVien
      AND LTC.MaHocKy = @MaHocKy
      AND DK.TrangThai = 'DANG_KY';

    RETURN @TongHocPhi;
END;
GO

/* Kiem tra nhanh - thay MaSinhVien/MaHocKy bang ID ton tai */
SELECT
    SV.MaSinhVien,
    HK.MaHocKy,
    dbo.fn_TongTinChiDangKy(SV.MaSinhVien, HK.MaHocKy) AS TongTinChiDangKy,
    dbo.fn_HocPhiDuKien(SV.MaSinhVien, HK.MaHocKy) AS HocPhiDuKien
FROM dbo.SinhVien AS SV
CROSS JOIN dbo.HocKy AS HK;
GO
