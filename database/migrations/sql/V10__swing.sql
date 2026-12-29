IF DB_NAME() NOT LIKE 'QLTTC[_]QA[_]Migrate[_]%' THROW 53000,'QA only',1;
GO
CREATE PROCEDURE dbo.usp_TraCuuDangNhap @TenDangNhap varchar(8000)
AS
BEGIN
 SET NOCOUNT ON;
 SELECT MaTaiKhoan,MatKhauHash,VaiTro,TrangThai,MaSinhVien,MaGiangVien
 FROM dbo.TaiKhoan WHERE TenDangNhap=@TenDangNhap AND DATALENGTH(TenDangNhap)=DATALENGTH(@TenDangNhap);
END;
GO
GRANT EXECUTE ON OBJECT::dbo.usp_TraCuuDangNhap TO role_ung_dung;
GO
CREATE PROCEDURE dbo.usp_DangKyCaNhan @MaTaiKhoan int
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @sv int=(SELECT S.MaSinhVien FROM dbo.TaiKhoan T JOIN dbo.SinhVien S ON S.MaSinhVien=T.MaSinhVien
 WHERE T.MaTaiKhoan=@MaTaiKhoan AND T.VaiTro='SINH_VIEN' AND T.TrangThai='HOAT_DONG' AND S.TrangThai='HOAT_DONG');
 IF @sv IS NULL THROW 51301,'Student required',1;
 SELECT D.MaDangKy,D.MaLopTinChi,L.MaHocKy,H.MaHocPhanCode,H.TenHocPhan,H.SoTinChi,D.TrangThai,D.DiemTongKet
 FROM dbo.DangKyTinChi D JOIN dbo.LopTinChi L ON L.MaLopTinChi=D.MaLopTinChi JOIN dbo.HocPhan H ON H.MaHocPhan=L.MaHocPhan
 WHERE D.MaSinhVien=@sv ORDER BY D.MaDangKy DESC;
END;
GO
GRANT EXECUTE ON OBJECT::dbo.usp_DangKyCaNhan TO role_ung_dung;
GO
CREATE PROCEDURE dbo.usp_LopPhuTrach @MaTaiKhoan int
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @gv int=(SELECT G.MaGiangVien FROM dbo.TaiKhoan T JOIN dbo.GiangVien G ON G.MaGiangVien=T.MaGiangVien
 WHERE T.MaTaiKhoan=@MaTaiKhoan AND T.VaiTro='GIANG_VIEN' AND T.TrangThai='HOAT_DONG' AND G.TrangThai='HOAT_DONG');
 IF @gv IS NULL THROW 51302,'Lecturer required',1;
 SELECT L.MaLopTinChi,L.MaHocKy,H.MaHocPhanCode,H.TenHocPhan,L.MaNhom FROM dbo.LopTinChi L JOIN dbo.HocPhan H ON H.MaHocPhan=L.MaHocPhan WHERE L.MaGiangVien=@gv ORDER BY L.MaLopTinChi;
END;
GO
GRANT EXECUTE ON OBJECT::dbo.usp_LopPhuTrach TO role_ung_dung;
GO
CREATE PROCEDURE dbo.usp_DanhSachLop @MaTaiKhoan int, @MaLopTinChi int
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @gv int=(SELECT G.MaGiangVien FROM dbo.TaiKhoan T JOIN dbo.GiangVien G ON G.MaGiangVien=T.MaGiangVien
 WHERE T.MaTaiKhoan=@MaTaiKhoan AND T.VaiTro='GIANG_VIEN' AND T.TrangThai='HOAT_DONG' AND G.TrangThai='HOAT_DONG');
 IF @gv IS NULL THROW 51302,'Lecturer required',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.LopTinChi WHERE MaLopTinChi=@MaLopTinChi AND MaGiangVien=@gv) THROW 51303,'Not assigned',1;
 SELECT D.MaDangKy,S.MaSinhVienCode,S.HoTen,D.DiemTongKet FROM dbo.DangKyTinChi D
 JOIN dbo.LopTinChi L ON L.MaLopTinChi=D.MaLopTinChi JOIN dbo.SinhVien S ON S.MaSinhVien=D.MaSinhVien
 WHERE L.MaGiangVien=@gv AND L.MaLopTinChi=@MaLopTinChi AND D.TrangThai='DANG_KY' ORDER BY S.MaSinhVienCode;
