IF DB_NAME() NOT LIKE N'QLTTC[_]QA[_]Migrate[_]%' THROW 53000,'QA database only',1;
GO
/*
    STORED PROCEDURES: DANG KY / HUY DANG KY TIN CHI
    Phu thuoc: schema 19 bang.
    Tien quyet: moi hoc phan tien quyet truc tiep phai co ket qua tong ket >= 4.00 o hoc ky truoc, dang ky chua huy. Nguong nay la quy tac mo phong da duoc nhom duyet.
*/


CREATE OR ALTER PROCEDURE dbo.sp_DangKyTinChi
    @MaTaiKhoan INT,
    @MaLopTinChi INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @MaSinhVien INT,
        @MaHocKy INT,
        @MaHocPhan INT,
        @NgayBatDauHocKy DATE,
        @MoDangKy DATE,
        @DongDangKy DATE,
        @TrangThaiLop NVARCHAR(30),
        @SiSoToiDa INT,
        @SiSoHienTai BIGINT,
        @LockResult INT,
        @LockResource NVARCHAR(255),
        @MaDangKyMoi INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaSinhVien = TK.MaSinhVien
        FROM dbo.TaiKhoan AS TK
        JOIN dbo.SinhVien AS SV ON SV.MaSinhVien = TK.MaSinhVien
        WHERE TK.MaTaiKhoan = @MaTaiKhoan
          AND TK.VaiTro = 'SINH_VIEN'
          AND TK.TrangThai = N'HOAT_DONG'
          AND SV.TrangThai = N'HOAT_DONG';

        IF @MaSinhVien IS NULL
            THROW 51001, N'Tai khoan khong hop le, khong phai tai khoan sinh vien hoat dong.', 1;

        SET @LockResource = CONCAT(N'SINHVIEN:', @MaSinhVien);

        EXEC @LockResult = sys.sp_getapplock
            @Resource = @LockResource,
            @LockMode = 'Exclusive',
            @LockOwner = 'Transaction',
            @LockTimeout = 10000;

        IF @LockResult < 0
            THROW 51002, N'Khong the lay khoa dong bo thao tac cho sinh vien.', 1;

        SELECT
            @MaHocKy = LTC.MaHocKy,
            @MaHocPhan = LTC.MaHocPhan,
            @NgayBatDauHocKy = HK.NgayBatDau,
            @MoDangKy = HK.MoDangKy,
            @DongDangKy = HK.DongDangKy,
            @TrangThaiLop = LTC.TrangThai,
            @SiSoToiDa = LTC.SiSoToiDa
        FROM dbo.LopTinChi AS LTC WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.HocKy AS HK ON HK.MaHocKy = LTC.MaHocKy
        WHERE LTC.MaLopTinChi = @MaLopTinChi;

        IF @MaHocKy IS NULL
            THROW 51003, N'Lop tin chi khong ton tai.', 1;

        SET @LockResource = CONCAT(N'LOPTINCHI:', @MaLopTinChi);

        EXEC @LockResult = sys.sp_getapplock
            @Resource = @LockResource,
            @LockMode = 'Exclusive',
            @LockOwner = 'Transaction',
            @LockTimeout = 10000;

        IF @LockResult < 0
            THROW 51009, N'Khong the lay khoa dong bo si so lop tin chi.', 1;

        IF @TrangThaiLop <> N'MO_DANG_KY'
            THROW 51004, N'Lop tin chi khong o trang thai mo dang ky.', 1;

        IF (@MoDangKy IS NOT NULL AND CAST(SYSDATETIME() AS DATE) < @MoDangKy)
           OR (@DongDangKy IS NOT NULL AND CAST(SYSDATETIME() AS DATE) > @DongDangKy)
            THROW 51005, N'Ngoai thoi gian dang ky cua hoc ky.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.DangKyTinChi
            WHERE MaSinhVien = @MaSinhVien
              AND MaLopTinChi = @MaLopTinChi
              AND TrangThai = 'DANG_KY'
        )
            THROW 51006, N'Sinh vien da dang ky lop tin chi nay.', 1;

        SELECT @SiSoHienTai = COUNT_BIG(*)
        FROM dbo.DangKyTinChi WITH (UPDLOCK, HOLDLOCK)
        WHERE MaLopTinChi = @MaLopTinChi
          AND TrangThai = 'DANG_KY';

        IF @SiSoHienTai >= @SiSoToiDa
            THROW 51007, N'Lop tin chi da het cho.', 1;

        /* Kiem tra trung lich cua sinh vien voi cac lop dang hoc. */
        IF EXISTS
        (
            SELECT 1
            FROM dbo.DangKyTinChi AS DK
            JOIN dbo.LopTinChi AS LTC_DA_DK ON LTC_DA_DK.MaLopTinChi = DK.MaLopTinChi
            JOIN dbo.LichHoc AS L1 ON L1.MaLopTinChi = LTC_DA_DK.MaLopTinChi
            JOIN dbo.LichHoc AS L2 ON L2.MaLopTinChi = @MaLopTinChi
            WHERE DK.MaSinhVien = @MaSinhVien
              AND DK.TrangThai = 'DANG_KY'
              AND L1.Thu = L2.Thu
              AND L1.NgayBatDau <= L2.NgayKetThuc
              AND L2.NgayBatDau <= L1.NgayKetThuc
              AND L1.GioBatDau < L2.GioKetThuc
              AND L2.GioBatDau < L1.GioKetThuc
        )
            THROW 51008, N'Lich hoc bi trung voi mot lop sinh vien da dang ky.', 1;

        /* Moi hoc phan tien quyet truc tiep phai da dat >= 4.00 o hoc ky truoc.
           Dang ky huy, diem NULL va ket qua cung hoc ky/tuong lai khong duoc tinh.
           Neu hoc lai, chi can it nhat mot ket qua hop le da dat. */
        IF EXISTS
        (
            SELECT 1
            FROM dbo.HocPhanTienQuyet AS TQ WITH (HOLDLOCK)
            WHERE TQ.MaHocPhan = @MaHocPhan
              AND NOT EXISTS
              (
                  SELECT 1
                  FROM dbo.DangKyTinChi AS DK WITH (HOLDLOCK)
                  JOIN dbo.LopTinChi AS LTC_TQ ON LTC_TQ.MaLopTinChi = DK.MaLopTinChi
                  JOIN dbo.HocKy AS HK_TQ ON HK_TQ.MaHocKy = LTC_TQ.MaHocKy
                  WHERE DK.MaSinhVien = @MaSinhVien
                    AND DK.TrangThai = 'DANG_KY'
                    AND DK.DiemTongKet >= 4.00
                    AND LTC_TQ.MaHocPhan = TQ.MaHocPhanTienQuyet
                    AND HK_TQ.NgayKetThuc < @NgayBatDauHocKy
                    AND HK_TQ.NgayKetThuc <= CAST(SYSDATETIME() AS DATE)
              )
        )
            THROW 51010, N'Sinh vien chua dat day du cac hoc phan tien quyet.', 1;

        INSERT INTO dbo.DangKyTinChi(MaSinhVien, MaLopTinChi, TrangThai)
        VALUES (@MaSinhVien, @MaLopTinChi, 'DANG_KY');

        SET @MaDangKyMoi = CONVERT(INT, SCOPE_IDENTITY());

        COMMIT TRANSACTION;

        SELECT @MaDangKyMoi AS MaDangKy, N'DANG_KY' AS TrangThai;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_HuyDangKyTinChi
    @MaTaiKhoan INT,
    @MaDangKy INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @MaSinhVien INT,
        @MaSinhVienDangKy INT,
        @MaHocKy INT,
        @HanHuy DATE,
        @LockResult INT,
        @LockResource NVARCHAR(255);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaSinhVien = TK.MaSinhVien
        FROM dbo.TaiKhoan AS TK
        WHERE TK.MaTaiKhoan = @MaTaiKhoan
          AND TK.VaiTro = 'SINH_VIEN'
          AND TK.TrangThai = N'HOAT_DONG';

        IF @MaSinhVien IS NULL
            THROW 51011, N'Tai khoan khong phai tai khoan sinh vien hoat dong.', 1;

        SET @LockResource = CONCAT(N'SINHVIEN:', @MaSinhVien);

        EXEC @LockResult = sys.sp_getapplock
            @Resource = @LockResource,
            @LockMode = 'Exclusive',
            @LockOwner = 'Transaction',
            @LockTimeout = 10000;

        IF @LockResult < 0
            THROW 51012, N'Khong the lay khoa dong bo thao tac cho sinh vien.', 1;

        SELECT
            @MaSinhVienDangKy = DK.MaSinhVien,
            @MaHocKy = LTC.MaHocKy,
            @HanHuy = HK.HanHuy
        FROM dbo.DangKyTinChi AS DK WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
        JOIN dbo.HocKy AS HK ON HK.MaHocKy = LTC.MaHocKy
        WHERE DK.MaDangKy = @MaDangKy
          AND DK.TrangThai = 'DANG_KY';

        IF @MaSinhVienDangKy IS NULL OR @MaSinhVienDangKy <> @MaSinhVien
            THROW 51013, N'Khong tim thay dang ky dang hoat dong cua tai khoan nay.', 1;

        IF @HanHuy IS NOT NULL AND CAST(SYSDATETIME() AS DATE) > @HanHuy
            THROW 51014, N'Da qua han huy dang ky cua hoc ky.', 1;

        IF EXISTS (SELECT 1 FROM dbo.ChiTietHoaDon WHERE MaDangKy = @MaDangKy)
            THROW 51015, N'Dang ky da duoc dua vao hoa don; can xu ly dieu chinh rieng, khong tu dong sua hoa don.', 1;

        UPDATE dbo.DangKyTinChi
        SET TrangThai = 'HUY'
        WHERE MaDangKy = @MaDangKy
          AND MaSinhVien = @MaSinhVien
          AND TrangThai = 'DANG_KY';

        IF @@ROWCOUNT <> 1
            THROW 51016, N'Khong the cap nhat trang thai dang ky.', 1;

        COMMIT TRANSACTION;

        SELECT @MaDangKy AS MaDangKy, 'HUY' AS TrangThai;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

