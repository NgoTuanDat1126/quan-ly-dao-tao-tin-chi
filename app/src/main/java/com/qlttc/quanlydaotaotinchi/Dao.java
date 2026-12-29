package com.qlttc.quanlydaotaotinchi;
import java.sql.*;
import java.util.*;
import com.qlttc.quanlydaotaotinchi.util.DBConnection;

record Rows(List<String> headers,List<Object[]> data) {
    static Rows read(ResultSet r) throws SQLException {
        var m=r.getMetaData();
        List<String> h=new ArrayList<>();
        for(int j=1;j<=m.getColumnCount();j++) h.add(m.getColumnLabel(j));
        List<Object[]> rows=new ArrayList<>();
        while(r.next()){
            Object[] row=new Object[h.size()];
            for(int j=0;j<row.length;j++) row[j]=r.getObject(j+1);
            rows.add(row);
        }
        return new Rows(h,rows);
    }
}

final class Dao {
    interface Factory { Connection open() throws SQLException; }
    private final Factory factory;
    Dao(){ this(Dao::checkedConnection); }
    Dao(Factory factory){ this.factory=factory; }

    private static Connection checkedConnection() throws SQLException {
        Connection c=DBConnection.getConnection();
        try(var st=c.createStatement();var r=st.executeQuery("""
            SELECT DB_NAME(),IS_SRVROLEMEMBER('sysadmin'),IS_MEMBER('db_owner'),
                   IS_MEMBER('role_ung_dung'),HAS_PERMS_BY_NAME(DB_NAME(),'DATABASE','CONTROL')
            """)){
            if(!r.next() || !r.getString(1).matches("QuanLyDaoTaoTinChi_Benchmark|QLTTC_QA_Migrate_[a-f0-9]{12}")
                || !"0".equals(r.getString(2)) || !"0".equals(r.getString(3))
                || !"1".equals(r.getString(4)) || !"0".equals(r.getString(5)))
                throw new SQLException("Unsafe principal","28000",53990);
            return c;
        } catch(SQLException ex){ c.close(); throw ex; }
    }

    enum Api {
        LOGIN("usp_TraCuuDangNhap"), MINE("usp_DangKyCaNhan"), CLASSES("usp_LopPhuTrach"),
        ROSTER("usp_DanhSachLop"), GRADE("usp_NhapDiem"), BILL("usp_HocPhi"),
        STUDENT("usp_TimSinhVien"), ENROLL("sp_DangKyTinChi"), CANCEL("sp_HuyDangKyTinChi"),
        ISSUE("sp_LapHoaDonHocPhi"), PAY("sp_ThanhToanHoaDonHocPhi");
        final String name;
        Api(String n){name=n;}
    }
    Rows call(Api api,Object... args)throws SQLException {
        String marks=String.join(",",Collections.nCopies(args.length,"?"));
        try(var c=factory.open();var s=c.prepareCall("{call dbo."+api.name+"("+marks+")}")){
            s.setQueryTimeout(20);
            for(int i=0;i<args.length;i++) s.setObject(i+1,args[i]);
            boolean result=s.execute();
            while(!result && s.getUpdateCount()!=-1) result=s.getMoreResults();
            if(!result) return new Rows(List.of(),List.of());
            try(var r=s.getResultSet()){return Rows.read(r);}
        }
    }
    Rows catalog()throws SQLException {
        try(var c=factory.open();var s=c.prepareStatement("""
            SELECT MaLopTinChi,MaHocKy,TenNamHoc,TenHocKy,MaHocPhanCode,TenHocPhan,
                   MaNhom,SoTinChi,TenGiangVien,SoChoConLai,TrangThai
            FROM dbo.vw_TongQuanLopTinChi ORDER BY MaHocKy DESC,MaLopTinChi
            """);var r=s.executeQuery()){return Rows.read(r);}
    }
}

