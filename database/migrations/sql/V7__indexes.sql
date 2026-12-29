IF DB_NAME() NOT LIKE N'QLTTC[_]QA[_]Migrate[_]%' THROW 53000,'QA database only',1;
GO
/*
    INDEXES - QUAN LY DAO TAO TIN CHI
    Chi muc phuc vu cac truy van dang ky, lop tin chi, lich hoc va hoc phi.
    Chay sau schema. Theo doi execution plan/logical reads truoc va sau khi ap dung.
*/


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.DangKyTinChi') AND name = N'IX_DangKyTinChi_LopTinChi_TrangThai')
    CREATE NONCLUSTERED INDEX IX_DangKyTinChi_LopTinChi_TrangThai
    ON dbo.DangKyTinChi(MaLopTinChi, TrangThai)
    INCLUDE (MaSinhVien, NgayDangKy);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.DangKyTinChi') AND name = N'IX_DangKyTinChi_SinhVien_TrangThai')
    CREATE NONCLUSTERED INDEX IX_DangKyTinChi_SinhVien_TrangThai
    ON dbo.DangKyTinChi(MaSinhVien, TrangThai)
    INCLUDE (MaLopTinChi, DiemTongKet, NgayDangKy);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LopTinChi') AND name = N'IX_LopTinChi_HocKy_TrangThai')
    CREATE NONCLUSTERED INDEX IX_LopTinChi_HocKy_TrangThai
    ON dbo.LopTinChi(MaHocKy, TrangThai)
    INCLUDE (MaHocPhan, MaGiangVien, MaNhom, SiSoToiDa);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LichHoc') AND name = N'IX_LichHoc_Phong_Thu_Ngay')
    CREATE NONCLUSTERED INDEX IX_LichHoc_Phong_Thu_Ngay
    ON dbo.LichHoc(MaPhong, Thu, NgayBatDau, NgayKetThuc)
    INCLUDE (MaLopTinChi, GioBatDau, GioKetThuc);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HoaDonHocPhi') AND name = N'IX_HoaDonHocPhi_HocKy_TrangThai')
    CREATE NONCLUSTERED INDEX IX_HoaDonHocPhi_HocKy_TrangThai
    ON dbo.HoaDonHocPhi(MaHocKy, TrangThai)
    INCLUDE (MaSinhVien, TongTien, NgayLap, HanThanhToan);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.ChiTietHoaDon') AND name = N'IX_ChiTietHoaDon_MaHoaDon')
    CREATE NONCLUSTERED INDEX IX_ChiTietHoaDon_MaHoaDon
    ON dbo.ChiTietHoaDon(MaHoaDon)
    INCLUDE (MaDangKy, SoTinChiTinhPhi, DonGiaApDung, ThanhTien);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LopTinChi') AND name = N'IX_LopTinChi_MaGiangVien_MaHocKy')
    CREATE NONCLUSTERED INDEX IX_LopTinChi_MaGiangVien_MaHocKy
    ON dbo.LopTinChi(MaGiangVien, MaHocKy)
    INCLUDE (MaHocPhan, MaNhom, TrangThai);
GO

PRINT N'Index scripts executed. Record actual plans and logical reads before claiming performance gains.';
GO

