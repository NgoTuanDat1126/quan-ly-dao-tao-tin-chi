# Quản lý đào tạo tín chỉ

Dùng JDK 26, Maven và Microsoft JDBC 13.6.3.jre11. Chọn JDK 26 trong NetBeans.
Main vẫn in Hello World. Chạy Run File trên TestConnection.java để kiểm tra Benchmark.

## Cấu hình

Đặt biến môi trường trước khi mở NetBeans. Java không tự đọc .env.example.
Mặc định dùng Windows Authentication trên localhost, instance SQLEXPRESS và
QuanLyDaoTaoTinChi_Benchmark. Cần DLL JDBC Authentication đúng phiên bản và kiến trúc trên PATH.
Đây là cấu hình phát triển. Kết nối thành công chưa chứng minh quyền tối thiểu.

QLTTC_DB_SERVER là tên máy. QLTTC_DB_INSTANCE là tên instance, để rỗng cho instance mặc định.
QLTTC_DB_NAME chọn database. TestConnection chỉ chấp nhận Benchmark.
TLS luôn bật. Chỉ profile local với localhost, SQLEXPRESS và windows tin chứng chỉ máy chủ
mà không xác minh. Ngoài phát triển, đặt QLTTC_DB_PROFILE=strict và dùng chứng chỉ
được JVM tin cậy, khớp tên máy chủ.

QLTTC_DB_AUTH nhận windows hoặc sql. Với sql, cấp QLTTC_DB_USER và QLTTC_DB_PASSWORD
qua môi trường bảo mật khi máy chủ hỗ trợ. Không lưu bí mật vào mã nguồn hoặc Git.

## Kiểm tra ngoại tuyến trên Windows PowerShell

Cần Maven trên PATH hoặc dùng mvn.cmd đi kèm NetBeans và các dependency đã có trong cache.

```powershell
mvn -o -DskipTests compile
$jar = "$HOME\.m2\repository\com\microsoft\sqlserver\mssql-jdbc\13.6.3.jre11\mssql-jdbc-13.6.3.jre11.jar"
& "$env:JAVA_HOME\bin\java.exe" --enable-native-access=ALL-UNNAMED -cp "target\classes;$jar" com.qlttc.quanlydaotaotinchi.TestConnection
```

Mã thoát 0 khi truy vấn thành công và đúng tên DB. WindowsOnly=1 nghĩa là chỉ xác thực Windows.
appMembers đếm thành viên trực tiếp của role_ung_dung. null nghĩa là chưa xác định.

**Trạng thái xác minh 29/12/2026:** Mixed Mode đã bật, sa vẫn vô hiệu hóa. Kết nối với xác minh TLS bị từ chối vì chứng chỉ tự sinh chưa được tin cậy. Chưa tạo principal ứng dụng hoặc kiểm thử quyền tối thiểu qua JDBC. Không dùng cấu hình Windows dev có quyền quản trị làm kết nối ứng dụng cuối.
