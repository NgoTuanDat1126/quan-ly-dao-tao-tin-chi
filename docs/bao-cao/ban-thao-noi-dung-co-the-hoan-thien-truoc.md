# BẢN THẢO NỘI DUNG BÁO CÁO – QUẢN LÝ ĐÀO TẠO THEO TÍN CHỈ

> **Trạng thái: NHÁP 0.4 – CHỜ DUYỆT nội dung (30/12/2026).** Bản thảo 8 chương theo slide K75, cập nhật thực nghiệm SQL, migration và Java. Số liệu đã kiểm chứng được phân biệt với yêu cầu còn thiếu; đã dàn bản Word để rà soát, chưa phải bản PDF nộp cuối.

## 1. Tổng quan đề tài

### 1.1. Bối cảnh và lý do chọn đề tài

Đào tạo theo hệ thống tín chỉ phát sinh nhiều nhóm dữ liệu có quan hệ với nhau, gồm chương trình đào tạo, học phần, học kỳ, lớp học phần, lịch học, đăng ký, kết quả học tập và học phí. Các thao tác như đăng ký lớp học phần có thể được gửi đồng thời; nếu chỉ kiểm tra ở giao diện, hệ thống có nguy cơ ghi nhận đăng ký trùng hoặc vượt sĩ số.

Đề tài số 7 theo danh sách đề tài riêng của lớp là “Quản lý đào tạo theo tín chỉ” (theo phân công được nhóm xác nhận). Ba vấn đề trọng tâm là kiểm tra tiên quyết, tránh trùng lịch và bảo đảm sĩ số khi đăng ký đồng thời. Không đồng nhất số 7 của danh sách lớp với mã DT07 trong slide danh mục mẫu.

Vì vậy, đề tài tập trung xây dựng cơ sở dữ liệu và ứng dụng hỗ trợ quản lý các nghiệp vụ đào tạo tín chỉ, đồng thời chú trọng tính toàn vẹn, giao dịch, phân quyền và khả năng truy vấn dữ liệu.

### 1.2. Mục tiêu

Hệ thống hướng đến các mục tiêu:
- Quản lý danh mục khoa, ngành, lớp hành chính, sinh viên và giảng viên.
- Quản lý học phần, chương trình đào tạo và quan hệ học phần tiên quyết.
- Quản lý học kỳ, lớp học phần, giảng viên phụ trách, phòng và lịch học.
- Hỗ trợ đăng ký, hủy đăng ký học phần; kiểm tra điều kiện, lịch trùng và sĩ số.
- Quản lý kết quả học tập.
- Tính, lập và theo dõi hóa đơn học phí, ghi nhận thanh toán.
- Cung cấp chức năng tra cứu, thống kê và báo cáo theo quyền.

### 1.3. Phạm vi

Phạm vi phiên bản đồ án gồm tài khoản và phân quyền; quản lý cơ cấu đào tạo; quản lý chương trình và học phần; quản lý học kỳ/lớp tín chỉ/lịch học; đăng ký và hủy đăng ký; nhập và tra cứu điểm; quản lý học phí, hóa đơn và thanh toán; thống kê.

Các nội dung như cổng thanh toán ngân hàng thực tế, ứng dụng di động native, SSO của trường, đồng bộ trực tiếp với hệ thống đang vận hành và xếp lịch tự động không thuộc phạm vi phiên bản hiện tại.

### 1.4. Công nghệ

Stack đã thống nhất trong nhóm:
- Ngôn ngữ: Java.
- Giao diện: Java Swing.
- IDE: Apache NetBeans.
- Kết nối: JDBC và Microsoft SQL Server JDBC Driver.
- Hệ quản trị cơ sở dữ liệu: Microsoft SQL Server.
- Công cụ quản trị: SQL Server Management Studio (SSMS) 22.

SSMS là công cụ quản trị, không phải hệ quản trị cơ sở dữ liệu; dịch vụ lưu trữ và xử lý dữ liệu là SQL Server Database Engine.

**Lưu ý đối chiếu yêu cầu:** Slide môn học có tiêu chí ORM, OpenAPI/Swagger, Docker Compose và Testcontainers. Theo xác nhận của thành viên nhóm ngày 30/12/2026, giảng viên đã chấp thuận Java Swing/JDBC thay cho yêu cầu ORM và OpenAPI/Swagger. Vì vậy nhóm giữ stack hiện tại và không mô tả JDBC là ORM hoặc tuyên bố đã triển khai Swagger. Chưa lưu văn bản xác nhận; Docker Compose và Testcontainers vẫn là các yêu cầu riêng.

## 2. Phân tích yêu cầu nghiệp vụ

### 2.1. Tác nhân

Hệ thống xác định ba tác nhân:
1. **Quản trị viên/Phòng đào tạo:** quản lý danh mục, chương trình, học kỳ, lớp học phần, lịch, đợt đăng ký và khai thác báo cáo.
2. **Giảng viên:** xem các lớp được phân công, xem danh sách sinh viên và nhập/cập nhật điểm trong phạm vi được giao.
3. **Sinh viên:** xem chương trình, học phần, lịch học; đăng ký/hủy lớp học phần; xem kết quả và học phí của bản thân.

Trong phạm vi đồ án, quản trị viên và nhân sự phòng đào tạo được gộp thành một tác nhân nghiệp vụ để giữ phạm vi triển khai phù hợp.

### 2.2. Yêu cầu chức năng

Phân tích hiện tại xác định 21 yêu cầu chức năng, bao gồm đăng nhập/đăng xuất, phân quyền, quản lý danh mục, hồ sơ sinh viên và giảng viên, học phần và tiên quyết, chương trình đào tạo, học kỳ, lớp học phần, lịch học, đăng ký/hủy đăng ký, danh sách lớp, nhập điểm, tra cứu kết quả, tính học phí, thanh toán và báo cáo.

### 2.3. Use Case

Bản phân tích xác định 21 Use Case (UC01–UC21), lớn hơn mức tối thiểu 15 Use Case trong yêu cầu môn học.

![Hình 2.1 – Sơ đồ Use Case](so-do-use-case.svg)

Hình 2.1 phân chia theo ba góc nhìn của Quản trị viên/Phòng đào tạo, Giảng viên và Sinh viên; các Use Case dùng chung được lặp theo tác nhân để dễ đọc, không tính thành chức năng mới. [Giải thích từng Use Case và các luồng trọng tâm](so-do-use-case-va-giai-thich.md) kèm bản nguồn UML. Đây là sơ đồ đặc tả, không phải bằng chứng hoàn thành ứng dụng. Các Use Case trọng tâm được đặc tả gồm:
- **UC14 – Đăng ký học phần:** kiểm tra lớp mở đăng ký, điều kiện tiên quyết, đăng ký trùng, lịch học và sĩ số; ghi nhận trong giao dịch để tránh trạng thái dở dang.
- **UC15 – Hủy đăng ký học phần:** kiểm tra điều kiện và thời hạn; chuyển trạng thái sang HUY, không xóa lịch sử.
- **UC17 – Nhập/cập nhật điểm:** chỉ giảng viên được phân công mới được thao tác; điểm tổng kết theo thang 0–10.
- **UC19 – Tính và xem học phí:** lập tối đa một hóa đơn cho mỗi sinh viên trong một học kỳ; lưu các dòng chi tiết và thông tin đơn giá tại thời điểm lập.

