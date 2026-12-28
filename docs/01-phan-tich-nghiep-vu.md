# PHÂN TÍCH NGHIỆP VỤ
## Hệ thống quản lý đào tạo theo tín chỉ – Đề tài số 7

- Phiên bản: 1.3
- Trạng thái: Phân tích nghiệp vụ và thiết kế CSDL 19 bảng đã được duyệt; các chính sách đào tạo chưa có quy định chính thức tiếp tục được ghi nhận tại mục 11.
- Phạm vi: Tổng quan, mục tiêu, phạm vi, tác nhân, yêu cầu chức năng, Use Case, quy tắc nghiệp vụ và yêu cầu phi chức năng.

> Stack đã thống nhất: Java Swing, Apache NetBeans, Microsoft SQL Server, SQL Server Management Studio (SSMS) 22 và JDBC. SSMS là công cụ quản lý; Microsoft SQL Server Database Engine mới là dịch vụ quản trị/lưu trữ dữ liệu.

## 1. Tổng quan

### 1.1. Bối cảnh
Cơ sở đào tạo tổ chức hoạt động học tập theo hệ thống tín chỉ. Hoạt động này liên quan đến chương trình đào tạo, học phần, học kỳ, lớp học phần, lịch học, đăng ký của sinh viên, kết quả học tập và học phí. Dữ liệu có quan hệ chặt chẽ; các thao tác đăng ký có thể diễn ra đồng thời nên cần bảo đảm tính nhất quán.

### 1.2. Mục tiêu
Xây dựng hệ thống tập trung để:
- Quản lý danh mục đào tạo và chương trình đào tạo.
- Quản lý học kỳ, lớp học phần, giảng viên phụ trách và lịch học.
- Tiếp nhận và kiểm tra đăng ký học phần của sinh viên.
- Quản lý kết quả học tập.
- Theo dõi học phí theo số tín chỉ và đơn giá được cấu hình.
- Cung cấp tra cứu, thống kê và báo cáo phục vụ các vai trò liên quan.

### 1.3. Vấn đề CSDL trọng tâm
1. Kiểm tra điều kiện học phần tiên quyết khi đăng ký.
2. Phát hiện và ngăn đăng ký các lớp học phần có lịch trùng.
3. Bảo đảm sĩ số tối đa khi nhiều sinh viên đăng ký đồng thời.

Ba vấn đề trên phải được xử lý và kiểm thử bằng ràng buộc dữ liệu, truy vấn và giao dịch SQL Server, phối hợp với tầng nghiệp vụ Java; không chỉ kiểm tra ở giao diện.

## 2. Phạm vi hệ thống

### 2.1. Trong phạm vi
- Tài khoản và phân quyền người dùng.
- Quản lý khoa, ngành, lớp hành chính, sinh viên và giảng viên.
- Quản lý học phần, số tín chỉ và quan hệ tiên quyết.
- Quản lý chương trình đào tạo và các học phần thuộc chương trình.
- Quản lý học kỳ, lớp học phần, sĩ số, lịch học và phòng học.
- Đăng ký, hủy đăng ký học phần.
- Kiểm tra tiên quyết, trùng lịch và sĩ số.
- Nhập, cập nhật, tra cứu kết quả học tập.
- Tính và theo dõi học phí, hóa đơn và thanh toán.
- Thống kê, báo cáo và tra cứu theo quyền.

### 2.2. Ngoài phạm vi phiên bản đồ án
- Cổng thanh toán ngân hàng thực tế.
- Ứng dụng di động native.
- Tích hợp hệ thống định danh/SSO của trường.
- Đồng bộ dữ liệu trực tiếp với hệ thống quản lý đào tạo đang vận hành của trường.
- Xếp lịch tự động bằng thuật toán tối ưu.

Các nội dung ngoài phạm vi có thể được xem xét nếu giảng viên yêu cầu hoặc thời gian cho phép; không được coi là chức năng đã cam kết.

