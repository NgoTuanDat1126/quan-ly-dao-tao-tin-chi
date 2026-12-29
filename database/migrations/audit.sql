IF DB_NAME() NOT LIKE 'QLTTC[_]QA[_]Migrate[_]%' THROW 53000,'QA only',1;
IF NOT EXISTS(SELECT 1 FROM sys.dm_server_audit_status WHERE name='Audit_QuanLyDaoTaoTinChi' AND status_desc='STARTED') THROW 53001,'Audit unavailable',1;
EXEC(N'CREATE DATABASE AUDIT SPECIFICATION DBSpec_QuanLyDaoTaoTinChi_UserDefined FOR SERVER AUDIT Audit_QuanLyDaoTaoTinChi ADD (USER_DEFINED_AUDIT_GROUP) WITH (STATE=ON)');
