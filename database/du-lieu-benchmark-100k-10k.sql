/*
    SINH DU LIEU LON PHUC VU KIEM THU / DO HIEU NANG
    Database: QuanLyDaoTaoTinChi (SQL Server)
    Muc tieu:
      - 100.000 sinh vien (bang du lieu chu, vuot moc 100.000 ban ghi).
      - 10.000 dang ky tin chi (bang giao dich chinh).
    An toan:
      - Khong xoa / truncate / sua du lieu cu.
      - Ma du lieu co tien to SVSEED va lop SEED-BENCH de de nhan dien.
      - Chay sau schema + du-lieu-mau.sql.
      - Nen chay tren DATABASE THU NGHIEM da backup.
      - Neu trigger audit da duoc bat, can dam bao SQL Server Audit hoat dong truoc khi insert DangKyTinChi.
    Luu y nghiep vu:
      - Tao 286 lop tin chi benchmark, moi lop toi da 35 SV.
      - 10.000 dang ky duoc phan bo toi da 35 SV/lop (khong vuot si so).
      - Cac lop benchmark khong tao lich hoc, tranh tao xung dot lich gia.
      - Khong tao TaiKhoan cho 100.000 SV de tranh tao tai khoan demo hang loat.
*/
USE QuanLyDaoTaoTinChi;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

/* Kiem tra dieu kien nen */
IF OBJECT_ID(N'dbo.SinhVien', N'U') IS NULL
   OR OBJECT_ID(N'dbo.LopSinhVien', N'U') IS NULL
   OR OBJECT_ID(N'dbo.LopTinChi', N'U') IS NULL
   OR OBJECT_ID(N'dbo.DangKyTinChi', N'U') IS NULL
    THROW 52001, N'Chua co day du schema 19 bang. Hay tao schema truoc.', 1;
GO

DECLARE @MaLopSinhVien INT =
(
    SELECT TOP (1) MaLop
    FROM dbo.LopSinhVien
    WHERE MaLopCode = 'D25PM01'
);
DECLARE @MaHocPhan INT =
(
    SELECT TOP (1) MaHocPhan
    FROM dbo.HocPhan
    ORDER BY MaHocPhan
);
DECLARE @MaHocKy INT =
(
    SELECT TOP (1) MaHocKy
    FROM dbo.HocKy
    ORDER BY MaHocKy
);
DECLARE @MaGiangVien INT =
(
    SELECT TOP (1) MaGiangVien
    FROM dbo.GiangVien
    ORDER BY MaGiangVien
);

IF @MaLopSinhVien IS NULL OR @MaHocPhan IS NULL
   OR @MaHocKy IS NULL OR @MaGiangVien IS NULL
    THROW 52002, N'Thieu du lieu nen. Hay chay database/du-lieu-mau.sql truoc.', 1;

/* Tao bang so tam 1..100000, khong phu thuoc IDENTITY hien co. */
IF OBJECT_ID('tempdb..#Numbers') IS NOT NULL DROP TABLE #Numbers;
;WITH
E1(N) AS (SELECT 1 FROM (VALUES(1),(1),(1),(1),(1),(1),(1),(1),(1),(1)) V(N)),
E2(N) AS (SELECT 1 FROM E1 A CROSS JOIN E1 B),
E4(N) AS (SELECT 1 FROM E2 A CROSS JOIN E2 B),
E6(N) AS (SELECT 1 FROM E4 A CROSS JOIN E2 B),
Nums AS
(
    SELECT TOP (100000)
        CONVERT(INT, ROW_NUMBER() OVER (ORDER BY (SELECT NULL))) AS N
    FROM E6
)
SELECT N INTO #Numbers FROM Nums;

