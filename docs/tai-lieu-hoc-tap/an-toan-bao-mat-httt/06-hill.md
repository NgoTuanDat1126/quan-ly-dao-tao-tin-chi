# Chương 6. Mật mã Hill

## 6.1. Nguyên lý
Hill mã hóa nhóm ký tự bằng phép nhân ma trận. Quy ước thường dùng: A=0, B=1,…, Z=25. Chia bản rõ thành các khối có độ dài bằng kích thước ma trận khóa.

## 6.2. Mã hóa
Với quy ước vector cột:
\[
C=KP\bmod26
\]
K là ma trận khóa, P là vector bản rõ, C là vector bản mã.

Ví dụ:
\[
K=\begin{bmatrix}3&3\\2&5\end{bmatrix},\quad
P=\begin{bmatrix}7\\8\end{bmatrix}
\]
\[
C=KP\bmod26=
\begin{bmatrix}45\\54\end{bmatrix}\bmod26
=\begin{bmatrix}19\\2\end{bmatrix}
\]
19=T, 2=C, nên HI được mã hóa thành TC.

## 6.3. Giải mã
\[
P=K^{-1}C\bmod26
\]
Với ma trận 2×2, nghịch đảo được tính từ định thức và ma trận phụ hợp. Điều kiện khả nghịch:
\[
\operatorname{UCLN}(\det K,26)=1
\]

Với ma trận ví dụ, det(K)=3×5−3×2=9 và 9⁻¹ mod 26 = 3. Khi đó:
\[
K^{-1}=\begin{bmatrix}15&17\\20&9\end{bmatrix}\pmod{26}
\]
Nhân K⁻¹ với bản mã TC sẽ thu lại HI.

## Lỗi thường gặp và cách kiểm tra
- Không thống nhất vector hàng/vector cột: ghi rõ quy ước trước khi nhân.
- Định thức có nghịch đảo không tồn tại: kiểm tra UCLN(det K,26)=1.
- Tính sai ma trận phụ hợp: nhân thử K×K⁻¹ mod 26, kết quả phải là ma trận đơn vị.
- Bỏ quên ký tự đệm khi độ dài bản rõ không chia hết kích thước khối.