### 2.4. Quy tắc nghiệp vụ

Tài liệu phân tích đã xác định 16 quy tắc BR01–BR16. Những quy tắc quan trọng gồm:
- Mã sinh viên, mã giảng viên và mã học phần phải duy nhất.
- Một sinh viên chỉ có một đăng ký đang hoạt động cho cùng một lớp tín chỉ; nếu hủy rồi đăng ký lại thì tạo bản ghi mới để giữ lịch sử.
- Chỉ đăng ký lớp đang mở và trong thời gian cho phép.
- **BR06 – tiên quyết:** phải đạt tất cả học phần tiên quyết trực tiếp. Theo quy tắc mô phỏng được duyệt ngày 28/12, mỗi học phần tiên quyết phải có ít nhất một đăng ký DANG_KY với điểm tổng kết ≥ 4,00/10 ở học kỳ đã kết thúc trước học kỳ đích và không muộn hơn ngày hiện tại. Điểm NULL, điểm thấp, đăng ký HUY, kết quả cùng kỳ hoặc tương lai không được tính. Nếu học lại, một kết quả hợp lệ đạt là đủ. Quy tắc này không đại diện đầy đủ mọi ngoại lệ theo quy chế đào tạo thực tế.
- Không được có lịch học giao nhau.
- Số đăng ký hợp lệ không vượt sĩ số tối đa.
- Kiểm tra sĩ số và ghi nhận đăng ký phải an toàn khi có nhiều yêu cầu đồng thời.
- Chỉ giảng viên được phân công mới được nhập/cập nhật điểm.
- Học phí được tính theo số tín chỉ tính phí nhân đơn giá áp dụng tại thời điểm lập; chi tiết hóa đơn lưu ảnh chụp dữ liệu để đối chiếu.
- Người dùng chỉ được truy cập dữ liệu thuộc phạm vi quyền của mình.

### 2.5. Truy vết các nghiệp vụ trọng tâm

| Yêu cầu | Quy tắc | Thành phần CSDL |
|---|---|---|
| UC14, FR14 – đăng ký học phần | BR04–BR09 | sp_DangKyTinChi, unique index lọc, kiểm tra tiên quyết, lịch và sĩ số trong transaction |
| UC15, FR15 – hủy đăng ký | BR10 | sp_HuyDangKyTinChi, trạng thái HUY, trigger Audit |
| UC17, FR17 – nhập điểm | BR11–BR12 | DangKyTinChi.DiemTongKet, thông tin người cập nhật; quyền giảng viên theo lớp còn cần hiện thực ứng dụng |
| UC19, FR19–FR20 – học phí, thanh toán | BR15 | DonGiaHocPhi, HoaDonHocPhi, ChiTietHoaDon, ThanhToan, procedure và trigger |

Chi tiết toàn bộ 21 yêu cầu chức năng, 21 UC và 16 BR tại [đặc tả nghiệp vụ](../01-phan-tich-nghiep-vu.md). Ba tác nhân, 21 UC và 16 BR đáp ứng các ngưỡng định lượng của slide, không đồng nghĩa toàn bộ chức năng ứng dụng đã triển khai.

### 2.6. Yêu cầu phi chức năng

Các yêu cầu phi chức năng tập trung vào bảo mật mật khẩu, phân quyền, toàn vẹn dữ liệu, nhất quán khi đăng ký đồng thời, kiến trúc dễ bảo trì, khả năng tạo/cập nhật CSDL nhất quán, kiểm thử nghiệp vụ, backup/restore, ghi log an toàn và giao diện tiếng Việt.

## 3. Thiết kế cơ sở dữ liệu

### 3.1. Quy mô và nguyên tắc thiết kế

Nhóm đã duyệt thiết kế gồm **19 bảng**. Mô hình tách các nhóm dữ liệu cơ cấu tổ chức và tài khoản; chương trình đào tạo và học phần; học kỳ, lớp tín chỉ, phòng và lịch; đăng ký/kết quả; đơn giá, hóa đơn, chi tiết hóa đơn và thanh toán.

Thiết kế sử dụng khóa chính, khóa ngoại, khóa duy nhất và các ràng buộc phù hợp để giảm dữ liệu lặp, duy trì quan hệ giữa các thực thể và bảo vệ lịch sử học tập/tài chính. Chi tiết tên bảng, thuộc tính, khóa và quan hệ được trình bày trong tài liệu [Thiết kế ERD 19 bảng](../02-thiet-ke-ERD.md).

| Nhóm dữ liệu | Các bảng |
|---|---|
| Tài khoản và tổ chức (7) | Khoa, Nganh, ChuongTrinhHoc, LopSinhVien, SinhVien, GiangVien, TaiKhoan |
| Học phần và chương trình (3) | HocPhan, HocPhanTienQuyet, HocPhanChuongTrinh |
| Học kỳ và lớp (4) | HocKy, LopTinChi, PhongHoc, LichHoc |
| Đăng ký/kết quả (1) | DangKyTinChi |
| Học phí (4) | DonGiaHocPhi, HoaDonHocPhi, ChiTietHoaDon, ThanhToan |

Mô hình thể hiện các quan hệ:
- 1–n: một khoa có nhiều ngành; một lớp tín chỉ có nhiều đăng ký; nhiều lịch học cùng tham chiếu một lớp tín chỉ.
- 1–0..1: một hóa đơn có tối đa một ThanhToan; ThanhToan.MaHoaDon là NOT NULL, UNIQUE.
- n–n: chương trình đào tạo và học phần liên kết thông qua HocPhanChuongTrinh. Khóa chính ghép gồm hai FK bắt buộc tạo quan hệ định danh; nhóm cần rà soát cách trình bày thực thể yếu/phân cấp theo rubric, không tự coi bảng liên kết là thực thể yếu cổ điển nếu chưa phân tích.
- Học phần tiên quyết là quan hệ tự tham chiếu qua HocPhanTienQuyet. CHECK chỉ ngăn tự tham chiếu trực tiếp; chưa cưỡng chế chống chu trình nhiều cấp ở DDL.

Sơ đồ và quan hệ gốc tại [ERD 19 bảng](../02-thiet-ke-ERD.md); trước khi xuất hình chính thức cần nhóm rà soát ký hiệu quan hệ định danh và không định danh.

### 3.2. Một số quyết định nghiệp vụ có ảnh hưởng đến mô hình

