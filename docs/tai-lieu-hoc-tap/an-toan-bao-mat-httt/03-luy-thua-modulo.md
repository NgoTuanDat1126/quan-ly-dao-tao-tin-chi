# Chương 3. Tính lũy thừa modulo

## 3.1. Mục đích
Tính a^m mod n mà không phải tính trực tiếp a^m, vốn có thể rất lớn. Phương pháp thường dùng là bình phương liên tiếp (lũy thừa nhanh).

## 3.2. Ví dụ
Tính 5¹³ mod 23.

Phân tích 13 = 8 + 4 + 1.
- 5² = 25 ≡ 2 (mod 23)
- 5⁴ ≡ 2² = 4 (mod 23)
- 5⁸ ≡ 4² = 16 (mod 23)

Do đó:
\[
5^{13}\equiv5^8×5^4×5\equiv16×4×5=320\equiv21\pmod{23}
\]
Kết quả: 21.

## 3.3. Quy trình
1. Phân tích số mũ thành tổng các lũy thừa của 2.
2. Tính a², a⁴, a⁸,…; sau mỗi bước đều lấy modulo n.
3. Chọn các lũy thừa có mặt trong biểu diễn nhị phân của m.
4. Nhân các giá trị đã chọn và tiếp tục lấy modulo n.

## Lỗi thường gặp và cách kiểm tra
- Phân tích sai số mũ: kiểm tra tổng các thành phần bằng m.
- Quên modulo sau khi bình phương: rút gọn ở từng bước.
- Bỏ sót một thành phần: đánh dấu các bit 1 trong biểu diễn nhị phân.
- Sai kết quả cuối: thay lại phép nhân cuối và lấy số dư.
