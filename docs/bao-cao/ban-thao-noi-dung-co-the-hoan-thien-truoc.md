# BẢN THẢO NỘI DUNG BÁO CÁO – PHẦN CÓ THỂ HOÀN THIỆN TRƯỚC

> **Trạng thái: NHÁP – chưa phải báo cáo cuối.** Tài liệu này tập hợp nội dung có thể viết dựa trên phân tích nghiệp vụ, thiết kế ERD và phân tích chuẩn hóa đã lưu trong repository. Các kết quả thực nghiệm chưa có minh chứng không được mô tả là đã hoàn thành. Phần ứng dụng Java sẽ được bổ sung sau khi kiểm tra mã nguồn dự án NetBeans.

## 1. Tổng quan đề tài

### 1.1. Bối cảnh và lý do chọn đề tài

Đào tạo theo hệ thống tín chỉ phát sinh nhiều nhóm dữ liệu có quan hệ với nhau, gồm chương trình đào tạo, học phần, học kỳ, lớp học phần, lịch học, đăng ký, kết quả học tập và học phí. Các thao tác như đăng ký lớp học phần có thể được gửi đồng thời; nếu chỉ kiểm tra ở giao diện, hệ thống có nguy cơ ghi nhận đăng ký trùng hoặc vượt sĩ số.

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

**Lưu ý đối chiếu yêu cầu:** Slide môn học có tiêu chí ORM, OpenAPI/Swagger, Docker Compose và Testcontainers. Stack JDBC/Java Swing hiện tại chưa tự động đáp ứng các tiêu chí ORM và OpenAPI/Swagger. Nhóm cần xác nhận cách xử lý khác biệt này với giảng viên; không trình bày JDBC như ORM hoặc tuyên bố đã có Swagger khi chưa triển khai.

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

Bản phân tích xác định 21 Use Case (UC01–UC21), lớn hơn mức tối thiểu 15 Use Case trong yêu cầu môn học. Các Use Case trọng tâm được đặc tả gồm:
- **UC14 – Đăng ký học phần:** kiểm tra lớp mở đăng ký, điều kiện tiên quyết, đăng ký trùng, lịch học và sĩ số; ghi nhận trong giao dịch để tránh trạng thái dở dang.
- **UC15 – Hủy đăng ký học phần:** kiểm tra điều kiện và thời hạn; chuyển trạng thái sang HUY, không xóa lịch sử.
- **UC17 – Nhập/cập nhật điểm:** chỉ giảng viên được phân công mới được thao tác; điểm tổng kết theo thang 0–10.
- **UC19 – Tính và xem học phí:** lập tối đa một hóa đơn cho mỗi sinh viên trong một học kỳ; lưu các dòng chi tiết và thông tin đơn giá tại thời điểm lập.

### 2.4. Quy tắc nghiệp vụ

Tài liệu phân tích đã xác định 16 quy tắc BR01–BR16. Những quy tắc quan trọng gồm:
- Mã sinh viên, mã giảng viên và mã học phần phải duy nhất.
- Một sinh viên chỉ có một đăng ký đang hoạt động cho cùng một lớp tín chỉ; nếu hủy rồi đăng ký lại thì tạo bản ghi mới để giữ lịch sử.
- Chỉ đăng ký lớp đang mở và trong thời gian cho phép.
- Phải đáp ứng điều kiện học phần tiên quyết.
- Không được có lịch học giao nhau.
- Số đăng ký hợp lệ không vượt sĩ số tối đa.
- Kiểm tra sĩ số và ghi nhận đăng ký phải an toàn khi có nhiều yêu cầu đồng thời.
- Chỉ giảng viên được phân công mới được nhập/cập nhật điểm.
- Học phí được tính theo số tín chỉ tính phí nhân đơn giá áp dụng tại thời điểm lập; chi tiết hóa đơn lưu ảnh chụp dữ liệu để đối chiếu.
- Người dùng chỉ được truy cập dữ liệu thuộc phạm vi quyền của mình.

### 2.5. Yêu cầu phi chức năng

Các yêu cầu phi chức năng tập trung vào bảo mật mật khẩu, phân quyền, toàn vẹn dữ liệu, nhất quán khi đăng ký đồng thời, kiến trúc dễ bảo trì, khả năng tạo/cập nhật CSDL nhất quán, kiểm thử nghiệp vụ, backup/restore, ghi log an toàn và giao diện tiếng Việt.

## 3. Thiết kế cơ sở dữ liệu

### 3.1. Quy mô và nguyên tắc thiết kế

