# Chương 7. Mật mã Vigenere

## 7.1. Nguyên lý
Vigenere dùng khóa gồm nhiều ký tự; lặp khóa đến độ dài bản rõ. Quy ước A=0, B=1,…,Z=25.

## 7.2. Mã hóa và giải mã
\[
C_i=(P_i+K_i)\bmod26
\]
\[
P_i=(C_i-K_i+26)\bmod26
\]

## 7.3. Ví dụ
Bản rõ HELLO, khóa KEY. Lặp khóa thành KEYKE.

| Vị trí | 1 | 2 | 3 | 4 | 5 |
|---|---:|---:|---:|---:|---:|
| Bản rõ | H=7 | E=4 | L=11 | L=11 | O=14 |
| Khóa | K=10 | E=4 | Y=24 | K=10 | E=4 |
| Tổng mod 26 | 17 | 8 | 9 | 21 | 18 |
| Bản mã | R | I | J | V | S |

Bản mã: RIJVS.

## Lỗi thường gặp và cách kiểm tra
- Lặp khóa sai độ dài: căn từng ký tự theo vị trí.
- Nhầm khóa và bản rõ: giữ hai hàng riêng.
- Trừ ra số âm khi giải mã: dùng (C−K+26) mod 26.
- Quy ước chữ cái không thống nhất: dùng A=0 xuyên suốt.
- Kiểm tra bằng cách giải mã bản mã và xác nhận thu lại HELLO.