IF (SELECT COUNT(*) FROM #Numbers) <> 100000
    THROW 52003, N'Khong tao duoc tap so 100.000 dong.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    /* 1. Tao 100.000 sinh vien mau; INSERT chi bo sung ma chua ton tai. */
    INSERT INTO dbo.SinhVien
        (MaLop, MaSinhVienCode, HoTen, NgaySinh, GioiTinh,
         Email, SoDienThoai, DiaChi, TrangThai)
    SELECT
        @MaLopSinhVien,
        CONCAT('SVSEED', RIGHT('000000' + CONVERT(VARCHAR(6), N.N), 6)),
        CONCAT(
            CASE N.N % 8
                WHEN 0 THEN N'Nguyễn' WHEN 1 THEN N'Trần'
                WHEN 2 THEN N'Lê' WHEN 3 THEN N'Phạm'
                WHEN 4 THEN N'Hoàng' WHEN 5 THEN N'Vũ'
                WHEN 6 THEN N'Đặng' ELSE N'Bùi' END,
            N' ',
            CASE N.N % 10
                WHEN 0 THEN N'Minh' WHEN 1 THEN N'Thu'
                WHEN 2 THEN N'Quốc' WHEN 3 THEN N'Ngọc'
                WHEN 4 THEN N'Hoàng' WHEN 5 THEN N'Thanh'
                WHEN 6 THEN N'Gia' WHEN 7 THEN N'Phương'
                WHEN 8 THEN N'Đức' ELSE N'Khánh' END,
            N' ',
            CASE N.N % 12
                WHEN 0 THEN N'An' WHEN 1 THEN N'Bình'
                WHEN 2 THEN N'Châu' WHEN 3 THEN N'Dũng'
                WHEN 4 THEN N'Giang' WHEN 5 THEN N'Hà'
                WHEN 6 THEN N'Khoa' WHEN 7 THEN N'Linh'
                WHEN 8 THEN N'Mai' WHEN 9 THEN N'Nam'
                WHEN 10 THEN N'Phúc' ELSE N'Trang' END
        ),
        DATEADD(DAY, -((N.N * 17) % 4000), CONVERT(DATE, '2007-01-01')),
        CASE WHEN N.N % 2 = 0 THEN N'Nam' ELSE N'Nữ' END,
        CONCAT('svseed', RIGHT('000000' + CONVERT(VARCHAR(6), N.N), 6), '@example.edu.vn'),
        CONCAT('09', RIGHT('000000000' + CONVERT(VARCHAR(9), N.N), 9)),
        CASE N.N % 6
            WHEN 0 THEN N'Hà Nội' WHEN 1 THEN N'Bắc Ninh'
            WHEN 2 THEN N'Hải Phòng' WHEN 3 THEN N'Hưng Yên'
            WHEN 4 THEN N'Nam Định' ELSE N'Thái Bình' END,
        N'HOAT_DONG'
    FROM #Numbers AS N
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.SinhVien AS SV
        WHERE SV.MaSinhVienCode =
            CONCAT('SVSEED', RIGHT('000000' + CONVERT(VARCHAR(6), N.N), 6))
    );

    /* 2. Tao 286 lop benchmark, suc chua 35; idempotent theo MaNhom. */
    INSERT INTO dbo.LopTinChi
        (MaHocPhan, MaHocKy, MaGiangVien, MaNhom, SiSoToiDa, TrangThai)
    SELECT
        @MaHocPhan, @MaHocKy, @MaGiangVien,
        CONCAT('SEED-BENCH-', RIGHT('0000' + CONVERT(VARCHAR(4), N.N), 4)),
        35, N'MO_DANG_KY'
    FROM #Numbers AS N
    WHERE N.N <= 286
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.LopTinChi AS LTC
          WHERE LTC.MaHocPhan = @MaHocPhan
            AND LTC.MaHocKy = @MaHocKy
            AND LTC.MaNhom =
                CONCAT('SEED-BENCH-', RIGHT('0000' + CONVERT(VARCHAR(4), N.N), 4))
      );

    /* 3. Tao tap cap SinhVien - LopTinChi benchmark.
          Materialize truoc de tranh tinh lai ROW_NUMBER cho tung dot insert. */
    IF OBJECT_ID('tempdb..#BenchmarkPairs') IS NOT NULL DROP TABLE #BenchmarkPairs;

    ;WITH StudentSet AS
    (
        SELECT
            SV.MaSinhVien,
            CONVERT(INT, ROW_NUMBER() OVER (ORDER BY SV.MaSinhVienCode)) AS RN
        FROM dbo.SinhVien AS SV
        WHERE SV.MaSinhVienCode LIKE 'SVSEED%'
          AND TRY_CONVERT(INT, RIGHT(SV.MaSinhVienCode, 6)) BETWEEN 1 AND 10000
    ),
    SectionSet AS
    (
        SELECT
            LTC.MaLopTinChi,
            CONVERT(INT, ROW_NUMBER() OVER (ORDER BY LTC.MaNhom)) AS RN
        FROM dbo.LopTinChi AS LTC
        WHERE LTC.MaHocPhan = @MaHocPhan
          AND LTC.MaHocKy = @MaHocKy
          AND LTC.MaNhom LIKE 'SEED-BENCH-%'
    )
    SELECT
        CONVERT(INT, ROW_NUMBER() OVER (ORDER BY S.RN)) AS BatchRow,
        S.MaSinhVien,
        C.MaLopTinChi
    INTO #BenchmarkPairs
    FROM StudentSet AS S
    JOIN SectionSet AS C
      ON C.RN = ((S.RN - 1) / 35) + 1
    WHERE S.RN <= 10000;

    IF (SELECT COUNT(*) FROM #BenchmarkPairs) <> 10000
        THROW 52004, N'Khong tao du 10.000 cap sinh vien - lop benchmark.', 1;

    /* Trigger audit gioi han UserDefinedInformation 4.000 ky tu.
       Moi INSERT chi gom 5 dong, tao mot audit event nho, tranh cat JSON. */
    DECLARE @BatchStart INT = 1;
    DECLARE @BatchSize INT = 5;

    WHILE @BatchStart <= 10000
    BEGIN
        INSERT INTO dbo.DangKyTinChi(MaSinhVien, MaLopTinChi, TrangThai)
        SELECT P.MaSinhVien, P.MaLopTinChi, 'DANG_KY'
        FROM #BenchmarkPairs AS P
        WHERE P.BatchRow BETWEEN @BatchStart AND (@BatchStart + @BatchSize - 1)
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.DangKyTinChi AS DK
              WHERE DK.MaSinhVien = P.MaSinhVien
                AND DK.MaLopTinChi = P.MaLopTinChi
                AND DK.TrangThai = 'DANG_KY'
          );

        SET @BatchStart += @BatchSize;
    END;

    COMMIT TRANSACTION;
    PRINT N'Hoan tat bo sung du lieu benchmark.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/* 4. KIEM DEM SAU KHI CHAY - phai doc ket qua, khong tu dong tuyen bo da dat. */