Nhóm đã duyệt thiết kế gồm **19 bảng**. Mô hình tách các nhóm dữ liệu cơ cấu tổ chức và tài khoản; chương trình đào tạo và học phần; học kỳ, lớp tín chỉ, phòng và lịch; đăng ký/kết quả; đơn giá, hóa đơn, chi tiết hóa đơn và thanh toán.

Thiết kế sử dụng khóa chính, khóa ngoại, khóa duy nhất và các ràng buộc phù hợp để giảm dữ liệu lặp, duy trì quan hệ giữa các thực thể và bảo vệ lịch sử học tập/tài chính. Chi tiết tên bảng, thuộc tính, khóa và quan hệ được trình bày trong tài liệu [Thiết kế ERD 19 bảng](../02-thiet-ke-ERD.md).

### 3.2. Một số quyết định nghiệp vụ có ảnh hưởng đến mô hình

- Lịch sử đăng ký được giữ lại; hủy đăng ký là thay đổi trạng thái chứ không xóa bản ghi.
- Một sinh viên chỉ có một đăng ký đang hoạt động cho một lớp tín chỉ; chỉ mục duy nhất có điều kiện hỗ trợ quy tắc này.
- Hóa đơn được lập theo sinh viên và học kỳ; một hóa đơn được thanh toán một lần, toàn bộ số tiền.
- Chi tiết hóa đơn lưu số tín chỉ tính phí, đơn giá áp dụng và thành tiền tại thời điểm lập để không làm thay đổi chứng từ cũ khi đơn giá hiện tại thay đổi.
- Không bổ sung bảng ngoài 19 bảng đã duyệt nếu chưa có quyết định thay đổi thiết kế.

### 3.3. Chuẩn hóa và phụ thuộc hàm

Tài liệu phân tích chuẩn hóa đã lập ma trận phụ thuộc hàm cho 19 bảng và trình bày chứng minh chi tiết trên các bảng tiêu biểu như SinhVien, LopTinChi, DonGiaHocPhi, HocPhanChuongTrinh và TaiKhoan.

Ví dụ, trong bảng SinhVien, mã sinh viên và mã sinh viên nghiệp vụ được xác định là các khóa ứng viên; mỗi khóa xác định các thuộc tính còn lại của hồ sơ sinh viên. Tên lớp, tên chương trình và tên ngành không được lặp trực tiếp trong bảng SinhVien mà được truy xuất qua khóa ngoại.

Trong bảng LopTinChi, mã lớp tín chỉ là khóa chính; tổ hợp học phần, học kỳ và nhóm được khai báo duy nhất theo quy tắc định danh đã thống nhất. Trong bảng DonGiaHocPhi, mã đơn giá và tổ hợp học kỳ–nhóm học phần xác định đơn giá áp dụng.

Thiết kế tránh lưu lặp các thuộc tính mô tả của bảng cha trong bảng con. Một số giá trị dẫn xuất được lưu có kiểm soát:
- ChiTietHoaDon.ThanhTien là tích của số tín chỉ tính phí và đơn giá áp dụng; ràng buộc cùng dòng kiểm tra công thức.
- HoaDonHocPhi.TongTien là tổng hợp các dòng chi tiết được lưu tại thời điểm phát hành để bảo toàn giá trị lịch sử. Việc đối chiếu tổng tiền phải được thực hiện trong quy trình lập hóa đơn/giao dịch, không thể chỉ dựa vào CHECK constraint thông thường.

### 3.4. Giới hạn toàn vẹn cần xử lý ở tầng nghiệp vụ

Một số quy tắc liên bảng hoặc nhiều dòng không thể được bảo đảm chỉ bằng PK/FK/UNIQUE/CHECK đơn giản, ví dụ tổng hóa đơn phải bằng tổng chi tiết, số tiền thanh toán phải bằng tổng hóa đơn, chi tiết hóa đơn phải thuộc đúng sinh viên/học kỳ, kiểm tra sĩ số, trùng lịch và tiên quyết. Các quy tắc này cần được thực thi bằng transaction, stored procedure, trigger phù hợp và kiểm thử trên SQL Server.

DDL hiện khai báo 26 khóa ngoại không chỉ định tường minh ON DELETE/ON UPDATE; SQL Server áp dụng hành vi mặc định NO ACTION. Điều này ngăn xóa/cập nhật bản ghi cha khi còn bản ghi con tham chiếu, phù hợp với việc bảo toàn hồ sơ và chứng từ. Nếu thay đổi chính sách xóa/cập nhật, cần đánh giá từng quan hệ và cập nhật migration/tài liệu.

