IF DB_NAME() NOT LIKE 'QLTTC[_]QA[_]Migrate[_]%' THROW 53000,'QA only',1;
DECLARE @expected TABLE(n sysname PRIMARY KEY);
INSERT @expected VALUES ('Khoa'),('HocKy'),('PhongHoc'),('HocPhan'),('Nganh'),('GiangVien'),('ChuongTrinhHoc'),('LopSinhVien'),('SinhVien'),('TaiKhoan'),('HocPhanTienQuyet'),('HocPhanChuongTrinh'),('LopTinChi'),('LichHoc'),('DangKyTinChi'),('DonGiaHocPhi'),('HoaDonHocPhi'),('ChiTietHoaDon'),('ThanhToan');
IF EXISTS(SELECT n FROM @expected EXCEPT SELECT name FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo'))
OR EXISTS(SELECT name FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo') EXCEPT SELECT n FROM @expected)
THROW 53002,'Unexpected domain',1;
DECLARE @pk int=(SELECT COUNT(*) FROM sys.key_constraints WHERE type='PK' AND OBJECT_SCHEMA_NAME(parent_object_id)='dbo'),
@fk int=(SELECT COUNT(*) FROM sys.foreign_keys WHERE OBJECT_SCHEMA_NAME(parent_object_id)='dbo' AND OBJECT_SCHEMA_NAME(referenced_object_id)='dbo'),
@tr int=(SELECT COUNT(*) FROM sys.triggers WHERE is_disabled=0 AND OBJECT_SCHEMA_NAME(parent_id)='dbo'),
@roles int=(SELECT COUNT(*) FROM sys.database_principals WHERE type='R' AND name IN ('role_ung_dung','role_quan_tri','role_dao_tao','role_sinh_vien','role_giang_vien')),
@versions int=(SELECT COUNT(*) FROM migration.flyway_schema_history WHERE success=1 AND version IS NOT NULL AND type='SQL');
IF @pk<>19 OR @fk<>26 OR @tr<>3 OR @roles<>5 OR @versions<>12
OR NOT EXISTS(SELECT 1 FROM sys.database_audit_specifications WHERE name='DBSpec_QuanLyDaoTaoTinChi_UserDefined' AND is_state_enabled=1)
OR (SELECT COUNT(*) FROM dbo.SinhVien)<>1 OR (SELECT COUNT(*) FROM dbo.DangKyTinChi)<>1 OR (SELECT COUNT(*) FROM dbo.ThanhToan)<>1
OR NOT EXISTS(SELECT 1 FROM dbo.SinhVien s JOIN dbo.HoaDonHocPhi h ON h.MaSinhVien=s.MaSinhVien JOIN dbo.ThanhToan t ON t.MaHoaDon=h.MaHoaDon WHERE s.MaSinhVienCode='QA-SV' AND h.TrangThai='DA_THANH_TOAN' AND h.TongTien=t.SoTien AND t.SoTien=600000 AND h.HanThanhToan>=CAST(h.NgayLap AS date))
THROW 53003,'Verification failed',1;
SELECT 'PASS dbo=19 PK=19 FK=26 triggers=3 audit=on roles=5 versions=12 QA-SV=1 registrations=1 payments=1 paid=600000';