SELECT N'SinhVien tong' AS HangMuc, COUNT_BIG(*) AS SoLuong
FROM dbo.SinhVien
UNION ALL
SELECT N'SinhVien benchmark SVSEED', COUNT_BIG(*)
FROM dbo.SinhVien
WHERE MaSinhVienCode LIKE 'SVSEED%'
UNION ALL
SELECT N'DangKyTinChi benchmark dang ky', COUNT_BIG(*)
FROM dbo.DangKyTinChi AS DK
JOIN dbo.SinhVien AS SV ON SV.MaSinhVien = DK.MaSinhVien
JOIN dbo.LopTinChi AS LTC ON LTC.MaLopTinChi = DK.MaLopTinChi
WHERE SV.MaSinhVienCode LIKE 'SVSEED%'
  AND LTC.MaNhom LIKE 'SEED-BENCH-%'
  AND DK.TrangThai = 'DANG_KY'
UNION ALL
SELECT N'Lop tin chi benchmark', COUNT_BIG(*)
FROM dbo.LopTinChi
WHERE MaNhom LIKE 'SEED-BENCH-%';

GO

/* 5. KIEM TRA SI SO: khong lop benchmark nao duoc vuot 35. */
SELECT LTC.MaNhom, LTC.SiSoToiDa, COUNT_BIG(DK.MaDangKy) AS SiSoDangKy
FROM dbo.LopTinChi AS LTC
LEFT JOIN dbo.DangKyTinChi AS DK
  ON DK.MaLopTinChi = LTC.MaLopTinChi
 AND DK.TrangThai = 'DANG_KY'
WHERE LTC.MaNhom LIKE 'SEED-BENCH-%'
GROUP BY LTC.MaNhom, LTC.SiSoToiDa
HAVING COUNT_BIG(DK.MaDangKy) > LTC.SiSoToiDa;
GO
