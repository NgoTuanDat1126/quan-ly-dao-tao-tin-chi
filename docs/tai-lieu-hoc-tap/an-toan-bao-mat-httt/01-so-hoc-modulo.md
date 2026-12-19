# Chương 1. Số học modulo

## 1.1. Đồng dư
Với số nguyên a, b và số nguyên dương n:
\[
a\equiv b\pmod n
\]
khi và chỉ khi n chia hết cho (a-b). Hai số đồng dư modulo n có cùng số dư khi chia cho n.

Ví dụ: 20 mod 6 = 2 vì 20 = 3×6 + 2.

## 1.2. Các phép toán
\[
(a+b)\bmod n=[(a\bmod n)+(b\bmod n)]\bmod n
\]
\[
(a-b)\bmod n=[(a\bmod n)-(b\bmod n)]\bmod n
\]
\[
(ab)\bmod n=[(a\bmod n)(b\bmod n)]\bmod n
\]

Có thể rút gọn các toán hạng trước khi nhân để tránh số lớn.

## 1.3. Tập thặng dư đầy đủ
\[
Z_n=\{0,1,2,\ldots,n-1\}
\]
Ví dụ Z₅ = {0,1,2,3,4}.

## 1.4. Nghịch đảo modulo
b là nghịch đảo của a modulo n nếu:
\[
ab\equiv1\pmod n
\]
Nghịch đảo tồn tại khi và chỉ khi UCLN(a,n)=1.

Ví dụ: 3⁻¹ mod 11 = 4 vì 3×4 = 12 ≡ 1 (mod 11).

## 1.5. Hàm Euler
φ(n) là số lượng số nguyên trong khoảng 1 đến n nguyên tố cùng nhau với n. Nếu p, q là hai số nguyên tố khác nhau:
\[
\varphi(pq)=(p-1)(q-1)
\]
Công thức này được dùng trong RSA.

## Lỗi thường gặp và cách kiểm tra
| Lỗi | Cách kiểm tra |
|---|---|
| Nhầm dấu = với ≡ | Ghi rõ modulo trong biểu thức đồng dư |
| Lấy sai số dư | Kiểm tra a = qn + r, 0 ≤ r < n |
| Tìm nghịch đảo khi UCLN khác 1 | Tính UCLN trước |
| Để kết quả âm | Cộng bội thích hợp của n để đưa về [0,n−1] |
| Nhầm φ(n) với n | Chỉ dùng công thức (p−1)(q−1) khi n=pq với p,q nguyên tố khác nhau |
