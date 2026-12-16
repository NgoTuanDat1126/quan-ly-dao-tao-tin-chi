/*
  SQL ACCEPTANCE / SMOKE TESTS
  Run after all scripts in database/README.md on a disposable test database.
  Writes only to a temporary table; it does not modify business data.
  These are SQL assertions, not a replacement for the required Java/Testcontainers tests.
*/
USE QuanLyDaoTaoTinChi;
GO
SET NOCOUNT ON;
GO

CREATE TABLE #Checks
(
    TestId INT IDENTITY(1,1) PRIMARY KEY,
    TestName NVARCHAR(200) NOT NULL,
    Passed BIT NOT NULL,
    Detail NVARCHAR(1000) NULL
);
DECLARE @N BIGINT;

/* 01-02: schema footprint */
SELECT @N = COUNT_BIG(*) FROM sys.tables WHERE is_ms_shipped = 0;
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'01 - 19 bang nghiep vu', IIF(@N = 19,1,0), CONCAT(N'So bang=',@N));

SELECT @N = COUNT_BIG(*) FROM sys.foreign_keys;
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'02 - It nhat 26 khoa ngoai', IIF(@N >= 26,1,0), CONCAT(N'So FK=',@N));

/* 03-06: uniqueness and base constraints */
SELECT @N = COUNT_BIG(*) FROM sys.indexes
WHERE name IN (N'UX_TaiKhoan_MaSinhVien',N'UX_TaiKhoan_MaGiangVien',
               N'UX_DangKyTinChi_SinhVien_LopTinChi_DangKy')
  AND is_unique = 1 AND has_filter = 1;
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'03 - 3 filtered unique index', IIF(@N=3,1,0), CONCAT(N'So index=',@N));

SELECT @N = COUNT_BIG(*) FROM sys.indexes
WHERE name IN (N'UQ_HoaDonHocPhi_SinhVien_HocKy',
               N'UQ_ChiTietHoaDon_MaDangKy',N'UQ_ThanhToan_MaHoaDon')
  AND is_unique = 1;
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'04 - 3 unique index cho hoa don/chi tiet/thanh toan', IIF(@N=3,1,0), CONCAT(N'So index=',@N));

SELECT @N = COUNT_BIG(*) FROM sys.check_constraints
WHERE name IN (N'CK_DangKyTinChi_TrangThai',N'CK_DangKyTinChi_Diem',
               N'CK_ThanhToan_SoTien');
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'05 - Rang buoc CHECK cot loi', IIF(@N=3,1,0), CONCAT(N'So CHECK=',@N));

SELECT @N = COUNT_BIG(*) FROM sys.key_constraints
WHERE type = 'PK';
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'06 - Moi bang co khoa chinh', IIF(@N=19,1,0), CONCAT(N'So PK=',@N));

/* 07-12: programmable objects, indexes and roles */
SELECT @N = COUNT_BIG(*) FROM sys.views
WHERE name IN (N'vw_TongQuanLopTinChi',N'vw_DanhSachDangKyTinChi',
               N'vw_ChiTietHoaDonHocPhi',N'vw_ThongTinSinhVienCoBan');
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'07 - 4 view', IIF(@N=4,1,0), CONCAT(N'So view=',@N));

SELECT @N = COUNT_BIG(*) FROM sys.objects
WHERE type='FN' AND name IN (N'fn_TongTinChiDangKy',N'fn_HocPhiDuKien');
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'08 - 2 function', IIF(@N=2,1,0), CONCAT(N'So function=',@N));

SELECT @N = COUNT_BIG(*) FROM sys.procedures
WHERE name IN (N'sp_DangKyTinChi',N'sp_HuyDangKyTinChi',
               N'sp_LapHoaDonHocPhi',N'sp_ThanhToanHoaDonHocPhi');
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'09 - 4 stored procedure', IIF(@N=4,1,0), CONCAT(N'So procedure=',@N));

SELECT @N = COUNT_BIG(*) FROM sys.triggers
WHERE name IN (N'trg_DangKyTinChi_Audit',
               N'trg_ThanhToan_KiemTraVaKhoaGiaoDich',
               N'trg_ChiTietHoaDon_KiemTraVaDongBoTongTien')
  AND is_disabled=0;
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'10 - 3 trigger dang bat', IIF(@N=3,1,0), CONCAT(N'So trigger=',@N));

