/*
    CAU HINH SQL SERVER AUDIT CHO SU KIEN TU DUNG
    Chay bang tai khoan co quyen quan tri SQL Server va quyen thay doi audit.
    QUAN TRONG:
      - Tao truoc thu muc audit tren may chu SQL Server.
      - Tai khoan dich vu SQL Server phai co quyen ghi vao thu muc do.
      - Doi @AuditFilePath thanh duong dan that tren may chu truoc khi chay.
      - Khong chay neu chua duoc cap quyen quan tri; hoi nguoi quan tri CSDL.
*/
USE master;
GO

DECLARE @AuditFilePath NVARCHAR(260) = N'C:\SQLServerAudit\';
DECLARE @CreateAuditSql NVARCHAR(MAX);

IF @AuditFilePath = N'C:\SQLServerAudit\'
    PRINT N'Kiem tra va thay duong dan audit neu may chu khong dung C:\SQLServerAudit\.';

IF NOT EXISTS
(
    SELECT 1 FROM sys.server_audits
    WHERE name = N'Audit_QuanLyDaoTaoTinChi'
)
BEGIN
    SET @CreateAuditSql =
        N'CREATE SERVER AUDIT [Audit_QuanLyDaoTaoTinChi] ' +
        N'TO FILE (FILEPATH = N''' + REPLACE(@AuditFilePath, N'''', N'''''') +
        N''', MAXSIZE = 100 MB, MAX_ROLLOVER_FILES = 10, RESERVE_DISK_SPACE = OFF);';
    EXEC sys.sp_executesql @CreateAuditSql;
END;
GO

ALTER SERVER AUDIT [Audit_QuanLyDaoTaoTinChi]
WITH (STATE = ON);
GO

USE QuanLyDaoTaoTinChi;
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.database_audit_specifications
    WHERE name = N'DBSpec_QuanLyDaoTaoTinChi_UserDefined'
)
BEGIN
    CREATE DATABASE AUDIT SPECIFICATION [DBSpec_QuanLyDaoTaoTinChi_UserDefined]
    FOR SERVER AUDIT [Audit_QuanLyDaoTaoTinChi]
    ADD (USER_DEFINED_AUDIT_GROUP);
END
ELSE IF NOT EXISTS
(
    SELECT 1
    FROM sys.database_audit_specifications AS S
    JOIN sys.database_audit_specification_details AS D
        ON D.database_specification_id = S.database_specification_id
    WHERE S.name = N'DBSpec_QuanLyDaoTaoTinChi_UserDefined'
      AND D.audit_action_name = N'USER_DEFINED_AUDIT_GROUP'
)
BEGIN
    ALTER DATABASE AUDIT SPECIFICATION [DBSpec_QuanLyDaoTaoTinChi_UserDefined]
    ADD (USER_DEFINED_AUDIT_GROUP);
END;
GO

ALTER DATABASE AUDIT SPECIFICATION [DBSpec_QuanLyDaoTaoTinChi_UserDefined]
WITH (STATE = ON);
GO

/* Kiem tra trang thai audit */
SELECT name, is_state_enabled
FROM sys.database_audit_specifications
WHERE name = N'DBSpec_QuanLyDaoTaoTinChi_UserDefined';

SELECT name, status_desc, audit_file_path
FROM sys.dm_server_audit_status
WHERE name = N'Audit_QuanLyDaoTaoTinChi';
GO

/* Doc cac su kien audit do trigger dang ky ghi ra file.
   Lay folder tu trang thai audit hien tai de tranh sai khac voi duong dan da cau hinh. */
DECLARE @CurrentAuditFile NVARCHAR(260);
DECLARE @AuditFilePattern NVARCHAR(260);

SELECT TOP (1) @CurrentAuditFile = audit_file_path
FROM sys.dm_server_audit_status
WHERE name = N'Audit_QuanLyDaoTaoTinChi';

IF @CurrentAuditFile IS NULL
    THROW 51401, N'Khong tim thay duong dan file audit dang hoat dong.', 1;

SET @AuditFilePattern =
    LEFT(
        @CurrentAuditFile,
        LEN(@CurrentAuditFile) - CHARINDEX(N'\\', REVERSE(@CurrentAuditFile)) + 1
    ) + N'*.sqlaudit';

SELECT
    event_time,
    server_principal_name,
    database_name,
    user_defined_event_id,
    user_defined_information
FROM sys.fn_get_audit_file
(
    @AuditFilePattern,
    DEFAULT,
    DEFAULT
)
WHERE user_defined_event_id = 1201
ORDER BY event_time DESC;
GO