END;
GO
GRANT EXECUTE ON OBJECT::dbo.usp_DanhSachLop TO role_ung_dung;
GO
CREATE PROCEDURE dbo.usp_NhapDiem @MaTaiKhoan int, @MaDangKy int, @Diem decimal(19,8)
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @gv int=(SELECT G.MaGiangVien FROM dbo.TaiKhoan T JOIN dbo.GiangVien G ON G.MaGiangVien=T.MaGiangVien
 WHERE T.MaTaiKhoan=@MaTaiKhoan AND T.VaiTro='GIANG_VIEN' AND T.TrangThai='HOAT_DONG' AND G.TrangThai='HOAT_DONG');
 IF @gv IS NULL THROW 51302,'Lecturer required',1;
 IF @Diem IS NULL OR @Diem NOT BETWEEN 0 AND 10 OR @Diem<>ROUND(@Diem,2) THROW 51304,'Invalid grade',1;
 UPDATE D SET DiemTongKet=@Diem,NgayCapNhatDiem=SYSDATETIME(),MaTaiKhoanCapNhat=@MaTaiKhoan
 FROM dbo.DangKyTinChi D JOIN dbo.LopTinChi L ON L.MaLopTinChi=D.MaLopTinChi
 JOIN dbo.GiangVien G ON G.MaGiangVien=L.MaGiangVien JOIN dbo.TaiKhoan T ON T.MaGiangVien=G.MaGiangVien
 WHERE D.MaDangKy=@MaDangKy AND D.TrangThai='DANG_KY' AND G.MaGiangVien=@gv AND T.MaTaiKhoan=@MaTaiKhoan
 AND T.VaiTro='GIANG_VIEN' AND T.TrangThai='HOAT_DONG' AND G.TrangThai='HOAT_DONG';
 IF @@ROWCOUNT<>1 THROW 51305,'No active assigned registration',1;
END;
GO
GRANT EXECUTE ON OBJECT::dbo.usp_NhapDiem TO role_ung_dung;
GO
CREATE PROCEDURE dbo.usp_HocPhi @MaTaiKhoan int, @MaHoaDon int=NULL
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @sv int,@admin bit;
 SELECT @sv=S.MaSinhVien,@admin=IIF(T.VaiTro='QUAN_TRI',1,0) FROM dbo.TaiKhoan T
 LEFT JOIN dbo.SinhVien S ON T.MaSinhVien=S.MaSinhVien AND S.TrangThai='HOAT_DONG' AND T.VaiTro='SINH_VIEN'
 WHERE T.MaTaiKhoan=@MaTaiKhoan AND T.TrangThai='HOAT_DONG';
 IF @sv IS NULL AND ISNULL(@admin,0)=0 THROW 51306,'Invoice access denied',1;
 IF @MaHoaDon IS NULL
 SELECT H.MaHoaDon,H.MaSinhVien,S.MaSinhVienCode,H.MaHocKy,H.NgayLap,H.HanThanhToan,H.TongTien,H.TrangThai
 FROM dbo.HoaDonHocPhi H JOIN dbo.SinhVien S ON S.MaSinhVien=H.MaSinhVien WHERE @admin=1 OR H.MaSinhVien=@sv ORDER BY H.MaHoaDon DESC;
 ELSE
 SELECT C.MaHoaDon,C.MaDangKy,P.MaHocPhanCode,C.SoTinChiTinhPhi,C.DonGiaApDung,C.ThanhTien
 FROM dbo.ChiTietHoaDon C JOIN dbo.HoaDonHocPhi H ON C.MaHoaDon=H.MaHoaDon JOIN dbo.DangKyTinChi D ON D.MaDangKy=C.MaDangKy
 JOIN dbo.LopTinChi L ON L.MaLopTinChi=D.MaLopTinChi JOIN dbo.HocPhan P ON P.MaHocPhan=L.MaHocPhan
 WHERE H.MaHoaDon=@MaHoaDon AND (@admin=1 OR H.MaSinhVien=@sv) ORDER BY C.MaChiTiet;
END;
GO
GRANT EXECUTE ON OBJECT::dbo.usp_HocPhi TO role_ung_dung;
GO
CREATE PROCEDURE dbo.usp_TimSinhVien @MaTaiKhoan int, @MaSinhVienCode varchar(20)
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.TaiKhoan WHERE MaTaiKhoan=@MaTaiKhoan AND VaiTro='QUAN_TRI' AND TrangThai='HOAT_DONG') THROW 51307,'Administrator required',1;
 SELECT MaSinhVien,MaSinhVienCode,HoTen FROM dbo.SinhVien WHERE MaSinhVienCode=@MaSinhVienCode;
END;
GO
GRANT EXECUTE ON OBJECT::dbo.usp_TimSinhVien TO role_ung_dung;
GO

