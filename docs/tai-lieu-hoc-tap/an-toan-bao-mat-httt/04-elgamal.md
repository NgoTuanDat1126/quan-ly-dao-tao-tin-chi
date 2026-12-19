# Chương 4. Hệ mã ElGamal

ElGamal có thể được trình bày dưới hai mục đích khác nhau: mã hóa/giải mã và chữ ký số. Không nhầm lẫn hai quy trình.

## 4.1. Tạo khóa
Chọn p là số nguyên tố, α là phần tử sinh modulo p và x là khóa bí mật. Tính:
\[
\beta=\alpha^x\bmod p
\]
Khóa công khai: (p, α, β). Khóa bí mật: x.

## 4.2. Mã hóa
Với bản rõ M (thường 0 ≤ M < p), chọn số ngẫu nhiên dùng một lần k:
\[
C_1=\alpha^k\bmod p
\]
\[
C_2=M\beta^k\bmod p
\]
Bản mã là cặp (C₁,C₂).

## 4.3. Giải mã
Tính K=C₁ˣ mod p, sau đó:
\[
M=C_2K^{-1}\bmod p
\]
Nghịch đảo tồn tại vì C₁ khác 0 modulo p khi α là phần tử sinh và các tham số hợp lệ.

## 4.4. Chữ ký ElGamal
Với thông điệp M, chọn k sao cho UCLN(k,p−1)=1. Tính:
\[
r=\alpha^k\bmod p
\]
\[
s=k^{-1}(M-xr)\bmod(p-1)
\]
Chữ ký là (r,s). Xác minh:
\[
\alpha^M\equiv\beta^r r^s\pmod p
\]

## Lỗi thường gặp và cách kiểm tra
| Lỗi | Cách kiểm tra |
|---|---|
| Chọn k không khả nghịch modulo p−1 | Kiểm tra UCLN(k,p−1)=1 |
| Nhầm mã hóa với chữ ký | Mã hóa tạo (C₁,C₂); chữ ký tạo (r,s) |
| Dùng sai modulo | Mã hóa/giải mã theo modulo p; bước s của chữ ký theo modulo p−1 |
| Tính sai nghịch đảo | Kiểm tra k×k⁻¹ ≡ 1 (mod p−1) |
| Dùng lại k khi ký | Mỗi chữ ký phải dùng nonce bí mật, không tái sử dụng |

**An toàn thực tế:** Không tự xây dựng hệ ElGamal cho sản phẩm thực tế; cần thư viện mật mã đã được kiểm chứng và quản lý nonce đúng cách.
