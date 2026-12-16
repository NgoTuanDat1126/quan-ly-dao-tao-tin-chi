/*
    TRIGGERS - QUAN LY DAO TAO TIN CHI
    Phu thuoc:
      - database/programmability/04-procedures-hoa-don-thanh-toan.sql
      - database/security/02-sql-server-audit-setup.sql (bat buoc cho trigger audit)
    Khong tao bang thu 20: su kien audit duoc ghi vao SQL Server Audit file.
*/
USE QuanLyDaoTaoTinChi;
GO

/* Trigger 1: audit lich su dang ky / huy / cap nhat diem.
   Payload chi chua ID, trang thai va diem; khong ghi ho ten, email, dien thoai. */
CREATE OR ALTER TRIGGER dbo.trg_DangKyTinChi_Audit
ON dbo.DangKyTinChi
WITH EXECUTE AS OWNER
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @AuditResult INT,
        @Action NVARCHAR(20),
        @Changes NVARCHAR(MAX),
        @Information NVARCHAR(4000);

    SET @Action =
        CASE
            WHEN EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted) THEN N'UPDATE'
            WHEN EXISTS (SELECT 1 FROM inserted) THEN N'INSERT'
            ELSE N'DELETE'
        END;

    SELECT @Changes =
    (
        SELECT
            COALESCE(I.MaDangKy, D.MaDangKy) AS MaDangKy,
            COALESCE(I.MaSinhVien, D.MaSinhVien) AS MaSinhVien,
            COALESCE(I.MaLopTinChi, D.MaLopTinChi) AS MaLopTinChi,
            D.TrangThai AS TrangThaiCu,
            I.TrangThai AS TrangThaiMoi,
            D.DiemTongKet AS DiemCu,
            I.DiemTongKet AS DiemMoi
        FROM inserted AS I
        FULL OUTER JOIN deleted AS D ON D.MaDangKy = I.MaDangKy
        FOR JSON PATH
    );

    /* sp_audit_write bi bo qua neu USER_DEFINED_AUDIT_GROUP chua duoc bat.
       Kiem tra database audit specification truoc khi ghi de tranh audit ao. */
    IF NOT EXISTS
    (
        SELECT 1
        FROM sys.database_audit_specifications AS S
        JOIN sys.database_audit_specification_details AS D
            ON D.database_specification_id = S.database_specification_id
        WHERE S.is_state_enabled = 1
          AND D.audit_action_name = N'USER_DEFINED_AUDIT_GROUP'
    )
        THROW 51200, N'Chua bat USER_DEFINED_AUDIT_GROUP; hay chay database/security/02-sql-server-audit-setup.sql truoc khi ghi dang ky.', 1;

    SET @Information = LEFT
    (
        CONCAT(
            N'Action=', @Action,
            N';OriginalLogin=', ORIGINAL_LOGIN(),
            N';DatabaseUser=', USER_NAME(),
            N';Application=', APP_NAME(),
            N';Changes=', COALESCE(@Changes, N'[]')
        ),
        4000
    );

    EXEC @AuditResult = sys.sp_audit_write
        @user_defined_event_id = 1201,
        @succeeded = 1,
        @user_defined_information = @Information;

    IF @AuditResult <> 0
        THROW 51201, N'Khong ghi duoc su kien audit dang ky tin chi.', 1;
END;
GO

/* Trigger 2: chi chap nhan thanh toan du 100% va mot lan.
   Sau khi ghi thanh cong, trigger cap nhat trang thai hoa don.
   Khong cho sua/xoa giao dich thanh toan; dieu chinh can quy trinh rieng. */
CREATE OR ALTER TRIGGER dbo.trg_ThanhToan_KiemTraVaKhoaGiaoDich
ON dbo.ThanhToan
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 51211, N'Giao dich thanh toan da ghi nhan khong duoc sua hoac xoa.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS I
        JOIN dbo.HoaDonHocPhi AS HD ON HD.MaHoaDon = I.MaHoaDon
        WHERE I.SoTien <> HD.TongTien
           OR HD.TrangThai <> N'CHUA_THANH_TOAN'
    )
        THROW 51212, N'Thanh toan phai bang dung tong tien va hoa don phai chua thanh toan.', 1;

    UPDATE HD
    SET TrangThai = N'DA_THANH_TOAN'
    FROM dbo.HoaDonHocPhi AS HD
    JOIN inserted AS I ON I.MaHoaDon = HD.MaHoaDon;
END;
GO