## 3. Tác nhân

| Mã | Tác nhân | Mô tả và quyền chính |
|---|---|---|
| ACT01 | Quản trị viên/Phòng đào tạo | Quản lý danh mục, chương trình, học kỳ, lớp học phần, lịch, đợt đăng ký và tra cứu báo cáo. |
| ACT02 | Giảng viên | Xem lớp được phân công, danh sách sinh viên và nhập/cập nhật điểm trong phạm vi được giao. |
| ACT03 | Sinh viên | Xem chương trình, học phần, lịch học; đăng ký/hủy lớp học phần; xem kết quả và học phí của bản thân. |

Ghi chú: Quản trị viên và nhân sự phòng đào tạo đang được gộp thành một tác nhân nghiệp vụ để giữ phạm vi đồ án vừa sức. Có thể tách vai trò khi đặc tả phân quyền chi tiết.

## 4. Yêu cầu chức năng

| Mã | Nhóm | Yêu cầu |
|---|---|---|
| FR01 | Tài khoản | Người dùng đăng nhập và đăng xuất. |
| FR02 | Phân quyền | Hệ thống giới hạn chức năng và dữ liệu theo vai trò. |
| FR03 | Danh mục | Quản trị viên quản lý khoa, ngành và lớp hành chính. |
| FR04 | Sinh viên | Quản trị viên thêm, sửa, tra cứu thông tin sinh viên. |
| FR05 | Giảng viên | Quản trị viên quản lý thông tin giảng viên. |
| FR06 | Học phần | Quản trị viên quản lý mã, tên và số tín chỉ học phần. |
| FR07 | Tiên quyết | Quản trị viên khai báo quan hệ học phần tiên quyết. |
| FR08 | Chương trình | Quản trị viên quản lý chương trình đào tạo theo ngành/khóa áp dụng. |
| FR09 | Cấu trúc chương trình | Quản trị viên gán học phần vào chương trình và phân loại bắt buộc/tự chọn. |
| FR10 | Học kỳ | Quản trị viên tạo và quản lý học kỳ, năm học và thời gian liên quan. |
| FR11 | Lớp học phần | Quản trị viên mở lớp học phần, gán giảng viên và đặt sĩ số tối đa. |
| FR12 | Lịch học | Quản trị viên khai báo lịch học, phòng học cho lớp học phần. |
| FR13 | Đăng ký | Sinh viên xem các lớp học phần được phép đăng ký trong đợt mở. |
| FR14 | Kiểm tra đăng ký | Hệ thống kiểm tra tiên quyết, trùng lịch, trạng thái lớp và sĩ số trước khi ghi nhận. |
| FR15 | Hủy đăng ký | Sinh viên hủy đăng ký khi đáp ứng điều kiện và thời hạn cho phép. |
| FR16 | Danh sách lớp | Giảng viên và quản trị viên xem danh sách sinh viên đã đăng ký theo quyền. |
| FR17 | Điểm | Giảng viên nhập và cập nhật điểm cho lớp được phân công. |
| FR18 | Tra cứu kết quả | Sinh viên xem kết quả học tập của bản thân. |
| FR19 | Học phí | Hệ thống tính khoản học phí theo số tín chỉ và đơn giá có hiệu lực. |
| FR20 | Thanh toán | Quản trị viên ghi nhận thanh toán và tra cứu công nợ/lịch sử thanh toán. |
| FR21 | Báo cáo | Quản trị viên thống kê đăng ký, sĩ số, kết quả học tập và học phí. |

## 5. Danh sách Use Case

Bản đề xuất có 21 Use Case.