- Lịch sử đăng ký được giữ lại; hủy đăng ký là thay đổi trạng thái chứ không xóa bản ghi.
- Một sinh viên chỉ có một đăng ký đang hoạt động cho một lớp tín chỉ; chỉ mục duy nhất có điều kiện hỗ trợ quy tắc này.
- Hóa đơn được lập theo sinh viên và học kỳ; một hóa đơn được thanh toán một lần, toàn bộ số tiền.
- Chi tiết hóa đơn lưu số tín chỉ tính phí, đơn giá áp dụng và thành tiền tại thời điểm lập để không làm thay đổi chứng từ cũ khi đơn giá hiện tại thay đổi.
- Không bổ sung bảng ngoài 19 bảng đã duyệt nếu chưa có quyết định thay đổi thiết kế. Phương án lược bỏ ChiTietHoaDon từng được xem xét nhưng không được chọn vì cần giữ lịch sử tín chỉ, đơn giá và đối soát từng học phần. Phương án để nhà trường tự đăng ký thay sinh viên cũng không được chọn vì làm mất nghiệp vụ kiểm tra tiên quyết, trùng lịch và tranh chỗ cuối. Nhóm đã chọn cách đặt tên bảng tiếng Việt không dấu dễ hiểu và giữ 19 bảng.

### 3.3. Chuẩn hóa và phụ thuộc hàm

Tài liệu phân tích chuẩn hóa đã lập ma trận phụ thuộc hàm cho 19 bảng và trình bày chứng minh chi tiết trên các bảng tiêu biểu như SinhVien, LopTinChi, DonGiaHocPhi, HocPhanChuongTrinh và TaiKhoan.

Ví dụ, trong bảng SinhVien, mã sinh viên và mã sinh viên nghiệp vụ được xác định là các khóa ứng viên; mỗi khóa xác định các thuộc tính còn lại của hồ sơ sinh viên. Tên lớp, tên chương trình và tên ngành không được lặp trực tiếp trong bảng SinhVien mà được truy xuất qua khóa ngoại.

Trong bảng LopTinChi, mã lớp tín chỉ là khóa chính; tổ hợp học phần, học kỳ và nhóm được khai báo duy nhất theo quy tắc định danh đã thống nhất. Trong bảng DonGiaHocPhi, mã đơn giá và tổ hợp học kỳ–nhóm học phần xác định đơn giá áp dụng.

Theo phân tích chuẩn hóa hiện có, các phụ thuộc hàm tiêu biểu có thể trình bày:

| Bảng | Khóa ứng viên và phụ thuộc hàm minh họa |
|---|---|
| SinhVien | MaSinhVien → các thuộc tính hồ sơ và MaLop; MaSinhVienCode → MaSinhVien và hồ sơ (mã duy nhất) |
| LopTinChi | MaLopTinChi → MaHocPhan, MaHocKy, MaGiangVien, MaNhom, SiSoToiDa, TrangThai; (MaHocPhan, MaHocKy, MaNhom) là khóa ứng viên |
| DonGiaHocPhi | MaDonGia → MaHocKy, NhomHocPhan, DonGia; (MaHocKy, NhomHocPhan) → DonGia |
| HocPhanChuongTrinh | (MaChuongTrinh, MaHocPhan) → LoaiHocPhan, HocKyDuKien; mỗi thuộc tính mô tả ngữ cảnh học phần trong chương trình |
| TaiKhoan | MaTaiKhoan và TenDangNhap là các khóa ứng viên; vai trò và FK hồ sơ được ràng buộc bằng CHECK |

Thiết kế tránh lưu lặp các thuộc tính mô tả của bảng cha trong bảng con. Các bảng danh mục và bảng liên kết được phân tích theo 1NF/2NF/3NF trong [tài liệu chuẩn hóa của nhóm](../03-phan-tich-chuan-hoa-3nf.md). Một số giá trị dẫn xuất được lưu có kiểm soát và cần nêu rõ ngoại lệ thay vì tuyên bố mọi bảng đạt 3NF tuyệt đối:
- ChiTietHoaDon.ThanhTien là tích của số tín chỉ tính phí và đơn giá áp dụng; ràng buộc cùng dòng kiểm tra công thức.
- HoaDonHocPhi.TongTien là tổng hợp các dòng chi tiết được lưu tại thời điểm phát hành để bảo toàn giá trị lịch sử. Việc đối chiếu tổng tiền phải được thực hiện trong quy trình lập hóa đơn/giao dịch, không thể chỉ dựa vào CHECK constraint thông thường. Trigger cập nhật tổng hợp và bảo vệ hóa đơn đã thanh toán; kiểm thử thực tế cho thấy snapshot chi tiết không đổi khi đơn giá thay đổi.

### 3.4. Giới hạn toàn vẹn cần xử lý ở tầng nghiệp vụ

Một số quy tắc liên bảng hoặc nhiều dòng không thể được bảo đảm chỉ bằng PK/FK/UNIQUE/CHECK đơn giản, ví dụ tổng hóa đơn phải bằng tổng chi tiết, số tiền thanh toán phải bằng tổng hóa đơn, chi tiết hóa đơn phải thuộc đúng sinh viên/học kỳ, kiểm tra sĩ số, trùng lịch và tiên quyết. Các quy tắc này cần được thực thi bằng transaction, stored procedure, trigger phù hợp và kiểm thử trên SQL Server.

DDL hiện khai báo 26 khóa ngoại không chỉ định tường minh ON DELETE/ON UPDATE; SQL Server áp dụng hành vi mặc định NO ACTION. Điều này ngăn xóa/cập nhật bản ghi cha khi còn bản ghi con tham chiếu, phù hợp với việc bảo toàn hồ sơ và chứng từ. Nếu thay đổi chính sách xóa/cập nhật, cần đánh giá từng quan hệ và cập nhật migration/tài liệu.

### 3.5. Lược đồ vật lý và từ điển dữ liệu

DDL tạo 19 bảng, 26 khóa ngoại, các PK, khóa duy nhất ghép, CHECK, NOT NULL, DEFAULT và 3 filtered unique index. Các kiểu dữ liệu NVARCHAR cho văn bản tiếng Việt, VARCHAR cho mã, DECIMAL cho điểm/tiền, DATE và TIME(0) cho lịch, DATETIME2 cho thời điểm. Không dùng kiểu số dấu phẩy động để lưu tiền.

[Phụ lục A – Từ điển dữ liệu](phu-luc-a-tu-dien-du-lieu.md) gồm đầy đủ 116 cột, kiểu, ràng buộc, ý nghĩa và ví dụ giả lập. Đối chiếu tĩnh ERD–DDL và kiểm tra trực tiếp catalog trên cả hai database đều đạt 116/116 tên, kiểu và nullability, 17/17 IDENTITY đúng seed/increment, 4/4 DEFAULT, 19/19 PK, 14/14 UQ, 21/21 CHECK, 26/26 FK, 3/3 filtered unique index. FK và CHECK đang bật/trusted; FK NO ACTION. Các ràng buộc được mô tả theo DDL, không suy ra mọi tình huống nghiệp vụ từ metadata. Migration theo công cụ và ảnh ERD xuất chính thức vẫn còn phải hoàn thiện.

## 4. Cài đặt cơ sở dữ liệu và kết quả kiểm thử

