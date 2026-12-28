/*
  DEMO SAO LUU / PHUC HOI SAU KHI XOA NHAM - SQL Server (Windows)
  Muc dich: tai hien demo 28/12/2026 tren CSDL fixture rat nho, khong dung DB do an.
  Ban script tai lap theo trinh tu da chay; toan bo wrapper nay CHUA duoc chay lai.
  Chon master, thay @Folder bang thu muc DA TON TAI ma SQL Server co quyen ghi.
  Chi dat @DaKiemTraDungLuong = 1 sau khi kiem tra dung luong (toi thieu 1 GiB
  trong o dich, tong tam tinh khong qua 64 MiB voi model 8 MiB data + 8 MiB log).
  Tuyet doi khong dung path co file dang su dung; script sinh ten ngau nhien.
  Can quyen tao DB/backup/restore tren instance THU NGHIEM.
  Khong backup/restore DB chinh, khong REPLACE, khong ghi de file, khong doi ACL.
*/
SET NOCOUNT ON;
IF DB_NAME() <> N'master'
    THROW 53000, N'Chuyen context sang master truoc khi chay.', 1;
IF @@TRANCOUNT <> 0
    THROW 53001, N'Khong chay demo ben trong transaction.', 1;

DECLARE @Folder NVARCHAR(260) = N''; -- Thu muc SQL Server co quyen ghi, vd. thu muc backup da kiem tra.
DECLARE @DaKiemTraDungLuong BIT = 0; -- Xac nhan thu cong truoc khi chay.
DECLARE @DonDepDatabase BIT = 1; -- Chi drop 2 database rieng do lan chay nay tao sau khi PASS.

IF @DaKiemTraDungLuong <> 1 OR NULLIF(LTRIM(RTRIM(@Folder)), N'') IS NULL
    THROW 53002, N'Chua chon thu muc va xac nhan dung luong.', 1;
IF RIGHT(@Folder,1) <> N'\' SET @Folder += N'\';

-- Bao ve kich thuoc fixture; neu model lon hon, dung de xem lai du toan.
IF EXISTS (SELECT 1 FROM sys.master_files WHERE database_id=DB_ID(N'model') AND size>1024)
   OR (SELECT COUNT(*) FROM sys.master_files WHERE database_id=DB_ID(N'model'))<>2
    THROW 53003, N'Model khac quy mo demo; can kiem tra lai dung luong.', 1;

DECLARE @Suffix VARCHAR(12) = LEFT(REPLACE(CONVERT(VARCHAR(36), NEWID()),'-',''),12);
DECLARE @Source SYSNAME = N'QLTTC_QA_Restore_' + @Suffix;
DECLARE @Recovered SYSNAME = @Source + N'_Recovered';
DECLARE @Marker VARCHAR(20) = 'QA' + @Suffix;
DECLARE @SourceMdf NVARCHAR(4000)=@Folder+@Source+N'.mdf';
DECLARE @SourceLdf NVARCHAR(4000)=@Folder+@Source+N'_log.ldf';
DECLARE @Backup NVARCHAR(4000)=@Folder+@Source+N'.bak';
DECLARE @RecoveredMdf NVARCHAR(4000)=@Folder+@Recovered+N'.mdf';
DECLARE @RecoveredLdf NVARCHAR(4000)=@Folder+@Recovered+N'_log.ldf';
IF DB_ID(@Source) IS NOT NULL OR DB_ID(@Recovered) IS NOT NULL
    THROW 53004, N'Trung ten database; dung.', 1;

DECLARE @Paths TABLE (P NVARCHAR(4000));
INSERT @Paths VALUES (@SourceMdf),(@SourceLdf),(@Backup),(@RecoveredMdf),(@RecoveredLdf);
IF EXISTS
(
    SELECT 1 FROM @Paths AS P
    CROSS APPLY sys.dm_os_file_exists(P.P) AS F
    WHERE F.file_exists=1 OR F.file_is_a_directory=1 OR F.parent_directory_exists=0
)
    THROW 53005, N'Trung file hoac thu muc dich khong ton tai; dung.', 1;

