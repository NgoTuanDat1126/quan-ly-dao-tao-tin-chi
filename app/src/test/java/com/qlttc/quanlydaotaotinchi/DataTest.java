package com.qlttc.quanlydaotaotinchi;

import java.sql.*;
import java.math.BigDecimal;
import java.util.UUID;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.mindrot.jbcrypt.BCrypt;
import static org.junit.jupiter.api.Assertions.*;
import static com.qlttc.quanlydaotaotinchi.Dao.Api.*;

/** Only run inside the disposable migration runner. Its DROP DATABASE is the cleanup boundary. */
@EnabledIfEnvironmentVariable(named="QLTTC_TEST_DB",matches="QLTTC_QA_Migrate_[a-f0-9]{12}")
class DataTest {
    final String tag="QT"+UUID.randomUUID().toString().substring(0,8);
    final String db=System.getenv("QLTTC_TEST_DB");
    final String password=UUID.randomUUID().toString();
    int term,student,other,teacher,wrong,course,section,room;
    Dao dao;
    Service sv,gv,office;
    Connection open()throws SQLException{
        if(db==null||!db.matches("QLTTC_QA_Migrate_[a-f0-9]{12}"))throw new SQLException("QA only");
        Connection c=DriverManager.getConnection("jdbc:sqlserver://localhost;instanceName=SQLEXPRESS;databaseName="+db+
            ";integratedSecurity=true;encrypt=true;trustServerCertificate=true;loginTimeout=10;socketTimeout=30000");
        try(var s=c.createStatement();var r=s.executeQuery("SELECT DB_NAME(),OBJECT_ID('migration.flyway_schema_history'),OBJECT_ID('dbo.usp_NhapDiem')")){
            if(!r.next()||!db.equals(r.getString(1))||r.getObject(2)==null||r.getObject(3)==null)throw new SQLException("QA migration required");
        }catch(SQLException e){c.close();throw e;}
        return c;
    }
    int sql(String query,Object...args)throws SQLException{
        try(var c=open();var s=c.prepareStatement("SET NOCOUNT ON; "+query)){
            for(int i=0;i<args.length;i++)s.setObject(i+1,args[i]);
            if(!s.execute())return 0;
            try(var r=s.getResultSet()){assertTrue(r.next());return r.getInt(1);}
        }
    }
    int insert(String q,Object...a)throws SQLException{return sql("INSERT dbo."+q+";SELECT CONVERT(int,SCOPE_IDENTITY())",a);}
    int user(String suffix,String role,Integer svId,Integer gvId,String hash)throws SQLException{
        return insert("TaiKhoan(MaSinhVien,MaGiangVien,TenDangNhap,MatKhauHash,VaiTro,TrangThai) VALUES(?,?,?,?,?,'HOAT_DONG')",svId,gvId,tag+suffix,hash,role);
    }
    int course(String suffix)throws SQLException{return insert("HocPhan VALUES(?,'QA',3,?,NULL,'HOAT_DONG')",tag+suffix,tag);}
    int section(int hp,int hk,int lecturer,String suffix)throws SQLException{
        return insert("LopTinChi VALUES(?,?,?,?,1,'MO_DANG_KY')",hp,hk,lecturer,tag+suffix);
    }
    @BeforeEach void setup()throws Exception{
        String hash=BCrypt.hashpw(password,BCrypt.gensalt(10));
        String u="user"+tag;
        sql("CREATE USER ["+u+"] WITHOUT LOGIN; ALTER ROLE role_ung_dung ADD MEMBER ["+u+"]");
        dao=new Dao(()->{
            Connection c=open();
            try(var st=c.createStatement()){st.execute("EXECUTE AS USER='"+u+"'");
                try(var r=st.executeQuery("SELECT IS_MEMBER('role_ung_dung'),IS_MEMBER('db_owner'),HAS_PERMS_BY_NAME('dbo.TaiKhoan','OBJECT','SELECT'),USER_NAME()")){
                    if(!r.next()||r.getInt(1)!=1||r.getInt(2)!=0||r.getInt(3)!=0||!u.equals(r.getString(4)))throw new SQLException("Invalid QA role");
                }
                return c;}
            catch(SQLException e){c.close();throw e;}
        });
        term=insert("HocKy VALUES('QA',?,SYSDATETIME(),DATEADD(day,90,SYSDATETIME()),DATEADD(day,-1,SYSDATETIME()),DATEADD(day,7,SYSDATETIME()),DATEADD(day,5,SYSDATETIME()))",tag);
        sql("INSERT dbo.DonGiaHocPhi VALUES(?,?,200000)",term,tag);
        String ins="SinhVien(MaLop,MaSinhVienCode,HoTen,TrangThai) VALUES(1,?,'QA','HOAT_DONG')";
        student=insert(ins,tag+"S");
        user("S","SINH_VIEN",student,null,hash);
        other=user("B","SINH_VIEN",insert(ins,tag+"B"),null,hash);
        String gi="GiangVien(MaKhoa,MaGiangVienCode,HoTen,TrangThai) VALUES(1,?,'QA','HOAT_DONG')";
        int lecturer=insert(gi,tag+"G");
        teacher=user("G","GIANG_VIEN",null,lecturer,hash);
        wrong=user("W","GIANG_VIEN",null,insert(gi,tag+"W"),hash);
        user("A","QUAN_TRI",null,null,hash);
        course=course("C");section=section(course,term,lecturer,"L");
        sv=Service.login(dao,tag+"S",password.toCharArray());
        gv=Service.login(dao,tag+"G",password.toCharArray());
        office=Service.login(dao,tag+"A",password.toCharArray());
    }
    int enroll()throws Exception{
        sv.enroll(section);
        return sql("SELECT MaDangKy FROM dbo.DangKyTinChi WHERE MaSinhVien=? AND MaLopTinChi=? AND TrangThai='DANG_KY'",student,section);
    }
    int invoice()throws Exception{
        enroll();office.issue(student,term);
        return sql("SELECT MaHoaDon FROM dbo.HoaDonHocPhi WHERE MaSinhVien=? AND MaHocKy=?",student,term);
    }
    void denied(int code,org.junit.jupiter.api.function.Executable action){
        assertEquals(code,assertThrows(SQLException.class,action).getErrorCode());
    }
    void prior(double grade)throws Exception{
        int hk=insert("HocKy VALUES('QA',?,DATEADD(day,-90,SYSDATETIME()),DATEADD(day,-1,SYSDATETIME()),NULL,NULL,NULL)",tag+"P");
        int hp=course("P"),old=section(hp,hk,1,"P");
        sql("INSERT dbo.HocPhanTienQuyet VALUES(?,?)",course,hp);
        sql("INSERT dbo.DangKyTinChi(MaSinhVien,MaLopTinChi,TrangThai,DiemTongKet) VALUES(?,?,'DANG_KY',?)",student,old,grade);
    }
    @Test void catalog()throws Exception{
        assertTrue(sv.classes().data().stream().anyMatch(a->a[0].equals(section)));
        assertThrows(IllegalArgumentException.class,()->Service.login(dao,tag+"S",UUID.randomUUID().toString().toCharArray()));
    }
    @Test void valid()throws Exception{assertTrue(enroll()>0);assertEquals(1,sv.mine().data().size());}
    @Test void duplicate()throws Exception{enroll();denied(51006,()->sv.enroll(section));}
    @Test void full()throws Exception{enroll();denied(51007,()->dao.call(ENROLL,other,section));}
    @Test void overlap()throws Exception{
        int second=section(course("X"),term,1,"X");
        for(int l:new int[]{section,second}){
            room=insert("PhongHoc VALUES(?,'QA',10,'HOAT_DONG')",tag+l);
            sql("INSERT dbo.LichHoc VALUES(?,?,2,'08:00','10:00',SYSDATETIME(),DATEADD(day,28,SYSDATETIME()))",l,room);
        }
        enroll();denied(51008,()->sv.enroll(second));
    }
    @Test void low()throws Exception{prior(3.99);denied(51010,()->sv.enroll(section));}
    @Test void boundary()throws Exception{prior(4);assertTrue(enroll()>0);}
    @Test void cancel()throws Exception{int i=enroll();sv.cancel(i);assertEquals(1,sql("SELECT COUNT(*) FROM dbo.DangKyTinChi WHERE MaDangKy=? AND TrangThai='HUY'",i));}
    @Test void owner()throws Exception{int i=enroll();denied(51013,()->dao.call(CANCEL,other,i));}
    @Test void saveGrade()throws Exception{
        int i=enroll();assertEquals(1,gv.roster(section).data().size());gv.grade(i,new BigDecimal("8.25"));
        assertEquals(1,sql("SELECT COUNT(*) FROM dbo.DangKyTinChi WHERE MaDangKy=? AND MaTaiKhoanCapNhat=? AND NgayCapNhatDiem IS NOT NULL AND DiemTongKet=8.25",i,teacher));
    }
    @Test void wrongLecturer()throws Exception{
        int i=enroll();denied(51305,()->dao.call(GRADE,wrong,i,7));
        assertEquals(1,sql("SELECT COUNT(*) FROM dbo.DangKyTinChi WHERE MaDangKy=? AND DiemTongKet IS NULL AND MaTaiKhoanCapNhat IS NULL",i));
    }
    @Test void snapshot()throws Exception{
        int i=invoice();sql("UPDATE dbo.DonGiaHocPhi SET DonGia=210000 WHERE MaHocKy=? AND NhomHocPhan=?",term,tag);
        assertEquals(1,sql("SELECT COUNT(*) FROM dbo.ChiTietHoaDon c JOIN dbo.HoaDonHocPhi h ON h.MaHoaDon=c.MaHoaDon WHERE h.MaHoaDon=? AND h.TongTien=600000 AND c.ThanhTien=600000 AND c.DonGiaApDung=200000",i));
        assertEquals(1,sv.detail(i).data().size());
    }
    @Test void paid()throws Exception{
        int i=invoice();office.pay(i,new BigDecimal("600000"),"QA");
        assertEquals(1,sql("SELECT COUNT(*) FROM dbo.ThanhToan t JOIN dbo.HoaDonHocPhi h ON t.MaHoaDon=h.MaHoaDon WHERE h.MaHoaDon=? AND t.SoTien=600000 AND h.TrangThai='DA_THANH_TOAN'",i));
    }
    @Test void shortPay()throws Exception{int i=invoice();denied(51114,()->office.pay(i,new BigDecimal("599999"),"QA"));}
    @Test void checkCredits(){
        SQLException e=assertThrows(SQLException.class,()->sql("INSERT dbo.HocPhan VALUES(?,'QA',0,?,NULL,'HOAT_DONG')",tag+"Z",tag));
        assertEquals(547,e.getErrorCode());assertTrue(e.getMessage().contains("CK_HocPhan_SoTinChi"));
    }
}