### 4.1. Triển khai và dữ liệu thử nghiệm

CSDL được triển khai trên SQL Server; kiểm kê trực tiếp ngày 28/12/2026 sử dụng phiên bản 17.0.1000.7. Các ca SQL ngày 28/12 có ghi dữ liệu và kiểm thử phân quyền được thực hiện trên database `QuanLyDaoTaoTinChi_Benchmark` bằng dữ liệu giả lập riêng. Database chính `QuanLyDaoTaoTinChi` không bị thay đổi trong các đợt thử nghiệm này. Hai database có cùng số lượng dữ liệu tổng hợp đã kiểm đếm, nhưng không kết luận mọi bản ghi giống nhau.

| Đối tượng/dữ liệu | Số lượng | Trạng thái |
|---|---:|---|
| Bảng nghiệp vụ / khóa ngoại | 19 / 26 | Có mặt trên cả hai database |
| SinhVien tổng / benchmark | 100.003 / 100.000 | Đã kiểm đếm |
| DangKyTinChi tổng / benchmark | 10.005 / 10.000 | Đã kiểm đếm |
| LopTinChi tổng / benchmark | 290 / 286 | Đã kiểm đếm |
| Views / functions / procedures | 4 / 2 / 4 | Đã triển khai |
| Trigger đang bật / index bổ sung đang bật | 3 / 7 | Đã xác minh |
| Database role | 5 | Đã triển khai và kiểm thử trên Benchmark; database chính chưa áp dụng |

Script seed sinh dữ liệu lớn có tiền tố nhận diện riêng; dữ liệu không phải hồ sơ sinh viên thật. Mức 10.000 bản ghi giao dịch và 100.000 bản ghi ở bảng lớn đã đạt. Số liệu bảng là ảnh chụp trạng thái ngày 28/12. Thử nghiệm SQL ngày đó thực hiện trực tiếp trên server; ngày 29/12 có thêm 7 procedure V10 trên Benchmark, dữ liệu demo riêng và kiểm thử Java (chương 7).

### 4.2. View và function

| Đối tượng | Mục đích |
|---|---|
| vw_TongQuanLopTinChi | Lớp, học phần, kỳ và số chỗ còn lại để tra cứu |
| vw_DanhSachDangKyTinChi | Tổng hợp danh sách đăng ký theo lớp và sinh viên |
| vw_ChiTietHoaDonHocPhi | Tra cứu hóa đơn và dòng chi tiết |
| vw_ThongTinSinhVienCoBan | Thông tin sinh viên cơ bản, loại bỏ cột liên hệ nhạy cảm |
| fn_TongTinChiDangKy | Tính tổng tín chỉ đăng ký đang hoạt động trong học kỳ |
| fn_HocPhiDuKien | Tính học phí dự kiến theo học kỳ và đơn giá |

4 view và 2 function đã được xác minh có mặt; kết quả truy vấn cơ sở từng được ghi nhận trong ảnh SSMS ngày 24/12. Các view được cấp quyền đọc có chọn lọc; giới hạn theo từng giảng viên/sinh viên được bổ sung bằng procedure V10 và service (chương 7), chưa chứng minh toàn bộ phân quyền production.

### 4.3. Stored procedure và các điểm kiểm tra

| Procedure | Mục đích và xử lý chính |
|---|---|
| sp_DangKyTinChi | Kiểm tra tài khoản sinh viên, cửa sổ đăng ký, trạng thái lớp, trùng đăng ký, sĩ số, lịch và tiên quyết; ghi trong giao dịch |
| sp_HuyDangKyTinChi | Xác minh chủ sở hữu, hạn hủy và đăng ký chưa thuộc hóa đơn; đổi trạng thái HUY |
| sp_LapHoaDonHocPhi | Kiểm tra sinh viên/học kỳ/đơn giá, từ chối hóa đơn trùng; lập hóa đơn và chi tiết snapshot trong giao dịch |
| sp_ThanhToanHoaDonHocPhi | Kiểm tra hóa đơn chưa thanh toán, số tiền đúng toàn bộ; ghi nhận một giao dịch và xác minh trạng thái sau trigger |

Các thủ tục dùng TRY/CATCH, transaction, XACT_ABORT và rollback khi lỗi. Quy tắc tiên quyết thêm vào bản đang chạy trên Benchmark ngày 28/12, chưa triển khai lên database chính. Lỗi 51010 biểu thị thiếu ít nhất một tiên quyết trực tiếp đã đạt. Lỗi 51008 biểu thị trùng lịch; lỗi 51007 biểu thị hết chỗ.

### 4.4. Trigger và Audit

- `trg_DangKyTinChi_Audit`: ghi sự kiện 1201 cho INSERT/UPDATE/DELETE đăng ký. Thông tin thay đổi gồm ID, trạng thái và điểm, không đưa trường liên hệ cá nhân vào payload. Server Audit STARTED và database Audit Specification được bật.
- `trg_ThanhToan_KiemTraVaKhoaGiaoDich`: chỉ chấp nhận thanh toán đúng tổng hóa đơn chưa thanh toán, cập nhật trạng thái DA_THANH_TOAN; chặn sửa/xóa giao dịch.
- `trg_ChiTietHoaDon_KiemTraVaDongBoTongTien`: kiểm tra dòng hóa đơn khớp đăng ký, sinh viên, học kỳ và đơn giá; cập nhật tổng tiền; ngăn thay đổi chi tiết hóa đơn đã thanh toán.

Đã đọc trực tiếp Audit file theo event 1201 và ID fixture, xác nhận **6 sự kiện** thành công: 4 INSERT, 1 UPDATE và 1 DELETE chứa 4 ID. Đây là minh chứng audit đăng ký; không khẳng định audit bao phủ tất cả nghiệp vụ thanh toán. Lịch sử Audit và giá trị IDENTITY giữ lại theo cơ chế SQL Server, ngay cả khi fixture đã được dọn.

### 4.5. Phân quyền và bảo mật

Ngày 28/12 triển khai 5 role trên Benchmark bằng GRANT/REVOKE. Kiểm tra bằng principal WITHOUT LOGIN tạm, sau kiểm tra rollback; lượt này chưa gán role vào tài khoản thực.

| Role | Quyền trực tiếp | Ca quyền đạt |
|---|---:|---:|
| role_quan_tri | 81 | 11/11 |
| role_dao_tao | 6 | 11/11 |
| role_giang_vien | 1 | 11/11 |
| role_sinh_vien | 1 | 11/11 |
| role_ung_dung | 7 | 11/11 |
| **Tổng** | **96** | **55/55** |

Đối chiếu hai chiều với script không thiếu hoặc thừa quyền. Kiểm tra SELECT TOP(0) thực tế trên view/bảng; bốn trường hợp đọc TaiKhoan không được phép trả lỗi 229. Quyền EXECUTE được xác minh qua HAS_PERMS_BY_NAME, không phải gọi từng thủ tục ghi dữ liệu dưới mỗi principal. Sinh viên/giảng viên được cấp view tổng quan lớp, không trực tiếp đọc bảng tài khoản. Role ứng dụng chỉ sử dụng trong tầng ứng dụng tin cậy. Ngày 29/12 thêm 7 quyền EXECUTE qua V10 (role_ung_dung có 14 quyền trực tiếp), đã kiểm chứng JDBC login riêng, BCrypt và DAO tham số hóa trong chương 7. Bảng trên là minh chứng quyền tại ngày 28/12, không phải tổng grant hiện tại.

