/*
    TRIGGERS BAO VE TINH TOAN VEN HOA DON
    Khong them bang moi, giu nguyen ERD 19 bang.
    Trigger audit can bang audit rieng: de xuat cho phe duyet sau.
*/
USE QuanLyDaoTaoTinChi;
GO

/* 1. Kiem tra chi tiet hoa don thuoc dung sinh vien va hoc ky.
      Tu dong tinh lai TongTien theo cac dong chi tiet bi tac dong.
      Khong cho sua chi tiet neu hoa don da thanh toan. */
CREATE OR ALTER TRIGGER dbo.trg_ChiTietHoaDon_KiemTraVaTinhTong
ON dbo.ChiTietHoaDon
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @HoaDonBiTacDong TABLE (MaHoaDon INT PRIMARY KEY);

    INSERT INTO @HoaDonBiTacDong(MaHoaDon)
    SELECT MaHoaDon FROM inserted
    UNION
    SELECT MaHoaDon FROM deleted;

    IF EXISTS
    (
        SELECT 1
        FROM @HoaDonBiTacDong AS A
        JOIN dbo.HoaDonHocPhi AS HD ON HD.MaHoaDon = A.MaHoaDon
        WHERE HD.TrangThai = N'DA_THANH_TOAN'
    )
    BEGIN
        THROW 51201, N'Khong duoc thay doi chi tiet hoa don da thanh toan.', 1;
    END;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS I
        JOIN dbo.HoaDonHocPhi AS HD ON HD.MaHoaDon = I.MaHoaDon
        JOIN dbo.DangKyTinChi AS DK ON DK.MaDangKy = I.MaDangKy
        JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
        WHERE HD.MaSinhVien <> DK.MaSinhVien
           OR HD.MaHocKy <> LTC.MaHocKy
    )
    BEGIN
        THROW 51202, N'Dong chi tiet hoa don phai thuoc dung sinh vien va hoc ky cua hoa don.', 1;
    END;

    UPDATE HD
    SET TongTien = COALESCE(T.TongChiTiet, 0)
    FROM dbo.HoaDonHocPhi AS HD
    JOIN @HoaDonBiTacDong AS A ON A.MaHoaDon = HD.MaHoaDon
    OUTER APPLY
    (
        SELECT SUM(CT.ThanhTien) AS TongChiTiet
        FROM dbo.ChiTietHoaDon AS CT
        WHERE CT.MaHoaDon = HD.MaHoaDon
    ) AS T;
END;
GO

/* 2. Khong cho xoa/sua hoa don da thanh toan.
      Viec xoa hoa don chua thanh toan van bi FK/quan ly nghiep vu rang buoc. */
CREATE OR ALTER TRIGGER dbo.trg_HoaDonHocPhi_BaoVeHoaDonDaThanhToan
ON dbo.HoaDonHocPhi
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM deleted AS D
        WHERE D.TrangThai = N'DA_THANH_TOAN'
    )
    BEGIN
        THROW 51203, N'Khong duoc sua hoac xoa hoa don da thanh toan.', 1;
    END;
END;
GO

/* 3. Kiem tra thanh toan khop tong tien va hoa don chua thanh toan.
      Trigger nay la lop bao ve them; procedure van la giao dien ghi chinh. */
CREATE OR ALTER TRIGGER dbo.trg_ThanhToan_KiemTraSoTien
ON dbo.ThanhToan
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS I
        JOIN dbo.HoaDonHocPhi AS HD ON HD.MaHoaDon = I.MaHoaDon
        WHERE I.SoTien <> HD.TongTien
           OR HD.TrangThai <> N'CHUA_THANH_TOAN'
    )
    BEGIN
        THROW 51204, N'Thanh toan phai bang tong tien va hoa don phai chua thanh toan.', 1;
    END;
END;
GO
