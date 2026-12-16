/*
    DATABASE ROLES & LEAST PRIVILEGE
    Roles are created but users/logins are NOT created automatically.
    Map only approved SQL Server principals to roles after confirming the deployment model.

    Security boundary:
    - role_ung_dung is the trusted Java application DB principal; the app authenticates
      BCrypt credentials and authorizes end-user actions before calling procedures.
    - Procedures accepting MaTaiKhoan currently validate the supplied account record,
      but a shared SQL login cannot prove that the caller owns that account ID.
      Do not give end users direct SQL credentials or membership in role_ung_dung.
    - Lecturer roster/grade access needs teacher-scoped procedures/views before being granted.
*/
USE QuanLyDaoTaoTinChi;
GO

IF DATABASE_PRINCIPAL_ID(N'role_quan_tri') IS NULL CREATE ROLE role_quan_tri;
IF DATABASE_PRINCIPAL_ID(N'role_dao_tao') IS NULL CREATE ROLE role_dao_tao;
IF DATABASE_PRINCIPAL_ID(N'role_giang_vien') IS NULL CREATE ROLE role_giang_vien;
IF DATABASE_PRINCIPAL_ID(N'role_sinh_vien') IS NULL CREATE ROLE role_sinh_vien;
IF DATABASE_PRINCIPAL_ID(N'role_ung_dung') IS NULL CREATE ROLE role_ung_dung;
GO

/* 1. Application end-user interface: expose only non-sensitive class information. */
GRANT SELECT ON OBJECT::dbo.vw_TongQuanLopTinChi TO role_sinh_vien;
GRANT SELECT ON OBJECT::dbo.vw_TongQuanLopTinChi TO role_giang_vien;

/* 2. Training/academic staff: views needed for operational lookup. */
GRANT SELECT ON OBJECT::dbo.vw_TongQuanLopTinChi TO role_dao_tao;
GRANT SELECT ON OBJECT::dbo.vw_DanhSachDangKyTinChi TO role_dao_tao;
GRANT SELECT ON OBJECT::dbo.vw_ChiTietHoaDonHocPhi TO role_dao_tao;
GRANT SELECT ON OBJECT::dbo.vw_ThongTinSinhVienCoBan TO role_dao_tao;

/* 3. Trusted Java application account: procedure execution only for business writes. */
GRANT SELECT ON OBJECT::dbo.vw_TongQuanLopTinChi TO role_ung_dung;
GRANT EXECUTE ON OBJECT::dbo.sp_DangKyTinChi TO role_ung_dung;
GRANT EXECUTE ON OBJECT::dbo.sp_HuyDangKyTinChi TO role_ung_dung;
GRANT EXECUTE ON OBJECT::dbo.sp_LapHoaDonHocPhi TO role_ung_dung;
GRANT EXECUTE ON OBJECT::dbo.sp_ThanhToanHoaDonHocPhi TO role_ung_dung;
GRANT EXECUTE ON OBJECT::dbo.fn_TongTinChiDangKy TO role_ung_dung;
GRANT EXECUTE ON OBJECT::dbo.fn_HocPhiDuKien TO role_ung_dung;

/* 4. Training staff may create invoices and record full payments. */
GRANT EXECUTE ON OBJECT::dbo.sp_LapHoaDonHocPhi TO role_dao_tao;
GRANT EXECUTE ON OBJECT::dbo.sp_ThanhToanHoaDonHocPhi TO role_dao_tao;

/* 5. Database administrators for this application: DML rights on application tables.
   This is not a substitute for server sysadmin; never use sysadmin from Java. */
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.Khoa TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.Nganh TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.ChuongTrinhHoc TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.LopSinhVien TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.SinhVien TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.GiangVien TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.TaiKhoan TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.HocPhan TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.HocPhanTienQuyet TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.HocPhanChuongTrinh TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.HocKy TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.LopTinChi TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.PhongHoc TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.LichHoc TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.DangKyTinChi TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.DonGiaHocPhi TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.HoaDonHocPhi TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.ChiTietHoaDon TO role_quan_tri;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.ThanhToan TO role_quan_tri;
GRANT SELECT ON OBJECT::dbo.vw_TongQuanLopTinChi TO role_quan_tri;
GRANT SELECT ON OBJECT::dbo.vw_DanhSachDangKyTinChi TO role_quan_tri;
GRANT SELECT ON OBJECT::dbo.vw_ChiTietHoaDonHocPhi TO role_quan_tri;
GRANT SELECT ON OBJECT::dbo.vw_ThongTinSinhVienCoBan TO role_quan_tri;
GRANT EXECUTE ON SCHEMA::dbo TO role_quan_tri;
GO

/* Explicitly clear broad direct grants from roles that must use approved views/procedures.
   These REVOKE statements do not remove permissions inherited through another role or public. */
REVOKE SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.SinhVien FROM role_sinh_vien;
REVOKE SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.TaiKhoan FROM role_sinh_vien;
REVOKE SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.TaiKhoan FROM role_giang_vien;
REVOKE SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.HoaDonHocPhi FROM role_sinh_vien;
REVOKE SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.ChiTietHoaDon FROM role_sinh_vien;
GO

/* Membership examples - replace with actual database users after they are provisioned.
ALTER ROLE role_ung_dung ADD MEMBER [db_user_java_application];
ALTER ROLE role_quan_tri ADD MEMBER [db_user_quan_tri];
ALTER ROLE role_dao_tao ADD MEMBER [db_user_dao_tao];
ALTER ROLE role_giang_vien ADD MEMBER [db_user_giang_vien];
ALTER ROLE role_sinh_vien ADD MEMBER [db_user_sinh_vien];
*/

/* Verify roles and object grants */
SELECT
    R.name AS DatabaseRole,
    M.name AS MemberName
FROM sys.database_role_members AS RM
JOIN sys.database_principals AS R ON R.principal_id = RM.role_principal_id
JOIN sys.database_principals AS M ON M.principal_id = RM.member_principal_id
WHERE R.name IN
(
    N'role_quan_tri', N'role_dao_tao', N'role_giang_vien',
    N'role_sinh_vien', N'role_ung_dung'
)
ORDER BY R.name, M.name;
GO