### 4.6. Kiểm thử các nghiệp vụ trọng tâm

| Nhóm | Kết quả đã chạy | Ví dụ minh họa |
|---|---:|---|
| Kiểm tra cấu trúc/toàn vẹn (smoke assertions) | 23/23 PASS | 19 bảng, 26 FK, đối soát hóa đơn, không vượt sĩ số sau dọn dẹp |
| Quyền | 55/55 PASS | Quyền đọc được cấp và quyền đọc bị từ chối |
| Procedure/trigger | 11/11 PASS | Đăng ký/hủy; hóa đơn; thanh toán đúng một lần |
| Tiên quyết | 14/14 PASS | 3,99 bị chặn 51010; 4,00 ở kỳ trước được phép |
| Trùng lịch | 6/6 PASS | 08:00–10:00 và 09:00–11:00 bị chặn 51008; 08:00–10:00 và 10:00–11:00 được phép |

Ví dụ kiểm thử hóa đơn: học phần 3 tín chỉ, giá 200.000 VND/tín chỉ, thành tiền 600.000 VND; sau khi thay đổi đơn giá thử nghiệm lên 210.000 VND, chi tiết hóa đơn vẫn giữ snapshot 200.000 VND và thành tiền 600.000 VND. Thanh toán thiếu một đồng bị từ chối (51114), thanh toán đủ ghi một giao dịch, thanh toán lần hai bị từ chối (51112), sửa giao dịch bị trigger chặn (51211).

Các ca nghiệp vụ dùng fixture tự sinh, được dọn theo FK hoặc rollback sau thực thi; đối chiếu số dòng cả 19 bảng trước/sau khớp, không còn fixture. Đây là các nhóm test có phạm vi khác nhau, không cộng thành số test Java/Testcontainers và không coi là bao phủ tất cả nhánh nghiệp vụ.

Nguồn minh chứng: [Bảng kết quả SQL ngày 28/12](ket-qua-kiem-thu-sql-2026-12-28.md), [script smoke test](../../database/tests/01-kiem-tra-cau-truc-va-toan-ven.sql), [script programmability](../../database/programmability/) và [script phân quyền](../../database/security/01-roles-permissions.sql). Bảng số liệu là tổng hợp thực nghiệm đã xác minh, chưa phải transcript gốc từng lần chạy.

## 5. Truy vấn nghiệp vụ và tối ưu hiệu năng

### 5.1. Hệ thống truy vấn

Script [01-truy-van-nghiep-vu.sql](../../database/queries/01-truy-van-nghiep-vu.sql) có Q01–Q22, đáp ứng ngưỡng 20 truy vấn nghiệp vụ về số lượng. Các nhóm kỹ thuật được đối chiếu:

| Kỹ thuật | Truy vấn | Câu hỏi minh họa |
|---|---|---|
| JOIN ≥ 3 bảng | Q02, Q08, Q12, Q14 | Lịch học theo lớp, danh sách lớp, tổng thu và doanh thu |
| OUTER JOIN | Q06, Q13, Q16 | Giữ cả lớp/hóa đơn/học phần chưa có bản ghi liên quan |
| GROUP BY + HAVING | Q13 | Hóa đơn nào có tổng không khớp chi tiết? |
| Truy vấn con tương quan | Q05, Q20, Q21 | Sinh viên chưa đăng ký, học phần chưa mở, học đủ học phần bắt buộc |
| CTE đệ quy | Q15 | Liệt kê chuỗi học phần tiên quyết (có chống lặp đường dẫn) |
| Window function | Q10 | Xếp hạng sinh viên theo tổng tín chỉ |
| NOT EXISTS hoặc phép chia | Q05, Q20, Q21 | Tìm thiếu đăng ký hay đăng ký đủ tất cả học phần yêu cầu |

Q15 là truy vấn hiển thị chuỗi tiên quyết; không đồng nhất với điều kiện chặn đăng ký trong procedure, hiện kiểm tra tất cả quan hệ tiên quyết trực tiếp. Cần chạy và lưu kết quả đại diện cho toàn bộ nhóm kỹ thuật nếu yêu cầu minh chứng từng truy vấn.

### 5.2. Chỉ mục và lý do chọn

Ba filtered unique index trong DDL bảo đảm tối đa một tài khoản gắn với mỗi sinh viên hoặc giảng viên, và chỉ một đăng ký DANG_KY cho một cặp sinh viên–lớp tín chỉ. 7 chỉ mục nonclustered bổ sung được xác minh đang bật:

| Index | Mục đích |
|---|---|
| IX_DangKyTinChi_LopTinChi_TrangThai | Đếm sĩ số theo lớp/trạng thái |
| IX_DangKyTinChi_SinhVien_TrangThai | Tra cứu đăng ký hoạt động và lịch/điểm của sinh viên |
| IX_LopTinChi_HocKy_TrangThai | Danh sách lớp mở theo học kỳ |
| IX_LichHoc_Phong_Thu_Ngay | Tra lịch phòng theo thứ và khoảng ngày |
| IX_HoaDonHocPhi_HocKy_TrangThai | Tra cứu hóa đơn theo học kỳ/trạng thái |
| IX_ChiTietHoaDon_MaHoaDon | Truy cập các dòng chi tiết theo hóa đơn |
| IX_LopTinChi_MaGiangVien_MaHocKy | Tra cứu lớp của giảng viên theo học kỳ |

Các index có khóa ghép và một số có INCLUDE để bao phủ cột cần tra cứu. Mục tiêu giảm đọc/tránh tra bảng bổ sung phải được kiểm chứng bằng plan và số liệu, không suy ra mọi index có lợi chỉ vì chúng tồn tại.

### 5.3. Phương pháp đo

Trên `QuanLyDaoTaoTinChi_Benchmark` ngày 26/12/2026, nhóm đo logical reads, CPU và elapsed time qua STATISTICS IO/TIME, có bật Actual Execution Plan theo xác nhận người thực hiện. Để so sánh hai phương án cần cùng dữ liệu, phạm vi lọc, trạng thái chỉ mục và đầu ra; elapsed time còn bị ảnh hưởng bởi cache, tải hệ thống và khối lượng kết quả SSMS hiển thị.

### 5.4. Kết quả của các index và đối chứng

| Truy vấn | Logical reads trước | Logical reads sau | CPU trước/sau (ms) | Elapsed trước/sau (ms) | Đánh giá |
|---|---:|---:|---|---|---|
| Q06 | 43 | 806 / 693 | 31 / 32,31 | 63 / 78,73 | Reads tăng, chưa chứng minh cải thiện |
| Q11 | 7 | 7 / 7 | 0 / 0,0 | 13 / 134,140 | Reads không đổi |