| Mã | Use Case | Tác nhân chính | Kết quả |
|---|---|---|---|
| UC01 | Đăng nhập | Cả 3 tác nhân | Người dùng vào hệ thống theo vai trò. |
| UC02 | Đăng xuất | Cả 3 tác nhân | Kết thúc phiên làm việc. |
| UC03 | Quản lý danh mục khoa/ngành/lớp | Quản trị viên | Danh mục được cập nhật. |
| UC04 | Quản lý sinh viên | Quản trị viên | Hồ sơ sinh viên được quản lý. |
| UC05 | Quản lý giảng viên | Quản trị viên | Hồ sơ giảng viên được quản lý. |
| UC06 | Quản lý học phần | Quản trị viên | Danh mục học phần được cập nhật. |
| UC07 | Khai báo học phần tiên quyết | Quản trị viên | Quan hệ tiên quyết được lưu. |
| UC08 | Quản lý chương trình đào tạo | Quản trị viên | Chương trình đào tạo được cập nhật. |
| UC09 | Gán học phần vào chương trình | Quản trị viên | Cấu trúc chương trình được xác định. |
| UC10 | Quản lý học kỳ | Quản trị viên | Học kỳ được tạo/cập nhật. |
| UC11 | Mở lớp học phần | Quản trị viên | Lớp học phần được mở. |
| UC12 | Xếp lịch và phòng học | Quản trị viên | Lịch/phòng được gán cho lớp. |
| UC13 | Tra cứu lớp học phần mở | Sinh viên | Sinh viên xem lớp có thể đăng ký. |
| UC14 | Đăng ký học phần | Sinh viên | Đăng ký được ghi nhận hoặc bị từ chối kèm lý do. |
| UC15 | Hủy đăng ký học phần | Sinh viên | Đăng ký được hủy hợp lệ. |
| UC16 | Xem danh sách lớp học phần | Giảng viên | Danh sách sinh viên được hiển thị. |
| UC17 | Nhập/cập nhật điểm | Giảng viên | Điểm được lưu theo quyền. |
| UC18 | Xem kết quả học tập | Sinh viên | Kết quả cá nhân được hiển thị. |
| UC19 | Tính và xem học phí | Sinh viên, Quản trị viên | Khoản phải thu được xác định. |
| UC20 | Ghi nhận thanh toán | Quản trị viên | Thanh toán được ghi nhận. |
| UC21 | Xem báo cáo đào tạo | Quản trị viên | Báo cáo được tổng hợp. |

## 6. Đặc tả các Use Case trọng tâm

### UC14 – Đăng ký học phần
- **Tác nhân:** Sinh viên.
- **Tiền điều kiện:** Sinh viên đã đăng nhập; lớp học phần thuộc đợt/học kỳ cho phép đăng ký.
- **Luồng chính:**
  1. Sinh viên chọn lớp học phần.
  2. Tầng nghiệp vụ Java kiểm tra lớp còn mở đăng ký.
  3. Hệ thống kiểm tra điều kiện học phần tiên quyết theo kết quả đã ghi nhận.
  4. Hệ thống kiểm tra sinh viên chưa đăng ký trùng lớp.
  5. Hệ thống kiểm tra lịch học không trùng với các lớp sinh viên đã đăng ký.
  6. Tầng DAO gọi thao tác SQL Server trong transaction để kiểm tra/giữ chỗ an toàn.
  7. Hệ thống ghi nhận đăng ký và trả kết quả.
- **Luồng thay thế/ngoại lệ:**
  - Không đạt tiên quyết: từ chối và thông báo lý do.
  - Trùng lịch: từ chối.
  - Lớp đã đủ sĩ số: từ chối.
  - Lớp đóng đăng ký hoặc ngoài thời hạn: từ chối.
  - Lỗi giao dịch: rollback, không để lại đăng ký dở dang.
- **Hậu điều kiện:** Có một bản ghi đăng ký đang hoạt động; sĩ số không vượt giới hạn. Nếu sinh viên từng hủy lớp này, lần đăng ký mới được tạo thành bản ghi mới, không ghi đè lịch sử.

