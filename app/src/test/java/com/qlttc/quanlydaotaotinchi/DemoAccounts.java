package com.qlttc.quanlydaotaotinchi;

import java.util.Arrays;
import org.mindrot.jbcrypt.BCrypt;

/** Interactive only. Provision new QA identities without updating existing accounts. */
public class DemoAccounts {
    public static void main(String[] args)throws Exception{
        var terminal=System.console();
        if(terminal==null)throw new IllegalStateException("Interactive terminal required");
        DataTest fixture=new DataTest();
        try(var c=fixture.open()){
            c.setAutoCommit(false);
            try(var s=c.prepareStatement("""
                INSERT dbo.TaiKhoan(MaSinhVien,MaGiangVien,TenDangNhap,MatKhauHash,VaiTro,TrangThai)
                VALUES(?,?,?,?,?,'HOAT_DONG')
                """)){
                for(String role:new String[]{"QUAN_TRI","GIANG_VIEN","SINH_VIEN"}){
                    String name="DEMO_"+role;
                    char[] pass=terminal.readPassword("Mật khẩu mới cho %s (12–72 byte UTF-8): ",name);
                    try{
                        String raw=new String(pass);
                        int bytes=raw.getBytes(java.nio.charset.StandardCharsets.UTF_8).length;
                        if(bytes<12||bytes>72||raw.isBlank())throw new IllegalArgumentException();
                        Integer student=null,lecturer=null;
                        if(role.equals("GIANG_VIEN")) lecturer=1;
                        if(role.equals("SINH_VIEN")){
                            try(var p=c.prepareStatement("INSERT dbo.SinhVien(MaLop,MaSinhVienCode,HoTen,TrangThai) VALUES(1,'DEMO_SWING','Sinh viên demo','HOAT_DONG')",java.sql.Statement.RETURN_GENERATED_KEYS)){
                                p.executeUpdate();
                                try(var keys=p.getGeneratedKeys()){keys.next();student=keys.getInt(1);}
                            }
                        }
                        s.setObject(1,student);s.setObject(2,lecturer);s.setString(3,name);
                        s.setString(4,BCrypt.hashpw(raw,BCrypt.gensalt(12)));s.setString(5,role);s.executeUpdate();
                    }finally{if(pass!=null)Arrays.fill(pass,'\0');}
                }
                c.commit();
            }catch(Exception e){c.rollback();throw new IllegalStateException("Không tạo được tài khoản demo.");}
        }
    }
}

