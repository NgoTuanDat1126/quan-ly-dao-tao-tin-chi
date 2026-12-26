# Đo hiệu năng truy vấn trước/sau index và thử nghiệm tối ưu Q09

**Trạng thái:** Đã thực thi trên database thử nghiệm `QuanLyDaoTaoTinChi_Benchmark`; số liệu dưới đây do người dùng cung cấp từ SSMS ngày 26/12/2026. Không coi đây là benchmark production.

## Mục tiêu

Đo ba truy vấn đại diện:
- Q06: top 10 lớp tín chỉ có sĩ số đăng ký cao nhất.
- Q09: tổng tín chỉ đăng ký theo sinh viên trong học kỳ.
- Q11: danh sách hóa đơn chưa thanh toán.

Kịch bản ban đầu: [01-benchmark-truoc-sau-index.sql](01-benchmark-truoc-sau-index.sql).

## Môi trường và dữ liệu

- Database thử nghiệm: `QuanLyDaoTaoTinChi_Benchmark`.
- Dữ liệu đã xác nhận: 100.003 sinh viên tổng cộng (trong đó 100.000 SV benchmark), 10.000 đăng ký benchmark và 286 lớp tín chỉ benchmark.
- 7 nonclustered indexes đã được áp dụng và truy vấn kiểm tra trả về đủ 7 index với `is_disabled = 0`.
- Q09 so sánh trực tiếp dưới đây dùng cùng database, cùng dữ liệu, cùng học kỳ `MaHocKy = 3`, cùng trạng thái index. Học kỳ 3 có 10.004 đăng ký hợp lệ theo truy vấn chẩn đoán.
- Actual Execution Plan được bật trong SSMS theo xác nhận người dùng; cần lưu ảnh plan làm phụ lục nếu yêu cầu nộp minh chứng trực quan.

## Quy trình đo

1. Dùng bản sao database thử nghiệm, không đo trên production.
2. Ghi Actual Execution Plan và `SET STATISTICS IO/TIME ON`.
3. So sánh logical reads, CPU time, elapsed time và plan; lặp lại để nhận diện dao động cache/tải hệ thống.
4. Không kết luận chỉ dựa vào một lần elapsed time.

## Kết quả Q06/Q09/Q11: trước và sau index

Logical reads là tổng logical reads của các bảng được liệt kê trong Messages SSMS. Q06 có hai lần đo sau index; giữ cả hai để phản ánh biến thiên.

| Truy vấn | Giai đoạn | Logical reads | CPU (ms) | Elapsed (ms) | Ghi chú |
|---|---|---:|---:|---:|---|
| Q06 | Trước index | 43 | 31 | 63 | DangKyTinChi 25; LopTinChi 14; HocPhan 2; HocKy 2 |
| Q06 | Sau index – lần 1 | 806 | 32 | 78 | DangKyTinChi 794; LopTinChi 8; HocPhan 2; HocKy 2 |
| Q06 | Sau index – lần 2 | 693 | 31 | 73 | DangKyTinChi 681; LopTinChi 8; HocPhan 2; HocKy 2 |
| Q09 | Trước index – lần đo cũ, học kỳ chưa chuẩn hóa | 221.990 | 531 | 546.796 | Không dùng làm so sánh trực tiếp với học kỳ 3 |
| Q09 | Sau index – học kỳ 1 | 222.050 | 890 | 68.786 | Học kỳ 1 không có đăng ký benchmark; không dùng kết luận |
| Q11 | Trước index | 7 | 0 | 13 | Reads: SinhVien 3; HocKy 2; HoaDonHocPhi 2 |
| Q11 | Sau index – lần 1 | 7 | 0 | 134 | Reads không đổi |
| Q11 | Sau index – lần 2 | 7 | 0 | 140 | Reads không đổi |

**Kết luận index:** Với các lần đo hiện có, chưa có bằng chứng Q06 hoặc Q11 được cải thiện nhờ index: Q06 logical reads tăng từ 43 lên 693–806; Q11 giữ nguyên 7 reads. Không tuyên bố index làm tăng tốc các truy vấn này. Cần xem Actual Execution Plan và đánh giá lại index phù hợp với workload; không xóa index chỉ dựa trên một phép đo.

## Thử nghiệm tối ưu riêng Q09 bằng CTE

Hàm scalar `dbo.fn_TongTinChiDangKy` được gọi cho từng sinh viên. Truy vấn CTE thay cách gọi lặp bằng tổng hợp theo `MaSinhVien` một lần rồi LEFT JOIN với SinhVien. Giữ nguyên hàm scalar trong schema để tránh ảnh hưởng các chức năng khác; CTE là phiên bản truy vấn benchmark riêng.

Cả hai phép đo sau đều dùng database thử nghiệm, học kỳ `MaHocKy = 3`, cùng trạng thái index và trả về 100.003 dòng.

| Chỉ số | Q09 cũ (scalar UDF) | Q09 mới (CTE) |
|---|---:|---:|
| Logical reads | 242.058 | **2.740** |
| CPU time (ms) | 594 | **188** |
| Elapsed time (ms) | 1.043 | **589** |
| Số dòng trả về | 100.003 | 100.003 |

- Logical reads giảm khoảng **98,87%**.
- CPU time giảm khoảng **68,35%**.
- Elapsed time giảm khoảng **43,53%** trong lần đo được cung cấp.
- Kiểm tra tương đương trên toàn bộ sinh viên hoạt động: `SoDongCu = 100003`, `SoDongMoi = 100003`, `SoKetQuaSai = 0`.
- Nguyên nhân phù hợp với số liệu: scalar UDF có `DangKyTinChi` scan count 100.003 và 200.110 logical reads; CTE chỉ cần 792 logical reads trên DangKyTinChi trong lần đo, đồng thời tổng hợp theo sinh viên.

**Kết luận Q09:** Đã xác nhận truy vấn CTE cho cùng kết quả với hàm scalar trên bộ dữ liệu/học kỳ kiểm thử và có mức giảm logical reads lớn. Đây là tối ưu ở truy vấn Q09, không phải bằng chứng rằng toàn bộ 7 index đều có lợi.

## Hạn chế và việc còn lại

- Đây là kết quả trên database benchmark cục bộ, một môi trường và bộ dữ liệu cụ thể; chưa khái quát sang production.
- Elapsed time có thể chịu ảnh hưởng cache, tải máy và việc SSMS hiển thị 100.003 dòng. Cần lặp thêm nếu báo cáo yêu cầu độ tin cậy thống kê.
- Lưu ảnh Actual Execution Plan, cửa sổ Messages và thông tin cấu hình SQL Server/máy làm phụ lục.
- Nếu muốn dùng CTE trong ứng dụng, cần kiểm thử với nhiều học kỳ, dữ liệu rỗng và nghiệp vụ thực tế; không sửa/xóa hàm scalar trước khi rà soát nơi gọi.
- Q06/Q11 cần đánh giá lại execution plan và workload trước khi quyết định giữ/bỏ/chỉnh index.

## Script

- [01-benchmark-truoc-sau-index.sql](01-benchmark-truoc-sau-index.sql) – bộ Q06, Q09 scalar UDF và Q11 để tái lập phép đo gốc.
- [06-indexes.sql](../programmability/06-indexes.sql) – các index đã thử nghiệm.