### UC15 – Hủy đăng ký học phần
- **Tác nhân:** Sinh viên.
- **Tiền điều kiện:** Có đăng ký của chính sinh viên và đang trong thời hạn được phép hủy.
- **Luồng chính:** Chọn đăng ký, tầng nghiệp vụ kiểm tra điều kiện hủy, DAO cập nhật trạng thái đăng ký thành `HUY` và giải phóng chỗ trong cùng giao dịch. Không xóa bản ghi đăng ký.
- **Ngoại lệ:** Không có đăng ký, hết hạn hủy hoặc lớp không cho phép hủy.
- **Hậu điều kiện:** Trạng thái đăng ký và số chỗ còn lại nhất quán.

### UC17 – Nhập/cập nhật điểm
- **Tác nhân:** Giảng viên.
- **Tiền điều kiện:** Giảng viên được phân công lớp học phần; sinh viên có đăng ký hợp lệ và không ở trạng thái đã hủy.
- **Luồng chính:** Chọn lớp, chọn sinh viên, nhập điểm tổng kết theo thang điểm 0–10; tầng nghiệp vụ kiểm tra quyền và dữ liệu, DAO lưu điểm, thời điểm cập nhật và tài khoản cập nhật ngay trên bản ghi đăng ký tín chỉ.
- **Ngoại lệ:** Không có quyền, sinh viên không thuộc lớp, đăng ký đã hủy hoặc điểm ngoài miền 0–10.
- **Hậu điều kiện:** Điểm hợp lệ được lưu và có dấu vết cập nhật.

### UC19 – Tính và xem học phí
- **Tác nhân:** Sinh viên, Quản trị viên.
- **Tiền điều kiện:** Có đăng ký tín chỉ còn hiệu lực tại thời điểm lập hóa đơn và đã cấu hình đơn giá áp dụng.
- **Luồng chính:** Quản trị viên lập tối đa một hóa đơn cho mỗi sinh viên trong một học kỳ. Hệ thống lấy các đăng ký còn hiệu lực tại thời điểm lập, xác định đơn giá áp dụng, lưu từng dòng chi tiết và tổng tiền. Thông tin chi tiết được giữ nguyên sau khi hóa đơn phát hành.
- **Ngoại lệ:** Chưa cấu hình đơn giá hoặc dữ liệu đăng ký chưa chốt.
- **Hậu điều kiện:** Hóa đơn và các dòng chi tiết được lưu để đối chiếu theo học kỳ, đăng ký, số tín chỉ và đơn giá tại thời điểm lập.

## 7. Quy tắc nghiệp vụ