SELECT @N = COUNT_BIG(*) FROM sys.indexes
WHERE name IN (N'IX_DangKyTinChi_LopTinChi_TrangThai',
               N'IX_DangKyTinChi_SinhVien_TrangThai',
               N'IX_LopTinChi_HocKy_TrangThai',
               N'IX_LichHoc_Phong_Thu_Ngay',
               N'IX_HoaDonHocPhi_HocKy_TrangThai',
               N'IX_ChiTietHoaDon_MaHoaDon',
               N'IX_LopTinChi_MaGiangVien_MaHocKy');
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'11 - 7 nonclustered index bo sung', IIF(@N=7,1,0), CONCAT(N'So index=',@N));

SELECT @N = COUNT_BIG(*) FROM sys.database_principals
WHERE type='R' AND name IN (N'role_quan_tri',N'role_dao_tao',
    N'role_giang_vien',N'role_sinh_vien',N'role_ung_dung');
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'12 - 5 database role', IIF(@N=5,1,0), CONCAT(N'So role=',@N));

/* 13: audit group must be enabled for registration trigger to succeed */
SELECT @N = COUNT_BIG(*)
FROM sys.database_audit_specifications AS S
JOIN sys.database_audit_specification_details AS D
  ON D.database_specification_id=S.database_specification_id
WHERE S.name=N'DBSpec_QuanLyDaoTaoTinChi_UserDefined'
  AND S.is_state_enabled=1
  AND D.audit_action_name=N'USER_DEFINED_AUDIT_GROUP';
INSERT #Checks(TestName, Passed, Detail)
VALUES (N'13 - SQL Audit user-defined group dang bat', IIF(@N>0,1,0), CONCAT(N'So cau hinh=',@N));

/* 14-23: data-integrity assertions */
SELECT @N=COUNT_BIG(*) FROM
(
  SELECT MaSinhVien,MaLopTinChi
  FROM dbo.DangKyTinChi WHERE TrangThai='DANG_KY'
  GROUP BY MaSinhVien,MaLopTinChi HAVING COUNT_BIG(*)>1
) AS X;
INSERT #Checks(TestName,Passed,Detail)
VALUES (N'14 - Khong trung dang ky hoat dong',IIF(@N=0,1,0),CONCAT(N'So cap trung=',@N));

SELECT @N=COUNT_BIG(*) FROM
(
  SELECT HD.MaHoaDon
  FROM dbo.HoaDonHocPhi HD
  LEFT JOIN dbo.ChiTietHoaDon CT ON CT.MaHoaDon=HD.MaHoaDon
  GROUP BY HD.MaHoaDon,HD.TongTien
  HAVING HD.TongTien<>COALESCE(SUM(CT.ThanhTien),0)
) AS X;
INSERT #Checks(TestName,Passed,Detail)
VALUES (N'15 - Tong hoa don khop tong chi tiet',IIF(@N=0,1,0),CONCAT(N'So hoa don lech=',@N));

SELECT @N=COUNT_BIG(*) FROM dbo.ThanhToan TT
JOIN dbo.HoaDonHocPhi HD ON HD.MaHoaDon=TT.MaHoaDon
WHERE TT.SoTien<>HD.TongTien;
INSERT #Checks(TestName,Passed,Detail)
VALUES (N'16 - Thanh toan bang tong tien hoa don',IIF(@N=0,1,0),CONCAT(N'So giao dich lech=',@N));

SELECT @N=COUNT_BIG(*) FROM dbo.ThanhToan TT
JOIN dbo.HoaDonHocPhi HD ON HD.MaHoaDon=TT.MaHoaDon
WHERE HD.TrangThai<>N'DA_THANH_TOAN';
INSERT #Checks(TestName,Passed,Detail)
VALUES (N'17 - Trang thai hoa don khop giao dich',IIF(@N=0,1,0),CONCAT(N'So hoa don sai=',@N));

SELECT @N=COUNT_BIG(*) FROM dbo.ChiTietHoaDon CT
JOIN dbo.HoaDonHocPhi HD ON HD.MaHoaDon=CT.MaHoaDon
JOIN dbo.DangKyTinChi DK ON DK.MaDangKy=CT.MaDangKy
JOIN dbo.LopTinChi LTC ON LTC.MaLopTinChi=DK.MaLopTinChi
WHERE HD.MaSinhVien<>DK.MaSinhVien OR HD.MaHocKy<>LTC.MaHocKy;
INSERT #Checks(TestName,Passed,Detail)
VALUES (N'18 - Chi tiet khop sinh vien va hoc ky',IIF(@N=0,1,0),CONCAT(N'So dong sai=',@N));

