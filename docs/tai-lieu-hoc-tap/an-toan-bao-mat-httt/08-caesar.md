# Chương 8. Mật mã Caesar

## 8.1. Nguyên lý
Mỗi chữ cái được dịch chuyển một số vị trí cố định trong bảng chữ cái. Quy ước A=0,…,Z=25.

## 8.2. Công thức
Mã hóa:
\[
C=(P+k)\bmod26
\]
Giải mã:
\[
P=(C-k+26)\bmod26
\]
Trong đó k là khóa dịch chuyển.

## 8.3. Ví dụ
Mã hóa HELLO với k=3:
- H(7) → K(10)
- E(4) → H(7)
- L(11) → O(14)
- L(11) → O(14)
- O(14) → R(17)

Bản mã: KHOOR. Giải mã KHOOR với k=3 thu lại HELLO.

## Lỗi thường gặp và cách kiểm tra
- Dịch sai chiều: mã hóa cộng khóa, giải mã trừ khóa.
- Quên vòng từ Z về A: luôn lấy modulo 26.
- Nhầm khóa: ghi k rõ ràng trước khi tính.
- Kiểm tra bằng cách giải mã bản mã vừa tạo.