| Mã | Quy tắc |
|---|---|
| BR01 | Mỗi sinh viên có một mã sinh viên duy nhất. |
| BR02 | Mỗi giảng viên có một mã giảng viên duy nhất. |
| BR03 | Mỗi học phần có một mã học phần duy nhất và số tín chỉ phải thuộc miền giá trị hợp lệ. |
| BR04 | Một sinh viên chỉ được có một đăng ký đang hoạt động đối với cùng một lớp tín chỉ. Nếu đã hủy, sinh viên có thể đăng ký lại bằng một bản ghi mới khi còn đủ điều kiện; lịch sử lần đăng ký trước được giữ lại. |
| BR05 | Chỉ được đăng ký lớp học phần đang mở và trong thời gian đăng ký cho phép. |
| BR06 | Mỗi học phần tiên quyết trực tiếp phải có ít nhất một đăng ký hợp lệ (DANG_KY), điểm tổng kết ≥ 4,00/10 ở học kỳ đã kết thúc trước ngày bắt đầu học kỳ đích và không muộn hơn ngày hiện tại. Đăng ký đã hủy, điểm NULL, điểm dưới 4,00 hoặc kết quả cùng kỳ/tương lai không được tính; nếu học lại, một lần đạt hợp lệ là đủ. Đây là quy tắc mô phỏng đã được người dùng duyệt ngày 28/12/2026, không thay thế toàn bộ quy chế và ngoại lệ của trường. |
| BR07 | Sinh viên không được có hai lớp học phần có khoảng thời gian học giao nhau trong cùng thời điểm. |
| BR08 | Số sinh viên đăng ký hợp lệ của lớp học phần không được vượt sĩ số tối đa. |
| BR09 | Việc kiểm tra sĩ số và ghi nhận đăng ký phải an toàn khi có nhiều yêu cầu đồng thời; không được vượt sĩ số do race condition. |
| BR10 | Hủy đăng ký chỉ được chấp nhận khi còn trong thời hạn và trạng thái cho phép hủy. |
| BR11 | Chỉ giảng viên được phân công mới được nhập/cập nhật điểm của lớp học phần đó. |
| BR12 | Hệ thống chỉ lưu điểm tổng kết cuối cùng theo thang điểm 0–10; chỉ giảng viên được phân công mới được nhập/cập nhật điểm. Thông tin tài khoản và thời điểm cập nhật được lưu cùng bản ghi đăng ký. |
| BR13 | Một lớp học phần phải thuộc một học kỳ và một học phần xác định. |
| BR14 | Lịch học của một lớp học phần phải tham chiếu phòng học và khung thời gian hợp lệ. |
| BR15 | Học phí được tính theo số tín chỉ tính phí nhân với đơn giá áp dụng tại thời điểm lập hóa đơn; chi tiết hóa đơn lưu ảnh chụp số tín chỉ, đơn giá và thành tiền để đối chiếu. |
| BR16 | Người dùng chỉ được xem/sửa dữ liệu nằm trong phạm vi quyền được cấp; sinh viên chỉ xem dữ liệu cá nhân. |

## 8. Yêu cầu phi chức năng

| Mã | Yêu cầu |
|---|---|
| NFR01 | Bảo mật mật khẩu: không lưu mật khẩu dạng văn bản thuần. |
| NFR02 | Phân quyền theo vai trò; kiểm tra quyền tại tầng nghiệp vụ Java và giới hạn truy cập dữ liệu tương ứng. |
| NFR03 | Tính toàn vẹn: khóa, ràng buộc và giao dịch SQL Server phải ngăn dữ liệu sai/lệch. |
| NFR04 | Tính nhất quán khi đăng ký đồng thời: không vượt sĩ số và không tạo đăng ký trùng. |
| NFR05 | Dễ bảo trì: tách lớp giao diện, điều phối/nghiệp vụ, model và truy cập dữ liệu. |
| NFR06 | Có các file script SQL để tạo, cập nhật cấu trúc CSDL và dữ liệu khởi tạo nhất quán trên môi trường mới. |
| NFR07 | Có kiểm thử cho nghiệp vụ chính và các tình huống lỗi. |
| NFR08 | Có quy trình backup/restore và hướng dẫn chạy dự án. |
| NFR09 | Ghi log các lỗi và thao tác quan trọng, tránh ghi thông tin bí mật. |
| NFR10 | Giao diện tiếng Việt, thông báo lỗi rõ ràng và dễ sử dụng. |

## 9. Kiến trúc ứng dụng dự kiến

Ứng dụng desktop Java Swing được chia thành các tầng để dễ học, phát triển nhóm và bảo trì:

| Tầng | Trách nhiệm | Công nghệ/thành phần |
|---|---|---|
| View | Hiển thị màn hình, nhận thao tác người dùng | Java Swing (JFrame, JPanel, JTable, dialog...) |
| Controller | Tiếp nhận sự kiện và điều phối luồng xử lý | Các lớp Controller hoặc listener |
| Model | Biểu diễn đối tượng nghiệp vụ/dữ liệu | Các lớp Java như SinhVien, HocPhan, LopHocPhan |
| DAO | Đọc/ghi dữ liệu, dùng PreparedStatement và quản lý transaction | JDBC, Microsoft SQL Server JDBC Driver |
| Database | Lưu trữ, khóa, ràng buộc, view/procedure khi cần | Microsoft SQL Server |