SELECT @Source AS DbNguon, @Recovered AS DbPhucHoi, @Backup AS FileBackup;
DECLARE @Sql NVARCHAR(MAX);
BEGIN TRY
    -- CREATE DATABASE phai chay ngoai transaction.
    SET @Sql = N'CREATE DATABASE '+QUOTENAME(@Source)
        +N' ON PRIMARY (NAME=N''QaData'',FILENAME=N'''+REPLACE(@SourceMdf,'''','''''')
        +N''',SIZE=8MB,MAXSIZE=16MB,FILEGROWTH=1MB)'
        +N' LOG ON (NAME=N''QaLog'',FILENAME=N'''+REPLACE(@SourceLdf,'''','''''')
        +N''',SIZE=8MB,MAXSIZE=16MB,FILEGROWTH=1MB);';
    EXEC sys.sp_executesql @Sql;

    SET @Sql=N'USE '+QUOTENAME(@Source)+N';
        IF DB_NAME()<>@Expected THROW 53006,N''Sai database'',1;
        CREATE TABLE dbo.Khoa
        (
            MaKhoa INT IDENTITY(1,1) PRIMARY KEY,
            MaKhoaCode VARCHAR(20) NOT NULL UNIQUE,
            TenKhoa NVARCHAR(100) NOT NULL,
            TrangThai NVARCHAR(30) NOT NULL
        );
        INSERT dbo.Khoa(MaKhoaCode,TenKhoa,TrangThai)
        VALUES (@Marker,@Marker,N''HOAT_DONG'');';
    EXEC sys.sp_executesql @Sql,N'@Expected SYSNAME,@Marker VARCHAR(20)',@Source,@Marker;

    BACKUP DATABASE @Source TO DISK=@Backup
        WITH COPY_ONLY,CHECKSUM,NOINIT,NOFORMAT;
    RESTORE VERIFYONLY FROM DISK=@Backup WITH FILE=1,CHECKSUM;
    RESTORE FILELISTONLY FROM DISK=@Backup WITH FILE=1;

    -- MO PHONG xoa 1 dong duy nhat trong fixture moi; khong xoa DB do an.
    SET @Sql=N'USE '+QUOTENAME(@Source)+N';
        IF DB_NAME()<>@Expected OR DB_NAME() NOT LIKE N''QLTTC_QA_Restore_%''
            THROW 53007,N''Sai database fixture'',1;
        IF (SELECT COUNT(*) FROM dbo.Khoa)<>1
            OR NOT EXISTS (SELECT 1 FROM dbo.Khoa WHERE MaKhoa=1 AND MaKhoaCode=@Marker AND TenKhoa=@Marker AND TrangThai=N''HOAT_DONG'')
            THROW 53008,N''Fixture khong dung'',1;
        SELECT COUNT(*) AS TruocKhiXoa FROM dbo.Khoa WHERE MaKhoaCode=@Marker;
        DELETE dbo.Khoa WHERE MaKhoa=1 AND MaKhoaCode=@Marker AND TenKhoa=@Marker AND TrangThai=N''HOAT_DONG'';
        IF @@ROWCOUNT<>1 THROW 53009,N''Marker delete mismatch'',1;
        SELECT COUNT(*) AS SauKhiXoa FROM dbo.Khoa WHERE MaKhoaCode=@Marker;';
    EXEC sys.sp_executesql @Sql,N'@Expected SYSNAME,@Marker VARCHAR(20)',@Source,@Marker;

    -- Ten database va file dich rieng, khong REPLACE.
    IF DB_ID(@Recovered) IS NOT NULL
       OR EXISTS (SELECT 1 FROM @Paths AS P CROSS APPLY sys.dm_os_file_exists(P.P) AS F
                  WHERE P.P IN (@RecoveredMdf,@RecoveredLdf) AND (F.file_exists=1 OR F.file_is_a_directory=1))
        THROW 53010, N'Trung dich restore; dung.',1;
    SET @Sql=N'RESTORE DATABASE '+QUOTENAME(@Recovered)+N' FROM DISK=N'''+REPLACE(@Backup,'''','''''')
        +N''' WITH FILE=1, MOVE N''QaData'' TO N'''+REPLACE(@RecoveredMdf,'''','''''')
        +N''', MOVE N''QaLog'' TO N'''+REPLACE(@RecoveredLdf,'''','''''')
        +N''', CHECKSUM, RECOVERY;';
    EXEC sys.sp_executesql @Sql;
    SET @Sql=N'
        IF (SELECT COUNT(*) FROM '+QUOTENAME(@Source)+N'.dbo.Khoa WHERE MaKhoaCode=@Marker)<>0
            OR (SELECT COUNT(*) FROM '+QUOTENAME(@Recovered)+N'.dbo.Khoa WHERE MaKhoaCode=@Marker)<>1
            THROW 53011,N''Khoi phuc marker khong dat'',1;
        SELECT COUNT(*) AS SauPhucHoi FROM '+QUOTENAME(@Recovered)+N'.dbo.Khoa WHERE MaKhoaCode=@Marker;';
    EXEC sys.sp_executesql @Sql,N'@Marker VARCHAR(20)',@Marker;
    SELECT name,state_desc FROM sys.databases WHERE name IN (@Source,@Recovered);
    SET @Sql=N'DBCC CHECKDB ('+QUOTENAME(@Recovered,'''')+N') WITH NO_INFOMSGS,ALL_ERRORMSGS,MAXDOP=1;';
    EXEC sys.sp_executesql @Sql;

    IF @DonDepDatabase=1
    BEGIN
        -- Chi xoa hai DB duoc sinh trong lan chay nay; khong ngat phien cua nguoi dung.
        SET @Sql=N'DROP DATABASE '+QUOTENAME(@Recovered)+N';';
        EXEC sys.sp_executesql @Sql;
        SET @Sql=N'DROP DATABASE '+QUOTENAME(@Source)+N';';
        EXEC sys.sp_executesql @Sql;
    END;
    SELECT N'Demo 1 -> 0 -> 1 thanh cong' AS KetQua,@Backup AS FileBackupCanDonDepThuCong;
END TRY
BEGIN CATCH
    -- Khong tu dong xoa file hoac DB khi loi; bao ten de kiem tra trang thai.
    SELECT @Source AS DbNguon,@Recovered AS DbPhucHoi,@Backup AS FileBackup,
           ERROR_NUMBER() AS MaLoi,ERROR_MESSAGE() AS MoTa;
    THROW;
END CATCH;
