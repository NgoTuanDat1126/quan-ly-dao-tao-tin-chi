# Đối chiếu và kiểm tra tài liệu

## Quy ước trạng thái
- **Đã kiểm tra:** đã tính lại độc lập hoặc xác minh bằng phép thử.
- **Cần đối chiếu:** cần đọc lại ảnh gốc hoặc xác nhận với giảng viên.
- **Có sai sót:** đã phát hiện lỗi; cần lưu nội dung gốc và ghi cách sửa.
- **Kiến thức bổ sung:** nội dung giải thích thêm, không khẳng định có nguyên văn trong vở.

## Các ví dụ đã tính lại trong bản tổng hợp 0.1
| Nội dung | Phép kiểm tra | Kết quả |
|---|---|---|
| Nghịch đảo 3 mod 11 | 3×4 mod 11 | 1, đúng |
| Euclid UCLN(252,105) | Dãy số dư kết thúc ở 21 | UCLN=21 |
| Nghịch đảo 7 mod 26 | 7×15 mod 26 | 1, đúng |
| Lũy thừa 5¹³ mod 23 | Bình phương liên tiếp | 21 |
| Vigenere HELLO/KEY | Mã hóa rồi giải mã | RIJVS / HELLO |
| Hill khóa [[3,3],[2,5]] | K×K⁻¹ mod 26 | Ma trận đơn vị |
| Caesar HELLO, k=3 | Mã hóa rồi giải mã | KHOOR / HELLO |

## Danh sách cần đối chiếu với 23 trang vở
1. Xác định chính xác nội dung và thứ tự từng trang.
2. Chép lại nguyên văn các tham số trong ví dụ RSA.
3. Chép lại các tham số và bảng tính chữ ký ElGamal.
4. Đối chiếu ví dụ mã hóa/giải mã ElGamal.
5. Đối chiếu ví dụ Hill và quy ước vector.
6. Đối chiếu các chuỗi bản rõ, khóa và bản mã Vigenere/Caesar.
7. Đối chiếu bảng Euclid và các phép tính lũy thừa modulo.

**Trạng thái hiện tại:** Nội dung lý thuyết và ví dụ minh họa trong các chương đã được biên tập; chưa tuyên bố đã xác minh đầy đủ từng ví dụ gốc trong vở. Cần bổ sung đường dẫn tới bản scan/ảnh gốc khi tệp nguồn được đưa vào repository.