Quy ước: View không viết câu SQL trực tiếp. View gọi Controller; Controller sử dụng lớp nghiệp vụ/DAO phù hợp. DAO chịu trách nhiệm truy cập SQL Server qua JDBC. Các nghiệp vụ quan trọng phải được kiểm tra ở tầng nghiệp vụ và bảo vệ thêm bằng ràng buộc/giao dịch ở CSDL khi thích hợp.

## 10. Ma trận truy vết nghiệp vụ trọng tâm

| Vấn đề | Use Case | Quy tắc | Hướng kiểm soát dự kiến |
|---|---|---|---|
| Tiên quyết | UC14 | BR06 | `sp_DangKyTinChi` kiểm tra tất cả tiên quyết trực tiếp trước INSERT; thiếu một điều kiện trả 51010. |
| Trùng lịch | UC14 | BR07 | Truy vấn SQL kiểm tra giao nhau giữa các khoảng lịch đã đăng ký và lịch lớp mới. |
| Sĩ số đồng thời | UC14 | BR08, BR09 | Transaction SQL Server kết hợp khóa phù hợp/cập nhật có điều kiện; kiểm thử nhiều phiên đồng thời. |
| Đăng ký trùng | UC14 | BR04 | UNIQUE trên cặp sinh viên – lớp học phần. |
| Phân quyền nhập điểm | UC17 | BR11, BR12 | Controller/tầng nghiệp vụ kiểm tra phân công; lưu nhật ký thay đổi ở CSDL. |
| Học phí | UC19, UC20 | BR15 | Lưu đơn giá có hiệu lực theo thời gian/học kỳ và truy vết phép tính. |

## 11. Giả định và vấn đề cần xác nhận

Không tự ý đặt chính sách đào tạo khi chưa có quy định chính thức. Các điểm sau cần nhóm/giảng viên xác nhận trước khi khóa thiết kế dữ liệu:

1. Có yêu cầu phiên bản Java cụ thể không (ví dụ JDK 17 hay 21) và phiên bản NetBeans nào được dùng?
2. Phiên bản SQL Server Database Engine nào sẽ được cài trên máy chạy CSDL? SSMS 22 đã được thống nhất là công cụ quản lý.
3. Điều kiện tiên quyết đã chốt cho phạm vi mô phỏng ngày 28/12/2026 theo BR06; các ngoại lệ hoặc học đồng thời theo quy chế thực tế chưa nằm trong phạm vi này.
4. Có cho phép đăng ký lại học phần đã đạt không? Cách tính GPA khi học lại thế nào?
5. Có giới hạn số tín chỉ tối thiểu/tối đa mỗi học kỳ không?
6. Lịch học được biểu diễn theo tiết, giờ bắt đầu/kết thúc hay ca học? Có lịch học nhiều buổi/tuần không?
7. Quy tắc hủy đăng ký và thời hạn thêm/bớt học phần là gì?
8. Đơn giá tín chỉ khác nhau theo ngành, loại học phần hoặc năm học không?
9. Công thức điểm tổng kết, thang điểm và quy tắc làm tròn cụ thể?
10. Có cần quản lý miễn giảm học phí, học bổng, học phí nợ hoặc hoàn phí không?
11. Có yêu cầu nhiều cơ sở/khu vực, chương trình liên ngành hoặc học phần tương đương không?

## 12. Tiêu chí nghiệm thu phần phân tích

- [ ] Có ít nhất 3 tác nhân.
- [ ] Có ít nhất 15 Use Case.
- [ ] Có ít nhất 10 quy tắc nghiệp vụ đánh mã BR.
- [ ] Mỗi Use Case trọng tâm có tiền điều kiện, luồng chính, ngoại lệ và hậu điều kiện.
- [ ] Ba thách thức riêng của đề tài (tiên quyết, trùng lịch, sĩ số đồng thời) được mô tả rõ.
- [ ] Có yêu cầu phi chức năng.
- [ ] Các giả định/chính sách chưa rõ được ghi thành câu hỏi mở.
- [ ] Nhóm và giảng viên xác nhận phạm vi trước khi chuyển sang thiết kế ERD.