Q11 chỉ có workload hóa đơn nhỏ trên seed, nên được giữ làm đối chứng âm, không tự coi là truy vấn chậm đã tối ưu. Lần đo Q09 trước/sau index cũ dùng học kỳ chưa đồng nhất; học kỳ 1 không có đăng ký benchmark. Không dùng kết quả đó để kết luận lợi ích index.

### 5.5. Tối ưu Q09 bằng CTE thay scalar UDF

Bản cũ gọi `fn_TongTinChiDangKy` theo từng sinh viên. Bản thử nghiệm mới tổng hợp số tín chỉ theo MaSinhVien một lần bằng CTE rồi LEFT JOIN vào SinhVien.

Cả hai phương án trên database benchmark cùng dữ liệu, cùng trạng thái index, học kỳ MaHocKy = 3 (10.004 đăng ký hợp lệ). Kết quả trả về 100.003 dòng ở cả hai phương án, đối chiếu toàn bộ cho số sai khác bằng 0.

| Chỉ số | Scalar UDF | CTE | Mức giảm |
|---|---:|---:|---:|
| Logical reads | 242.058 | 2.740 | 98,87% |
| CPU (ms) | 594 | 188 | 68,35% |
| Elapsed (ms) | 1.043 | 589 | 43,53% |
| Dòng trả về | 100.003 | 100.003 | 0 sai khác |

Lần đo cho thấy giảm rõ logical reads, phù hợp với việc loại bỏ gọi hàm theo từng dòng; DangKyTinChi trong scalar UDF có scan count 100.003, 200.110 logical reads, trong bản CTE có 792 logical reads. Giữ nguyên hàm dùng chung; bản tối ưu là thay đổi ở truy vấn thử nghiệm, không phải chứng minh index giúp mọi truy vấn.

### 5.6. Đo đủ ba truy vấn chậm và lưu Actual Execution Plan (29/12)

Lượt đo mới trên Benchmark, học kỳ 3 cùng dữ liệu (100.003 SV, 10.005 đăng ký) và 7 index bổ sung đang bật; không thay đổi index hoặc xóa cache. So sánh toàn bộ dòng/cột, ghi IO/TIME tách lượt thu XML. Kết quả:

| Truy vấn | Dòng mỗi bản | Sai khác | Logical reads trước → sau | CPU ms | Elapsed ms |
|---|---:|---:|---:|---:|---:|
| Q09 | 100.003 | 0 | 242.058 → 2.740 | 610 → 234 | 1.003 → 448 |
| Q10 | 10.003 | 0 | 31.981 → 1.987 | 188 → 78 | 951 → 100 |
| Q22 | 100.003 | 0 | 1.932 → 2.635 | 25.110 → 204 | 27.430 → 310 |

Q09 tổng hợp bằng CTE, giảm 98,87% reads; Q10 tổng hợp trước khi JOIN và xếp hạng, giảm 93,79% reads (HASH JOIN cần đánh giá lại nếu phân bố dữ liệu đổi). Q22 chuyển scalar UDF sang tổng hợp tập hợp, giữ NULL nếu thiếu đơn giá và 0 khi không đăng ký; giảm 98,87% elapsed, tuy reads tăng, không coi là giảm IO. Một số plan có spill tempdb. Mỗi biến thể có một mẫu chính, không khẳng định hiệu năng production.

Sáu actual plan có runtime counters đã lưu trong [thư mục 29/12](../../database/performance/2026-12-29/) và [Measure.ps1](../../database/performance/2026-12-29/Measure.ps1) tái lập có guard và tự tìm học kỳ. [Bảng số liệu đầy đủ](../../database/performance/README.md). Đủ ba truy vấn đo trước/sau theo ngưỡng định lượng, Q06 và Q11 được giữ làm đối chứng không cải thiện.

## 6. Giao dịch, đồng thời và khả năng phục hồi

### 6.1. Bài toán tranh chấp chỗ cuối

Nếu hai sinh viên đồng thời đọc thấy một chỗ còn lại rồi ghi đăng ký bằng hai câu lệnh riêng không khóa, cả hai có thể vượt qua kiểm tra trước khi người kia ghi. Khi đó ràng buộc UNIQUE cặp sinh viên–lớp chỉ ngăn cùng một sinh viên đăng ký trùng, không ngăn hai sinh viên khác nhau vượt sĩ số. Cần bảo đảm việc xác định sĩ số và INSERT không thể xen kẽ sai.

### 6.2. Cách xử lý trong SQL Server

`sp_DangKyTinChi` bao bọc toàn bộ kiểm tra và ghi nhận trong transaction:
1. Kiểm tra tài khoản sinh viên hợp lệ.
2. Lấy application lock theo sinh viên (`SINHVIEN:<ID>`, chủ sở hữu transaction) để đồng bộ các thao tác của cùng sinh viên.
3. Đọc lớp với UPDLOCK, HOLDLOCK, lấy application lock theo lớp (`LOPTINCHI:<ID>`).
4. Kiểm tra trạng thái lớp, cửa sổ đăng ký, đăng ký trùng, sĩ số, trùng lịch và tiên quyết.
5. Khi đạt điều kiện mới INSERT, COMMIT; nếu lỗi thì ROLLBACK và THROW mã lỗi rõ ràng.

Filtered unique index bổ sung bảo vệ một đăng ký hoạt động cho một cặp sinh viên–lớp. Procedure hủy cũng phối hợp khóa theo sinh viên. Đây là thiết kế hướng đến nhất quán cho các luồng qua procedure; quyền trực tiếp vào bảng phải được hạn chế vì người gọi bỏ qua procedure có thể bỏ qua quy tắc liên bảng.

### 6.3. Thực nghiệm hai phiên

Đã sử dụng hai kết nối SQL Server độc lập trên Benchmark với lớp fixture chỉ còn một chỗ. Mỗi kịch bản chạy một lần; sau bổ sung tiên quyết, thực hiện một phép hồi quy nữa.

| Kịch bản | Phiên A | Phiên B | Sĩ số cuối |
|---|---|---|---|
| Không khóa, check-then-INSERT trực tiếp | Đọc còn 1 chỗ, INSERT thành công | Đọc còn 1 chỗ, INSERT thành công | **2/1** – vượt sĩ số |
| Dùng stored procedure | Đăng ký thành công | Chờ LCK_M_U, sau đó lỗi 51007 | **1/1** – đúng sĩ số |
| Hồi quy sau cập nhật tiên quyết | Đăng ký thành công | Chờ khóa và lỗi 51007 | **1/1** – đúng sĩ số |

Kịch bản không khóa được cố ý dựng trong fixture để tái hiện lỗi, không phải lỗi của procedure đang sử dụng. Kết quả xác minh giải pháp trong tình huống hai phiên giống mục tiêu của đề tài. Chưa thực hiện tải 50 client hoặc chứng minh không thể deadlock trong mọi kịch bản. Số dòng 19 bảng trước/sau được đối chiếu và smoke test vẫn 23/23.

