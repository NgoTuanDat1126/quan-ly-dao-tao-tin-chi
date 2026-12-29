package com.qlttc.quanlydaotaotinchi;
import java.sql.SQLException;
import java.math.BigDecimal;
import java.util.Arrays;
import org.mindrot.jbcrypt.BCrypt;
import static com.qlttc.quanlydaotaotinchi.Dao.Api.*;

final class Service {
    final String role, displayCode, displayName;
    private final int id;
    private final Dao dao;
    private Service(Dao dao,int id,String role,String displayCode,String displayName){this.dao=dao;this.id=id;this.role=role;this.displayCode=displayCode;this.displayName=displayName;}
    static Service login(Dao dao,String user,char[] password)throws SQLException{
        try{
            if(!user.isBlank() && user.length()<=50 && password.length>0 && new String(password).getBytes(java.nio.charset.StandardCharsets.UTF_8).length<=72){
                var rows=dao.call(LOGIN,user).data();
                if(rows.size()==1){
                    Object[] a=rows.get(0);
                    String hash=(String)a[1];
                    if("HOAT_DONG".equals(a[3]) && hash.startsWith("$2a$") && hash.length()==60
                        && BCrypt.checkpw(new String(password),hash))
                        return new Service(dao,(int)a[0],(String)a[2],a.length>6?java.util.Objects.toString(a[6],user):user,a.length>7?java.util.Objects.toString(a[7],user):user);
                }
            }
            throw new IllegalArgumentException("Tên đăng nhập hoặc mật khẩu không đúng.");
        } finally{Arrays.fill(password,'\0');}
    }
    private void require(String r){if(!role.equals(r)) throw new SecurityException();}
    Rows classes()throws SQLException{return role.equals("GIANG_VIEN")?dao.call(CLASSES,id):dao.catalog();}
    Rows catalog()throws SQLException{return dao.catalog();}
    Rows mine()throws SQLException{require("SINH_VIEN");return dao.call(MINE,id);}
    void enroll(int section)throws SQLException{require("SINH_VIEN");dao.call(ENROLL,id,section);}
    void cancel(int registration)throws SQLException{require("SINH_VIEN");dao.call(CANCEL,id,registration);}
    Rows roster(int section)throws SQLException{require("GIANG_VIEN");return dao.call(ROSTER,id,section);}
    void grade(int registration,BigDecimal value)throws SQLException{
        require("GIANG_VIEN");
        if(value.signum()<0||value.compareTo(BigDecimal.TEN)>0||value.stripTrailingZeros().scale()>2)
            throw new IllegalArgumentException("Điểm từ 0 đến 10, tối đa hai chữ số thập phân.");
        dao.call(GRADE,id,registration,value);
    }
    Rows bills()throws SQLException{return dao.call(BILL,id);}
    Rows detail(int bill)throws SQLException{return dao.call(BILL,id,bill);}
    Rows find(String code)throws SQLException{return find(code,false);}
    Rows find(String code,boolean benchmark)throws SQLException{
        require("QUAN_TRI");
        if(code.length()>50)throw new IllegalArgumentException("Nhập tối đa 50 ký tự mã sinh viên hoặc tài khoản.");
        return dao.call(STUDENT,id,code,benchmark);
    }
    void issue(int student,int term)throws SQLException{require("QUAN_TRI");dao.call(ISSUE,student,term,id);}
    void pay(int bill,BigDecimal total,String method)throws SQLException{require("QUAN_TRI");dao.call(PAY,bill,total,method);}
}

