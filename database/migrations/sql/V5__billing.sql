IF DB_NAME() NOT LIKE N'QLTTC[_]QA[_]Migrate[_]%' THROW 53000,'QA database only',1;
GO
/*
    STORED PROCEDURES: LAP HOA DON / GHI NHAN THANH TOAN
    Quy tac:
    - Moi sinh vien toi da mot hoa don trong mot hoc ky (UNIQUE trong schema).
    - Hoa don chup snapshot so tin chi va don gia tai thoi diem lap.
    - Thanh toan mot lan, du toan bo tong tien; khong ho tro thanh toan tung phan.
    - Khong tu dong sua hoa don da lap khi dang ky thay doi.
*/


CREATE OR ALTER PROCEDURE dbo.sp_LapHoaDonHocPhi
    @MaSinhVien INT,
    @MaHocKy INT,
    @MaTaiKhoanLap INT,
    @HanThanhToan DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @MaHoaDon INT,
        @TongTien DECIMAL(12,2),
        @SoDangKy BIGINT,
        @LockResult INT,
        @LockResource NVARCHAR(255);

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.SinhVien WHERE MaSinhVien = @MaSinhVien)
            THROW 51101, N'Sinh vien khong ton tai.', 1;

        IF NOT EXISTS
        (
            SELECT 1 FROM dbo.TaiKhoan
            WHERE MaTaiKhoan = @MaTaiKhoanLap
              AND TrangThai = N'HOAT_DONG'
        )
            THROW 51102, N'Tai khoan lap hoa don khong ton tai hoac khong hoat dong.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.HocKy WHERE MaHocKy = @MaHocKy)
            THROW 51103, N'Hoc ky khong ton tai.', 1;

        SET @LockResource = CONCAT(N'SINHVIEN:', @MaSinhVien);

        EXEC @LockResult = sys.sp_getapplock
            @Resource = @LockResource,
            @LockMode = 'Exclusive',
            @LockOwner = 'Transaction',
            @LockTimeout = 10000;

        IF @LockResult < 0
            THROW 51104, N'Khong the khoa thao tac cua sinh vien de lap hoa don.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.HoaDonHocPhi WITH (UPDLOCK, HOLDLOCK)
            WHERE MaSinhVien = @MaSinhVien
              AND MaHocKy = @MaHocKy
        )
            THROW 51105, N'Sinh vien da co hoa don hoc phi trong hoc ky nay.', 1;

        SELECT @SoDangKy = COUNT_BIG(*)
        FROM dbo.DangKyTinChi AS DK WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
        WHERE DK.MaSinhVien = @MaSinhVien
          AND LTC.MaHocKy = @MaHocKy
          AND DK.TrangThai = 'DANG_KY';

        IF @SoDangKy = 0
            THROW 51106, N'Sinh vien khong co dang ky dang hoat dong trong hoc ky.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.DangKyTinChi AS DK WITH (UPDLOCK, HOLDLOCK)
            JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
            JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
            LEFT JOIN dbo.DonGiaHocPhi AS DG WITH (UPDLOCK, HOLDLOCK)
                ON DG.MaHocKy = LTC.MaHocKy
               AND DG.NhomHocPhan = HP.NhomHocPhan
            WHERE DK.MaSinhVien = @MaSinhVien
              AND LTC.MaHocKy = @MaHocKy
              AND DK.TrangThai = 'DANG_KY'
              AND DG.MaDonGia IS NULL
        )
            THROW 51107, N'Thieu don gia hoc phi cho it nhat mot nhom hoc phan.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.DangKyTinChi AS DK WITH (UPDLOCK, HOLDLOCK)
            JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
            WHERE DK.MaSinhVien = @MaSinhVien
              AND LTC.MaHocKy = @MaHocKy
              AND DK.TrangThai = 'DANG_KY'
              AND EXISTS (SELECT 1 FROM dbo.ChiTietHoaDon CT WHERE CT.MaDangKy = DK.MaDangKy)
        )
            THROW 51108, N'Mot dang ky dang hoat dong da duoc dua vao hoa don khac.', 1;

        SELECT @TongTien = SUM(CONVERT(DECIMAL(12,2), HP.SoTinChi) * DG.DonGia)
        FROM dbo.DangKyTinChi AS DK WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
        JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
        JOIN dbo.DonGiaHocPhi AS DG WITH (UPDLOCK, HOLDLOCK)
            ON DG.MaHocKy = LTC.MaHocKy
           AND DG.NhomHocPhan = HP.NhomHocPhan
        WHERE DK.MaSinhVien = @MaSinhVien
          AND LTC.MaHocKy = @MaHocKy
          AND DK.TrangThai = 'DANG_KY';

        IF @TongTien IS NULL
            THROW 51109, N'Khong tinh duoc tong tien hoa don.', 1;

        IF @TongTien <= 0
            THROW 51110, N'Tong tien phai lon hon 0 theo rang buoc thanh toan hien tai; can xac nhan chinh sach mien phi truoc khi lap hoa don 0 dong.', 1;

        INSERT INTO dbo.HoaDonHocPhi
            (MaSinhVien, MaHocKy, MaTaiKhoanLap, HanThanhToan, TongTien, TrangThai)
        VALUES
            (@MaSinhVien, @MaHocKy, @MaTaiKhoanLap, @HanThanhToan, @TongTien, N'CHUA_THANH_TOAN');

        SET @MaHoaDon = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO dbo.ChiTietHoaDon
            (MaHoaDon, MaDangKy, SoTinChiTinhPhi, DonGiaApDung, ThanhTien)
        SELECT
            @MaHoaDon,
            DK.MaDangKy,
            HP.SoTinChi,
            DG.DonGia,
            CONVERT(DECIMAL(12,2), HP.SoTinChi * DG.DonGia)
        FROM dbo.DangKyTinChi AS DK WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
        JOIN dbo.HocPhan AS HP ON HP.MaHocPhan = LTC.MaHocPhan
        JOIN dbo.DonGiaHocPhi AS DG WITH (UPDLOCK, HOLDLOCK)
            ON DG.MaHocKy = LTC.MaHocKy
           AND DG.NhomHocPhan = HP.NhomHocPhan
        WHERE DK.MaSinhVien = @MaSinhVien
          AND LTC.MaHocKy = @MaHocKy
          AND DK.TrangThai = 'DANG_KY';

        COMMIT TRANSACTION;

        SELECT @MaHoaDon AS MaHoaDon, @TongTien AS TongTien, N'CHUA_THANH_TOAN' AS TrangThai;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ThanhToanHoaDonHocPhi
    @MaHoaDon INT,
    @SoTien DECIMAL(12,2),
    @PhuongThuc NVARCHAR(50),
    @GhiChu NVARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @TongTien DECIMAL(12,2),
        @TrangThai NVARCHAR(30);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @TongTien = TongTien,
            @TrangThai = TrangThai
        FROM dbo.HoaDonHocPhi WITH (UPDLOCK, HOLDLOCK)
        WHERE MaHoaDon = @MaHoaDon;

        IF @TongTien IS NULL
            THROW 51111, N'Hoa don khong ton tai.', 1;

        IF @TrangThai <> N'CHUA_THANH_TOAN'
            THROW 51112, N'Hoa don khong o trang thai chua thanh toan.', 1;

        IF @SoTien IS NULL OR @SoTien <= 0
            THROW 51113, N'So tien thanh toan phai lon hon 0.', 1;

        IF @SoTien <> @TongTien
            THROW 51114, N'Chi chap nhan thanh toan mot lan bang dung tong tien hoa don.', 1;

        IF NULLIF(LTRIM(RTRIM(@PhuongThuc)), N'') IS NULL
            THROW 51115, N'Phuong thuc thanh toan khong duoc de trong.', 1;

        IF EXISTS (SELECT 1 FROM dbo.ThanhToan WITH (UPDLOCK, HOLDLOCK) WHERE MaHoaDon = @MaHoaDon)
            THROW 51116, N'Hoa don da co giao dich thanh toan.', 1;

        INSERT INTO dbo.ThanhToan(MaHoaDon, SoTien, PhuongThuc, GhiChu)
        VALUES (@MaHoaDon, @SoTien, @PhuongThuc, @GhiChu);

        /* Trigger trg_ThanhToan_KiemTraVaKhoaGiaoDich se doi trang thai hoa don
           thanh DA_THANH_TOAN sau khi xac nhan so tien thanh toan bang tong tien. */
        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.HoaDonHocPhi
            WHERE MaHoaDon = @MaHoaDon
              AND TrangThai = N'DA_THANH_TOAN'
        )
            THROW 51117, N'Trigger thanh toan chua cap nhat trang thai hoa don; kiem tra trigger va SQL Server Audit.', 1;

        COMMIT TRANSACTION;

        SELECT @MaHoaDon AS MaHoaDon, @SoTien AS SoTien, N'DA_THANH_TOAN' AS TrangThai;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