## 13. Lịch sử thay đổi
- 1.0: Tạo bản phân tích nghiệp vụ đầu tiên; nội dung được nhóm duyệt.
- 1.1: Chốt stack Java Swing, NetBeans, SQL Server, SSMS 22, JDBC; cập nhật kiến trúc ứng dụng, UC trọng tâm, yêu cầu phi chức năng và các câu hỏi mở cho phù hợp.


## 14. Quyết định thiết kế cơ sở dữ liệu đã được duyệt

Thiết kế cơ sở dữ liệu phiên bản hiện tại gồm 19 bảng, được mô tả đầy đủ tại `docs/02-thiet-ke-ERD.md`. Các quyết định chính:

- Gộp vai trò vào trường `TaiKhoan.VaiTro`; ba giá trị được hỗ trợ là `QUAN_TRI`, `SINH_VIEN`, `GIANG_VIEN`.
- Gộp thông tin năm học vào `HocKy.TenNamHoc`; không tạo bảng `NamHoc` riêng trong phạm vi thiết kế hiện tại.
- Gộp điểm tổng kết vào `DangKyTinChi`; chỉ lưu một điểm tổng kết theo thang 0–10 cùng thời điểm và tài khoản cập nhật.
- Đổi tên các bảng để dễ hiểu: `ChuongTrinhHoc`, `LopSinhVien`, `HocPhanChuongTrinh`, `LopTinChi`, `DangKyTinChi`, `DonGiaHocPhi`.
- Sinh viên được đăng ký và hủy lớp tín chỉ. Đăng ký lại tạo bản ghi mới; bản ghi cũ được giữ với trạng thái `HUY`. Chỉ một đăng ký đang hoạt động cho mỗi cặp sinh viên – lớp tín chỉ.
- Mỗi sinh viên có tối đa một hóa đơn mỗi học kỳ. Hóa đơn được lập bởi tài khoản quản trị viên và có các dòng `ChiTietHoaDon` để lưu học phần, số tín chỉ, đơn giá và thành tiền tại thời điểm lập.
- Mỗi hóa đơn chỉ có tối đa một lần thanh toán; thanh toán phải bằng toàn bộ tổng tiền hóa đơn, không hỗ trợ thanh toán từng phần.
- Hóa đơn đã phát hành không tự động thay đổi khi sinh viên hủy hoặc thay đổi đăng ký sau đó. Nếu cần điều chỉnh, quản trị viên thực hiện quy trình riêng và phải giữ nguyên hóa đơn gốc.
- Các ràng buộc liên bảng như tổng hóa đơn bằng tổng chi tiết, sĩ số, trùng lịch và điều kiện tiên quyết phải được kiểm tra bằng tầng nghiệp vụ và/hoặc transaction phù hợp; không giả định rằng CHECK constraint đơn lẻ có thể bảo đảm các quy tắc này.

## 15. Lịch sử thay đổi
- 1.0: Tạo bản phân tích nghiệp vụ đầu tiên; nội dung được nhóm duyệt.
- 1.1: Chốt stack Java Swing, NetBeans, SQL Server, SSMS 22, JDBC; cập nhật kiến trúc ứng dụng, UC trọng tâm, yêu cầu phi chức năng và các câu hỏi mở cho phù hợp.
- 1.2: Đồng bộ phân tích nghiệp vụ với thiết kế CSDL 19 bảng đã được duyệt; làm rõ đăng ký lại sau khi hủy, lưu điểm tổng kết, lập hóa đơn chi tiết và thanh toán một lần đủ tiền.
