# Chương 2. Thuật toán Euclid và Euclid mở rộng

## 2.1. Thuật toán Euclid
Dùng để tìm ước chung lớn nhất (UCLN) của hai số. Chia liên tiếp:
\[
a=bq+r
\]
Thay cặp (a,b) bằng (b,r) cho đến khi số dư bằng 0. Số dư khác 0 cuối cùng là UCLN.

Ví dụ:
- 252 = 2×105 + 42
- 105 = 2×42 + 21
- 42 = 2×21 + 0

Suy ra UCLN(252,105)=21.

## 2.2. Euclid mở rộng
Tìm các số nguyên x,y sao cho:
\[
ax+by=\operatorname{UCLN}(a,b)
\]
Nếu UCLN(a,n)=1 thì ax+ny=1, do đó x là nghịch đảo của a modulo n.

Ví dụ tìm 7⁻¹ mod 26:
- 26 = 3×7 + 5
- 7 = 1×5 + 2
- 5 = 2×2 + 1

Thế ngược:
\[
1=5-2(7-5)=3×5-2×7=3×26-11×7
\]
Vậy −11×7 ≡ 1 (mod 26), nên 7⁻¹ mod 26 = 15.

## 2.3. Quy trình giải
1. Lập các phép chia Euclid.
2. Dừng khi số dư bằng 0.
3. Thế ngược để biểu diễn UCLN theo hai số ban đầu.
4. Lấy hệ số tương ứng với số cần tìm nghịch đảo.
5. Quy đổi hệ số về modulo không âm.
6. Nhân kiểm tra.

## Ứng dụng
- Tìm nghịch đảo modulo.
- Tìm số mũ bí mật d trong RSA.
- Tìm k⁻¹ trong chữ ký ElGamal.

## Lỗi thường gặp và cách kiểm tra
- Sai dấu khi thế ngược: thay lại vào đẳng thức ax+by=UCLN.
- Lấy nhầm hệ số: xác định rõ hệ số của số cần nghịch đảo.
- Quên quy đổi modulo: đưa kết quả về 0 đến n−1.
- Kết luận nghịch đảo khi UCLN không bằng 1: trường hợp đó không tồn tại nghịch đảo.
