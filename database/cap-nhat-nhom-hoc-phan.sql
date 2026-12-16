/* =========================================================
   DU AN: QUAN LY DAO TAO TIN CHI
   MUC DICH: Bo sung HocPhan.NhomHocPhan cho database da tao
   LUU Y: Database hien tai chua co du lieu HocPhan.
          Neu da co du lieu, can phan nhom tung hoc phan truoc.
   ========================================================= */

USE QuanLyDaoTaoTinChi;
GO

IF COL_LENGTH('dbo.HocPhan', 'NhomHocPhan') IS NULL
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.HocPhan)
    BEGIN
        THROW 50001,
              N'Bang HocPhan da co du lieu. Hay phan nhom cac hoc phan hien co truoc khi them cot NOT NULL.',
              1;
    END;

    ALTER TABLE dbo.HocPhan
    ADD NhomHocPhan NVARCHAR(100) NOT NULL;
END;
GO

/* KIEM TRA COT VUA BO SUNG */
SELECT
    COLUMN_NAME AS TenCot,
    DATA_TYPE AS KieuDuLieu,
    IS_NULLABLE AS ChoPhepNULL
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'HocPhan'
  AND COLUMN_NAME = 'NhomHocPhan';
GO
