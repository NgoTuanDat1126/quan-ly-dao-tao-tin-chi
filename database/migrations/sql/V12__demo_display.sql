IF DB_NAME() NOT LIKE 'QLTTC[_]QA[_]Migrate[_]%' THROW 53000,'QA only',1;
GO
ALTER PROCEDURE dbo.usp_TraCuuDangNhap @TenDangNhap varchar(8000)
AS
BEGIN
 SET NOCOUNT ON;
 SELECT T.MaTaiKhoan,T.MatKhauHash,T.VaiTro,T.TrangThai,T.MaSinhVien,T.MaGiangVien,
   CASE WHEN T.VaiTro='SINH_VIEN' THEN S.MaSinhVienCode WHEN T.VaiTro='GIANG_VIEN' THEN G.MaGiangVienCode ELSE T.TenDangNhap END AS MaHienThi,
   CASE WHEN T.VaiTro='SINH_VIEN' THEN S.HoTen WHEN T.VaiTro='GIANG_VIEN' THEN G.HoTen ELSE N'Quản trị viên' END AS HoTenHienThi
 FROM dbo.TaiKhoan T
 LEFT JOIN dbo.SinhVien S ON S.MaSinhVien=T.MaSinhVien AND T.VaiTro='SINH_VIEN'
 LEFT JOIN dbo.GiangVien G ON G.MaGiangVien=T.MaGiangVien AND T.VaiTro='GIANG_VIEN'
 WHERE T.TenDangNhap=@TenDangNhap AND DATALENGTH(T.TenDangNhap)=DATALENGTH(@TenDangNhap);
END;
GO
ALTER PROCEDURE dbo.usp_TimSinhVien @MaTaiKhoan int, @MaSinhVienCode varchar(50), @HienBenchmark bit=0
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.TaiKhoan WHERE MaTaiKhoan=@MaTaiKhoan AND VaiTro='QUAN_TRI' AND TrangThai='HOAT_DONG') THROW 51307,'Administrator required',1;
 DECLARE @q varchar(50)=LTRIM(RTRIM(ISNULL(@MaSinhVienCode,'')));
 SELECT TOP (50) S.MaSinhVien,S.MaSinhVienCode,S.HoTen,T.TenDangNhap
 FROM dbo.SinhVien S
 LEFT JOIN dbo.TaiKhoan T ON T.MaSinhVien=S.MaSinhVien AND T.VaiTro='SINH_VIEN' AND T.TrangThai='HOAT_DONG'
 WHERE (@HienBenchmark=1 OR S.MaSinhVienCode NOT LIKE 'SVSEED%')
   AND (@q='' OR CHARINDEX(@q,S.MaSinhVienCode)>0 OR CHARINDEX(@q,T.TenDangNhap)>0)
 ORDER BY CASE WHEN S.MaSinhVienCode=@q OR T.TenDangNhap=@q THEN 0
               WHEN @q<>'' AND T.TenDangNhap='sv'+@q THEN 1
               WHEN T.MaTaiKhoan IS NOT NULL THEN 2 ELSE 3 END,
          S.MaSinhVienCode,S.MaSinhVien;
END;
GO