## 4. Phần triển khai CSDL – trạng thái tại thời điểm soạn thảo

Repository hiện có script tạo 19 bảng, dữ liệu mẫu, 4 view, 2 function, 4 stored procedure, 3 trigger, 7 nonclustered index, 5 database role, 22 truy vấn nghiệp vụ, script diagnostics và 23 smoke assertions.

Người dùng đã xác nhận trước đó rằng schema 19 bảng và dữ liệu mẫu cơ sở đã chạy thành công. Tuy nhiên, các script view/function/procedure/trigger/index/security mới được viết và lưu trong repository, chưa có bằng chứng chạy xác minh trên SQL Server trong đợt rà soát này. Vì vậy, báo cáo chỉ ghi nhận đây là các script đã xây dựng, không khẳng định kết quả thực thi thành công.

Các nội dung còn cần minh chứng gồm kiểm thử quyền bằng principal riêng, kiểm thử audit, kiểm thử giao dịch đồng thời bằng hai phiên SQL, đo execution plan/logical reads trước và sau tối ưu, nạp dữ liệu lớn và backup/restore.

## 5. Truy vấn, tối ưu và kiểm thử – trạng thái tại thời điểm soạn thảo

Đã chuẩn bị 22 truy vấn nghiệp vụ và 7 nonclustered index ứng viên. Chưa có kết quả thực thi, execution plan hoặc số liệu logical reads/time để kết luận truy vấn đã được tối ưu. Script 23 smoke assertions là kiểm tra SQL ở mức cơ bản; chưa thay thế yêu cầu tối thiểu 15 kiểm thử tự động tầng dữ liệu trên CSDL thật.

## 6. Giao dịch và truy cập đồng thời – trạng thái tại thời điểm soạn thảo

Nghiệp vụ đăng ký tín chỉ là trọng tâm của xử lý đồng thời do nhiều sinh viên có thể đăng ký cùng lớp trong thời gian ngắn. Thiết kế yêu cầu thao tác kiểm tra điều kiện, giữ chỗ và ghi nhận đăng ký được thực hiện trong transaction; cần kiểm thử bằng hai phiên SQL hoặc công cụ tải để chứng minh không vượt sĩ số và không tạo đăng ký đang hoạt động trùng.

Tại thời điểm soạn thảo, chưa có biên bản chạy kiểm thử đồng thời, nên chưa kết luận vấn đề đã được tái hiện và khắc phục thành công.

## 7. Ứng dụng Java – nội dung chờ đối chiếu mã nguồn

Phần này sẽ được bổ sung sau khi kiểm tra dự án Maven/NetBeans do nhóm cung cấp: cấu trúc package, giao diện Swing thực tế, cấu hình JDBC, xác thực BCrypt, DAO/service, các nghiệp vụ đã kết nối SQL Server, cách gọi stored procedure và kết quả chạy thử. Không suy diễn chức năng ứng dụng chỉ từ tên file hoặc cấu trúc thư mục.

## 8. Kết luận tạm thời

Đồ án đã có nền tảng phân tích nghiệp vụ, thiết kế ERD 19 bảng và phân tích chuẩn hóa. Các script SQL mở rộng, truy vấn và kiểm tra đã được chuẩn bị trong repository. Những phần cần hoàn thiện tiếp theo là kiểm chứng thực thi trên SQL Server, dữ liệu lớn, đo hiệu năng, kiểm thử đồng thời, phân quyền, backup/restore, kiểm thử tự động và tích hợp đầy đủ ứng dụng Java Swing.

Bản thảo này chỉ là nội dung có thể chuẩn bị trước từ tài liệu hiện có. Trước khi nộp bản cuối, nhóm cần bổ sung hình ERD, từ điển dữ liệu đã đối chiếu DDL, ảnh chụp SSMS/ứng dụng, kết quả kiểm thử và các phụ lục theo yêu cầu giảng viên.

## Tài liệu nội bộ dùng để biên tập

1. [Phân tích nghiệp vụ](../01-phan-tich-nghiep-vu.md).
2. [Thiết kế ERD 19 bảng](../02-thiet-ke-ERD.md).
3. [Phân tích chuẩn hóa 3NF](../03-phan-tich-chuan-hoa-3nf.md).
4. [Yêu cầu đồ án từ slide](../00-yeu-cau-do-an.md).
5. [Hướng dẫn và trạng thái database](../../database/README.md).