SELECT @N=COUNT_BIG(*) FROM dbo.ChiTietHoaDon CT
JOIN dbo.DangKyTinChi DK ON DK.MaDangKy=CT.MaDangKy
WHERE DK.TrangThai<>'DANG_KY';
INSERT #Checks(TestName,Passed,Detail)
VALUES (N'19 - Chi tiet chi tham chieu dang ky dang hoat dong',IIF(@N=0,1,0),CONCAT(N'So dong sai=',@N));

SELECT @N=COUNT_BIG(*) FROM
(
  SELECT LTC.MaLopTinChi
  FROM dbo.LopTinChi LTC
  LEFT JOIN dbo.DangKyTinChi DK
    ON DK.MaLopTinChi=LTC.MaLopTinChi AND DK.TrangThai='DANG_KY'
  GROUP BY LTC.MaLopTinChi,LTC.SiSoToiDa
  HAVING COUNT_BIG(DK.MaDangKy)>LTC.SiSoToiDa
) AS X;
INSERT #Checks(TestName,Passed,Detail)
VALUES (N'20 - Si so lop khong vuot gioi han',IIF(@N=0,1,0),CONCAT(N'So lop vuot=',@N));

SELECT @N=COUNT_BIG(*) FROM
(
  SELECT DISTINCT LTC.MaHocKy,HP.NhomHocPhan
  FROM dbo.LopTinChi LTC
  JOIN dbo.HocPhan HP ON HP.MaHocPhan=LTC.MaHocPhan
  LEFT JOIN dbo.DonGiaHocPhi DG
    ON DG.MaHocKy=LTC.MaHocKy AND DG.NhomHocPhan=HP.NhomHocPhan
  WHERE DG.MaDonGia IS NULL
) AS X;
INSERT #Checks(TestName,Passed,Detail)
VALUES (N'21 - Nhom hoc phan mo lop co don gia',IIF(@N=0,1,0),CONCAT(N'So cap thieu=',@N));

SELECT @N=COUNT_BIG(*) FROM dbo.LichHoc A
JOIN dbo.LichHoc B
  ON A.MaLichHoc<B.MaLichHoc AND A.MaPhong=B.MaPhong AND A.Thu=B.Thu
 AND A.NgayBatDau<=B.NgayKetThuc AND B.NgayBatDau<=A.NgayKetThuc
 AND A.GioBatDau<B.GioKetThuc AND B.GioBatDau<A.GioKetThuc;
INSERT #Checks(TestName,Passed,Detail)
VALUES (N'22 - Khong trung lich phong hoc',IIF(@N=0,1,0),CONCAT(N'So cap trung=',@N));

SELECT @N=COUNT_BIG(*) FROM dbo.DangKyTinChi D1
JOIN dbo.DangKyTinChi D2
  ON D1.MaSinhVien=D2.MaSinhVien AND D1.MaLopTinChi<D2.MaLopTinChi
 AND D1.TrangThai='DANG_KY' AND D2.TrangThai='DANG_KY'
JOIN dbo.LichHoc L1 ON L1.MaLopTinChi=D1.MaLopTinChi
JOIN dbo.LichHoc L2
  ON L2.MaLopTinChi=D2.MaLopTinChi AND L1.Thu=L2.Thu
 AND L1.NgayBatDau<=L2.NgayKetThuc AND L2.NgayBatDau<=L1.NgayKetThuc
 AND L1.GioBatDau<L2.GioKetThuc AND L2.GioBatDau<L1.GioKetThuc;
INSERT #Checks(TestName,Passed,Detail)
VALUES (N'23 - Khong trung lich hoc cua sinh vien',IIF(@N=0,1,0),CONCAT(N'So cap trung=',@N));

SELECT TestId,TestName,
       CASE WHEN Passed=1 THEN N'PASS' ELSE N'FAIL' END AS KetQua,
       Detail
FROM #Checks ORDER BY TestId;

DECLARE @Total INT=(SELECT COUNT(*) FROM #Checks);
DECLARE @Failed INT=(SELECT COUNT(*) FROM #Checks WHERE Passed=0);
SELECT @Total AS TongSoKiemTra,@Total-@Failed AS SoDat,@Failed AS SoLoi;
IF @Failed>0
BEGIN
    ;THROW 51500,N'Co kiem tra that bai; xem bang ket qua truoc khi nghiem thu.',1;
END;
GO