### 6.4. Sao lưu, phục hồi và kiểm tra toàn vẹn

Đã diễn tập độc lập trên database fixture nhỏ gồm bảng Khoa và một dòng marker. Chọn đường dẫn SQL Server có quyền ghi và đánh giá dung lượng; hai DB và bản backup phát sinh khoảng 35,46 MiB. Không sao lưu hoặc phục hồi toàn bộ database đồ án lớn trong lần này.

| Bước | Kết quả |
|---|---|
| Full backup COPY_ONLY, CHECKSUM | Thành công, 3.629.056 byte |
| VERIFYONLY / FILELISTONLY | Thành công |
| Kiểm tra marker trước xóa | 1 |
| Mô phỏng xóa nhầm marker | 0 |
| RESTORE sang database mới với MOVE, CHECKSUM | Thành công |
| Marker phục hồi / marker tại nguồn | 1 / 0 |
| Trạng thái và DBCC CHECKDB | ONLINE, không báo lỗi |

Chuỗi 1 → 0 → 1 chứng minh dữ liệu marker được lấy lại từ bản sao lưu, không ghi đè database nguồn. Hai DB fixture, tệp MDF/LDF và backup thử nghiệm đã dọn. [Kịch bản tái lập sao lưu/phục hồi](../../database/backup/01-demo-sao-luu-phuc-hoi.sql) được soạn theo quy trình đã chạy, có guard và yêu cầu xác nhận dung lượng, nhưng chưa thực thi toàn bộ wrapper độc lập. Chưa chứng minh phục hồi toàn bộ DB đồ án.

### 6.5. Đánh giá

Kết quả đã xác nhận ba nghiệp vụ trọng tâm của nhóm ở mức ca đại diện: tiên quyết, trùng lịch và tranh chỗ cuối; kiểm toán đăng ký và sao lưu/phục hồi fixture cũng có kết quả. Chưa kiểm chứng mọi nhánh nghiệp vụ hay tải theo tiêu chí riêng nếu áp dụng. Kiểm thử tầng dữ liệu ứng dụng và dựng sạch được bổ sung ở chương 7; bảo mật triển khai production vẫn có giới hạn. Không cần chạy lại các ca đã đạt nếu không cần tái lập minh chứng.

## 7. Tích hợp ứng dụng và kiểm thử

### 7.1. Kiến trúc và môi trường

Java Swing (View và điều phối sự kiện), Service xác thực và kiểm tra vai trò, DAO truy cập SQL Server bằng JDBC tham số hóa. Các tác vụ CSDL chạy nền, tránh chặn luồng giao diện. Maven JDK 26.0.2.1, driver SQL Server 13.6.3.jre11; mã nguồn [app/](../../app/). Build thành công, 5 lớp ứng dụng và 2 lớp kiểm thử; đã xác nhận cửa sổ login thực sự mở.

### 7.2. Dựng sạch bằng migration

Flyway Maven Plugin 11.8.2 tổ chức V1–V10 gồm domain/schema, view, function, đăng ký, hóa đơn, trigger, index, role, seed nhỏ và API Swing. Audit bootstrap đặc quyền tách riêng; kiểm tra đúng database và schema. Trên DB QA độc lập, 10/10 migration thành công, lần hai không pending; đủ 19 bảng dbo, 19 PK, 26 FK, 3 trigger và 5 role. Bảng migration.flyway_schema_history là metadata, không thêm thực thể nghiệp vụ. Seed giả lập có một hóa đơn 600.000 đồng; không trùng khi chạy lại. QA được dọn. Không tái áp dụng migration sạch lên CSDL đang có dữ liệu. [Nguồn migration](../../database/migrations/README.md). Bản cập nhật V11 sửa thủ tục tìm sinh viên (11/11); V12 bổ sung hồ sơ hiển thị và tùy chọn hiện benchmark, dựng sạch 12/12 và lần hai không pending, giữ nguyên 19 bảng và quyền.

### 7.3. Phân quyền và tài khoản

Ứng dụng xác thực người dùng bằng BCrypt, giữ vai trò và mã tài khoản xác thực trong session. Tách danh tính ứng dụng SQL và người dùng nghiệp vụ. SQL login riêng có CHECK_POLICY, không sysadmin hoặc db_owner, thuộc role_ung_dung. Kết nối đưa qua biến môi trường tiến trình; secret lưu DPAPI cục bộ, không commit. TLS mã hóa; profile local được duyệt ngoại lệ xác minh chứng chỉ chỉ trên localhost/SQLEXPRESS/Benchmark. Mặc định strict; không dùng ngoại lệ từ xa. 7 procedure V10 cho tra cứu login theo tên, danh sách đăng ký, phân công lớp/roster, điểm, học phí và tìm sinh viên theo vai trò; chỉ EXECUTE cần thiết, không cấp đọc/ghi trực tiếp bảng TaiKhoan hoặc DangKyTinChi.

| Kiểm tra từ JDBC login thực tế | Kết quả |
|---|---|
| Database / sysadmin / db_owner | Benchmark / 0 / 0 |
| Role_ung_dung, quyền trực tiếp | Có / 14 |
| EXECUTE đã kiểm tra | 13/13 |
| SELECT view tổng quan | Thành công |
| SELECT TaiKhoan | Từ chối 229 |
| Truy cập database chính | Từ chối 916 |

Ứng dụng desktop hiện là demo trên máy tin cậy với dữ liệu giả lập; không phân phối thông tin đăng nhập SQL dùng chung. Procedure cũ tin ID do service đã xác thực truyền; nếu triển khai trên máy khách không đáng tin cần backend xác thực và kiểm tra quyền phía máy chủ. Không tuyên bố đây là phân quyền đa người dùng production.

### 7.4. Các luồng nghiệp vụ chính

| UC | Vai trò | Kết quả đã kiểm chứng |
|---|---|---|
| UC13 | Sinh viên | Xem lớp – PASS |
| UC14 | Sinh viên | Đăng ký – PASS |
| UC15 | Sinh viên | Hủy đăng ký – PASS |
| UC17 | Giảng viên | Nhập điểm 8,25, sinh viên tra cứu lại – PASS |
| UC19 | Quản trị viên/Sinh viên | Lập hóa đơn và xem chi tiết 600.000 đồng – PASS |
| UC20 | Quản trị viên | Thanh toán đủ, trạng thái đã thanh toán – PASS |

Cả ba vai trò demo đăng nhập BCrypt thật, 6/6 luồng chạy qua DAO/service với chính principal ứng dụng trên Benchmark; rollback các thao tác kiểm thử, giữ bộ demo nhỏ. Đây là kết quả kiểm thử tầng nghiệp vụ; đã mở thành công màn hình login. Trong diễn tập tương tác ngày 30/12, đối chiếu SQL Server ghi nhận một đăng ký đã hủy, một đăng ký hoạt động với điểm tổng kết 8,00/10, hóa đơn 600.000 đồng có một chi tiết và một giao dịch thanh toán, trạng thái DA_THANH_TOAN. Chưa trực tiếp quan sát/chụp màn hình hoặc xác nhận riêng các thao tác đọc GUI; không đánh đồng minh chứng dữ liệu với kiểm thử GUI tự động.

