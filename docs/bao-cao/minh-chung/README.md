# Minh chứng thực nghiệm SSMS

Thư mục này quản lý ảnh minh chứng phục vụ báo cáo đồ án Quản lý đào tạo theo tín chỉ.

## Ảnh đã xác định trong cuộc trò chuyện ngày 24/12/2026

| STT | Tên ảnh gốc | Nội dung | Trạng thái |
|---:|---|---|---|
| 1 | image(4).png | Danh sách Trigger trong database | Đã có tệp đính kèm trong hội thoại; chưa được đẩy dạng ảnh lên GitHub |
| 2 | image(5).png | Kiểm tra Trigger Audit và trạng thái Audit | Đã có tệp đính kèm trong hội thoại; chưa được đẩy dạng ảnh lên GitHub |
| 3 | image(6).png | Tài khoản dịch vụ SQL Server | Đã có tệp đính kèm trong hội thoại; chưa được đẩy dạng ảnh lên GitHub |
| 4 | image.webp | Thư mục Audit trên Windows | Đã có tệp đính kèm trong hội thoại; chưa được đẩy dạng ảnh lên GitHub |
| 5 | image(7).png | Database Audit Specification bật và Server Audit STARTED | Đã có tệp đính kèm trong hội thoại; chưa được đẩy dạng ảnh lên GitHub |
| 6 | image(8).png | Danh sách index trong database | Đã có tệp đính kèm trong hội thoại; chưa được đẩy dạng ảnh lên GitHub |
| 7 | image(9).png | Danh sách 7 index có tiền tố IX_ | Đã có tệp đính kèm trong hội thoại; chưa được đẩy dạng ảnh lên GitHub |

## Ảnh còn thiếu cần bổ sung

Theo lịch sử cuộc trò chuyện trước được truy xuất, chưa tìm thấy tệp ảnh minh chứng. Cần bổ sung ảnh gốc từ SSMS cho các nội dung sau nếu người thực hiện còn lưu:

- Kết nối SQL Server và database ở trạng thái ONLINE.
- Kiểm tra đủ 19 bảng và số dòng dữ liệu.
- Thông báo sao lưu Full thành công.
- Kết quả kiểm tra 4 VIEW.
- Kết quả kiểm tra 2 FUNCTION.
- Thông báo tạo 2 Stored Procedure đăng ký/hủy.
- Thông báo tạo 2 Stored Procedure hóa đơn/thanh toán.
- Thông báo thực thi script tạo Trigger thành công.
- Các kết quả kiểm thử nghiệp vụ và toàn vẹn dữ liệu (chưa thực hiện hoặc chưa có ảnh xác nhận).

## Quy tắc ghi nhận

- Không dùng ảnh minh họa thay cho ảnh chụp SSMS thực tế.
- Không coi thông báo tạo object thành công là bằng chứng chức năng đã được kiểm thử.
- Ảnh index chỉ chứng minh index tồn tại; chỉ kết luận hiệu năng sau khi có Actual Execution Plan, logical reads, CPU time và elapsed time trước/sau trên cùng dữ liệu và tham số.
- Khi bổ sung ảnh, đổi tên theo thứ tự và nội dung, ví dụ `DB_01_KiemTra_19Bang.png`, `AUDIT_01_TrangThaiStarted.png`.
