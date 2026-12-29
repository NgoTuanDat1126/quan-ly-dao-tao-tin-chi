# Kết quả kiểm thử ứng dụng và dựng sạch – 29/12/2026

**Trạng thái: ĐÃ THỰC THI theo phạm vi ghi dưới đây; CHỜ DUYỆT trình bày.** Nguồn mã và hướng dẫn được đồng bộ vào commit [b28a4bd](https://github.com/NgoTuanDat1126/quan-ly-dao-tao-tin-chi/commit/b28a4bdc729a3cfacf45caaf25f8bf5a5a0b1faa). Dữ liệu đều giả lập; không công bố mật khẩu, tên máy hoặc dữ liệu sinh viên thật.

## 1. Dựng sạch

Flyway Maven Plugin 11.8.2, Microsoft JDBC 13.6.3.jre11, SQL Server Express. Database QA tên riêng được tạo và dọn độc lập, không tác động database chính. Lượt cuối: V1–V10 áp dụng đủ 10/10 (0,752 s theo Flyway); lần chạy lại không có migration pending.

| Kiểm tra | Quan sát |
|---|---|
| Bảng nghiệp vụ dbo | 19 đúng danh sách |
| PK / FK | 19 / 26 |
| Bảng lịch sử | migration.flyway_schema_history, metadata không phải bảng ERD |
| Trigger / DB Audit / role | 3 bật / bật / 5 |
| Seed nhỏ | 1 sinh viên, 1 đăng ký, hóa đơn mẫu đã thanh toán 600.000 đồng |
| Dữ liệu trùng sau lượt hai | 0 |
| Database QA còn lại | 0 |

Nguồn [migration](../../database/migrations/README.md). Tách Audit bootstrap khỏi migration, không chạy chuỗi tạo sạch lên DB có dữ liệu. Không chạy Docker hoặc seed benchmark trong lần dựng sạch.

## 2. Kiểm thử tầng dữ liệu ứng dụng

Maven BUILD SUCCESS, JDK 26.0.2.1, 5 lớp ứng dụng và 2 lớp kiểm thử. JUnit chạy trên SQL Server thật trong DB QA V10: **15 đạt, 0 lỗi, 0 bỏ qua, 21,37 giây**. User kiểm thử tạm thuộc role_ung_dung; chưa phải đăng nhập SQL thật ở lượt này.

| # | Ca kiểm thử | Kết quả |
|---:|---|---|
| 1 | Danh mục lớp và xác thực BCrypt đúng/sai | PASS |
| 2 | Đăng ký hợp lệ | PASS |
| 3 | Đăng ký trùng (51006) | PASS |
| 4 | Hết chỗ (51007) | PASS |
| 5 | Trùng lịch (51008) | PASS |
| 6 | Tiên quyết 3,99 bị từ chối (51010) | PASS |
| 7 | Tiên quyết 4,00 được chấp nhận | PASS |
| 8 | Hủy hợp lệ | PASS |
| 9 | Hủy sai chủ sở hữu (51013) | PASS |
| 10 | Giảng viên phụ trách nhập 8,25, lưu người nhập và thời điểm | PASS |
| 11 | Giảng viên không phụ trách bị từ chối, dữ liệu không đổi | PASS |
| 12 | Snapshot hóa đơn giữ nguyên khi thay đổi đơn giá | PASS |
| 13 | Thanh toán đủ | PASS |
| 14 | Thanh toán thiếu (51114) | PASS |
| 15 | Vi phạm CHECK thật khi thêm học phần 0 tín chỉ | PASS |

[Kịch bản và mã test](../../app/README-Swing.md). Đã kiểm tra trên DB thật bằng JDBC, không phải mock; chưa chạy Testcontainers. Dashboard Swing mở màn hình đăng nhập thực tế; chưa có biên nhận thao tác sáu luồng bằng chuột.

## 3. Principal ứng dụng và kiểm thử DAO/service

Triển khai riêng 7 stored procedure V10 và grant EXECUTE trên Benchmark, không replay V1–V9. Đã kiểm tra bằng SQL login riêng, mật khẩu mạnh, CHECK_POLICY bật và DPAPI cục bộ; không công bố secret. TLS vẫn mã hóa; chỉ profile local với localhost/SQLEXPRESS/Benchmark và SQL Authentication được dùng ngoại lệ không xác minh chứng chỉ theo chấp thuận. Mặc định strict; không dùng ngoại lệ cho môi trường từ xa hoặc sản phẩm triển khai thật.

| Kiểm tra JDBC thực tế | Kết quả |
|---|---|
| Đúng DB Benchmark; sysadmin / db_owner | PASS; 0 / 0 |
| Server role bổ sung; membership role_ung_dung | 0; PASS |
| Quyền trực tiếp của role | 14 |
| Quyền EXECUTE kiểm tra | 13/13 |
| Đọc view tổng quan | PASS |
| SELECT trực tiếp TaiKhoan | Từ chối 229 |
| Truy cập database chính | Từ chối 916 |

Ba tài khoản nghiệp vụ giả lập đăng nhập BCrypt thật. Sau đó, các luồng dưới đây chạy qua đúng DAO/service với principal ứng dụng, rollback giao dịch kiểm thử.

| UC | Thao tác | Quan sát |
|---|---|---|
| UC13 | Xem danh mục lớp | PASS |
| UC14 | Đăng ký | PASS |
| UC15 | Hủy đăng ký | PASS |
| UC17 | Nhập điểm 8,25, sinh viên tra cứu lại | PASS |
| UC19 | Lập hóa đơn, xem chi tiết | PASS, 600.000 đồng |
| UC20 | Thanh toán đủ | PASS, trạng thái đã thanh toán |

Sau rollback còn 10.005 đăng ký, 2 hóa đơn, 1 thanh toán như trước lượt thao tác; bộ dữ liệu demo giả lập nhỏ được giữ riêng để sử dụng tiếp. Không sửa database chính. Kết quả này chứng minh tầng dữ liệu/nghiệp vụ và đăng nhập thực tế, không chứng minh đủ sáu lượt thao tác GUI. Dữ liệu demo có cửa sổ đăng ký hữu hạn; cần kiểm tra trước khi trình diễn.

## 4. Những phần chưa xác minh

- Sáu luồng thao tác trực tiếp qua GUI cần diễn tập với accounts demo cục bộ; không cần lặp toàn bộ 15 JUnit đã đạt.
- Chưa có kết quả Docker Compose/Testcontainers; làm rõ ORM/OpenAPI theo stack Swing/JDBC với giảng viên.
- Không phân phối shared SQL credential; ứng dụng desktop hiện dùng tầng tin cậy trên máy demo. Cần backend xác thực/phân quyền khác để triển khai cho máy khách không đáng tin.

## 5. Cải tiến demo sau phản hồi người dùng (V11)

Chỉ ALTER thủ tục tìm sinh viên, trả tối đa 50 dòng với mã SV và tên tài khoản, giữ chặn quyền quản trị. Maven compile PASS, JDBC principal thật kiểm tra tìm trống (50), phần mã (50), tên tài khoản và mã chính xác (1 mỗi lượt); người không phải quản trị bị chặn 51307. Flyway V1–V11 dựng sạch 11/11, lần hai không pending; 19 bảng, 19 PK, 26 FK, 3 trigger, 5 role, Audit, seed và kiểm tra V10/V11 PASS, QA dọn 0. Swing tự tải roster và có bộ lọc lớp; lớp trống vì đăng ký đã hủy là hành vi đúng, không được nhập điểm cho đăng ký HUY. Không chạy lại 15 JUnit hoặc xác nhận đủ thao tác GUI mới; kết quả V10 ở mục 2–3 là lịch sử của lượt đó.

## 6. Diễn tập trực tiếp với người dùng (30/12/2026)

Đối chiếu chỉ đọc trên cơ sở dữ liệu Benchmark sau hai lượt thao tác do người dùng thực hiện theo hướng dẫn:

| Kết quả nghiệp vụ | Quan sát ở SQL Server |
|---|---|
| Đăng ký và hủy | 1 đăng ký HUY, 1 đăng ký DANG_KY |
| Nhập điểm | Điểm tổng kết của đăng ký hoạt động: 8,00/10 |
| Lập hóa đơn | Tổng 600.000 đồng, 1 chi tiết |
| Ghi nhận thanh toán mô phỏng | 1 giao dịch, hóa đơn DA_THANH_TOAN |

Không thực hiện ghi dữ liệu trong lượt kiểm chứng này. Kết quả là minh chứng dữ liệu của diễn tập với người dùng; chưa có ảnh/video hoặc xác nhận độc lập từng thao tác đọc (tra cứu lớp, xem hóa đơn/chi tiết) trên giao diện. Kết hợp với 6/6 luồng DAO/service đã kiểm chứng, app đủ để tiến hành chuẩn bị kịch bản báo cáo/demo; không diễn giải là kiểm thử GUI tự động hay đạt tất cả yêu cầu K75. Dữ liệu mẫu hiện đã có hóa đơn thanh toán; để diễn tập lại đầy đủ cần bộ fixture giả lập mới, không sửa thanh toán đã ghi.

## 7. Chuẩn hóa bộ demo riêng (30/12/2026)

- Chuẩn hóa mã nghiệp vụ của đúng 6 bản ghi thuộc bộ demo riêng trên Benchmark: mã sinh viên/giảng viên/học phần theo mẫu SV001/GV001/HP001, nhóm lớp 001A, nhãn kỳ HK2-DEMO, nhóm học phần CO_SO_NGANH và đơn giá tương ứng. Thực hiện trong một transaction có kiểm tra trùng mã, đúng phạm vi fixture và rollback nếu vi phạm; giữ toàn bộ PK/FK, dữ liệu đăng ký, điểm, hóa đơn, thanh toán và tài khoản.
- Kiểm tra sau cập nhật: tìm mã SV mới qua usp_TimSinhVien đúng 1 sinh viên, view lớp có mã nhóm mới, tài khoản giữ nguyên, điểm 8,00, hóa đơn/thanh toán 600.000 đồng vẫn hợp lệ, fn_HocPhiDuKien 600.000 đồng. Benchmark vẫn 100.000 sinh viên SVSEED và 10.000 đăng ký nhóm SEED-BENCH. Không sửa database chính hay danh mục dùng chung. Đây là thay đổi dữ liệu demo cục bộ, không thay schema/migration; không công khai tài khoản, thông tin đăng nhập hoặc định danh nội bộ của fixture.

## 8. Trình bày mã thân thiện trên Swing

- Tách dữ liệu hiển thị khỏi Rows gốc: cột mã lớp lấy nhóm lớp, mã học kỳ lấy nhãn kỳ; lịch sử cá nhân hiện DK001, DK002... theo thứ tự ID tăng dần (không phải mã khóa duy nhất toàn hệ thống). Dữ liệu gốc và thứ tự ánh xạ hàng giữ nguyên để đăng ký/hủy, nhập điểm, lập và thanh toán hóa đơn; xử lý cả khi người dùng sắp xếp/lọc bảng. Ẩn ID kỹ thuật dư thừa của sinh viên/đăng ký trên màn hình liên quan. Danh mục mặc định ẩn các nhóm SEED-BENCH-, có tùy chọn Hiện benchmark; không xóa/đổi dữ liệu SQL hoặc quyền.
- Maven JDK26 compile 6 lớp PASS. Probe chỉ đọc qua JDBC principal thật xác minh 8/8: mã lớp/kỳ, nhận diện 286 lớp benchmark, số thứ tự lịch sử cá nhân, ánh xạ lớp/kỳ của lịch sử, ánh xạ hàng đã sắp xếp về ID gốc, lớp giảng viên, roster đã ẩn ID kỹ thuật, tìm sinh viên quản trị, hóa đơn vẫn đã thanh toán. Không chạy lại 15 JUnit; chưa thao tác trực tiếp trên cửa sổ mới.

## 9. Bộ demo và định dạng hiển thị V12

- V12 ALTER hai procedure đăng nhập/tìm sinh viên, bổ sung mã và tên hồ sơ cho phiên đăng nhập, mặc định loại sinh viên SVSEED khỏi danh sách và tùy chọn hiện benchmark; giữ kiểm tra quyền và EXECUTE, không thêm/sửa bảng, PK/FK. Ô Hiện benchmark áp dụng cả lớp và sinh viên. Bảng hiển thị mã nghiệp vụ, ngày dd/MM/yyyy, tiền định dạng tiếng Việt, điểm hai chữ số thập phân, trạng thái tiếng Việt; thao tác ghi vẫn dùng giá trị/ID gốc.
- Mở rộng đúng bộ demo cục bộ: 5 sinh viên, 2 giảng viên, 4 lớp, 2 học kỳ mã có quy luật, 2 học phần, 2 phòng, 4 lịch học và 4 đăng ký mẫu mới qua stored procedure. Giữ nguyên các tài khoản cũ và thêm 5 tài khoản demo BCrypt riêng với tên không xung đột. Một học kỳ mới chưa có hóa đơn, sinh viên demo chính chưa đăng ký; phù hợp diễn tập đăng ký/hủy, nhập điểm, tính phí và thanh toán. Hóa đơn cũ 600.000 đồng và điểm 8,00 được bảo toàn; 100.000 sinh viên/10.000 đăng ký benchmark giữ nguyên, không sửa database chính. Không đưa mật khẩu, hash hoặc định danh nội bộ lên repo.
- Maven JDK26 compile PASS; Flyway V1–V12 dựng sạch 12/12 (0,865 s), lần hai up to date, xác minh 19 bảng/19 PK/26 FK/3 trigger/5 role/Audit/seed và kiểm tra API/opt-in benchmark PASS, dọn QA 0. Probe JDBC thật 9/9 PASS: 8 tài khoản (3 cũ + 5 mới), hồ sơ, tra cứu 5 sinh viên demo, toggle benchmark, 4 lớp demo/286 benchmark, lịch sử/định dạng, hóa đơn đã thanh toán, danh sách lớp và quyền quản trị. Chưa có xác nhận đầy đủ thao tác GUI của bản V12.
- Chạy lại đúng bộ DataTest 15 ca trên SQL Server QA V12: 15/15 PASS, 0 lỗi, 0 skip, 26,709 giây; runner dựng sạch và dọn DB riêng thành công. Đây là kiểm thử DB thật cục bộ, chưa phải Testcontainers.