**Cải tiến demo V11:** lọc danh mục lớp, tự tải roster giảng viên, hiển thị hướng dẫn lớp chưa có đăng ký hợp lệ, tự hiển thị danh sách sinh viên và tìm theo mã hoặc tài khoản (tối đa 50). Đã biên dịch và kiểm chứng tìm kiếm qua JDBC riêng, diễn tập sau đó có kết quả ghi phù hợp ở DB; chưa có ảnh/video của các thao tác giao diện.

**Cải tiến V12:** Ẩn benchmark mặc định ở cả danh mục lớp và danh sách sinh viên, có tùy chọn hiện lại; hiển thị mã, tên hồ sơ, trạng thái, ngày, tiền và điểm theo định dạng tiếng Việt; giữ nguyên dữ liệu gốc cho các thao tác ghi. Bộ demo cục bộ gồm 5 sinh viên, 2 giảng viên, 4 lớp và học kỳ mới chưa lập hóa đơn, giữ giao dịch đã ghi. Đã kiểm tra 9/9 điều kiện qua JDBC quyền tối thiểu; chưa có ảnh/video đầy đủ.

### 7.5. Kiểm thử tự động

JUnit trên SQL Server thật (QA V10): **15/15 PASS, 0 lỗi, 0 bỏ qua, 21,37 giây**. Hồi quy cùng 15 ca trên QA V12 ngày 30/12: **15/15 PASS, 0 lỗi, 0 bỏ qua, 26,709 giây**, dựng sạch và dọn DB riêng. Các ca cụ thể gồm danh mục/xác thực, đăng ký, đăng ký trùng, đầy, trùng lịch, tiên quyết 3,99 và 4,00, hủy đúng/sai chủ, nhập điểm đúng/sai giảng viên, snapshot, thanh toán đủ/thiếu và vi phạm CHECK 0 tín chỉ. Dữ liệu fixture commit riêng, xác minh độc lập và dọn DB QA; không dùng mock. User QA tạm thuộc role_ung_dung, khác với login thực tế đã kiểm ở mục 7.3. [Kết quả chi tiết](ket-qua-kiem-thu-ung-dung-2026-12-29.md) và [hướng dẫn](../../app/README-Swing.md).

### 7.6. Giới hạn và khả năng triển khai

Đã có mã Swing, thao tác JDBC thật, dữ liệu giả lập và kết quả ghi nhận từ diễn tập người dùng; cần lưu ảnh/video của sáu luồng GUI. Chưa chạy Docker Compose/Testcontainers. Giảng viên đã chấp thuận Swing/JDBC thay cho ORM và OpenAPI/Swagger theo xác nhận của thành viên nhóm ngày 30/12; ứng dụng không triển khai hai công nghệ này. Chưa lưu văn bản xác nhận. Không dùng dữ liệu cá nhân thật; minh chứng được ghi từ SQL và thao tác ứng dụng trên dataset tự sinh.

## 8. Kết luận tạm thời

Đồ án đã hình thành nền tảng nghiệp vụ, cơ sở dữ liệu 19 bảng, 21 Use Case và 16 BR; CSDL có dữ liệu benchmark đạt ngưỡng. Các ca SQL, đồng thời, Audit, phục hồi fixture đã kiểm chứng, 3 truy vấn đo trước/sau có 6 actual plan và đầu ra tương đương. Migration V1–V12 dựng sạch, Java Swing đã biên dịch, 15 JUnit thật đạt và 6 luồng DAO/service với principal riêng chạy thành công.

Chưa coi đồ án là hoàn thành cuối kỳ: cần lưu minh chứng GUI, Docker/Testcontainers, xác nhận tiêu chí riêng với giảng viên và lưu minh chứng chấp thuận stack nếu có; hình ERD cuối của nhóm, đối chiếu phân công, khai báo AI, và đóng gói báo cáo PDF 30–50 trang, slide 15 phút, video ≤7 phút, tag final. Các hạn chế SQL được phân biệt với phần đã đạt; không cần thêm ca kiểm thử chỉ để tăng số lượng nếu đã đáp ứng tiêu chí.

### Phụ lục khai báo AI – đề xuất để nhóm xác nhận

| Hạng mục | Hỗ trợ AI đã quan sát | Người thực hiện/rà soát của nhóm |
|---|---|---|
| SQL và đo hiệu năng | Soạn script/fixture, tự động hóa kiểm thử, tổng hợp kết quả | Nhóm xác nhận phân công/PR thực tế |
| Báo cáo, từ điển, Use Case | Biên tập từ đặc tả đã duyệt, đối chiếu catalog, tạo hình và bảng minh chứng | Nhóm duyệt nội dung |
| Java và migration | Hỗ trợ mã nguồn DAO/Swing, cấu hình, migration và kiểm thử | Nhóm xác nhận đóng góp và review |
| ERD và chuẩn hóa | Chỉ ghi nhận hỗ trợ rà soát; cần nhóm xác nhận chính mình thiết kế và giải thích | Chưa xác nhận tên cá nhân |

Không tự gán tác giả hoặc tạo lịch sử đóng góp. Dữ liệu tự sinh; ghi nguồn mã/thư viện và quyết định thiết kế. Đây là bản dự thảo phụ lục, không phải tuyên bố đã hoàn tất quy định AI.

## Tài liệu nguồn dùng để biên tập

1. Slide Đồ án Cơ sở dữ liệu K75; [bản đối chiếu yêu cầu](../00-yeu-cau-do-an.md).
2. [Phân tích nghiệp vụ](../01-phan-tich-nghiep-vu.md).
3. [Thiết kế ERD](../02-thiet-ke-ERD.md) và [phân tích chuẩn hóa](../03-phan-tich-chuan-hoa-3nf.md).
4. [DDL và hướng dẫn triển khai](../../database/README.md).
5. [Phụ lục A – từ điển dữ liệu](phu-luc-a-tu-dien-du-lieu.md).
6. [Bảng kết quả kiểm thử ngày 28/12](ket-qua-kiem-thu-sql-2026-12-28.md).
7. [Số liệu hiệu năng Q06, Q09, Q11](../../database/performance/README.md).
8. [Ma trận đối chiếu yêu cầu và minh chứng](ma-tran-doi-chieu-yeu-cau-va-minh-chung.md).
9. [Kiểm thử ứng dụng 29/12](ket-qua-kiem-thu-ung-dung-2026-12-29.md), [Flyway migration](../../database/migrations/README.md) và [Java Swing](../../app/README-Swing.md).

Danh mục này giúp truy vết nguồn, chưa phải danh mục trích dẫn IEEE/APA cuối. Nhóm cần rà soát lý do thiết kế, giải thích SQL, khai báo AI và các đóng góp thực tế theo quy định học thuật trong slide.
