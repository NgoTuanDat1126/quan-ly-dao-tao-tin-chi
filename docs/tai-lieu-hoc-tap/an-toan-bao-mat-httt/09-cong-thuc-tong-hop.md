# Bảng công thức tổng hợp

| Chủ đề | Công thức |
|---|---|
| Đồng dư | a ≡ b (mod n) |
| Nghịch đảo | ab ≡ 1 (mod n) |
| Điều kiện nghịch đảo | UCLN(a,n)=1 |
| Euclid mở rộng | ax+by=UCLN(a,b) |
| Hàm Euler khi N=pq | φ(N)=(p−1)(q−1) |
| Tạo khóa RSA | ed ≡ 1 (mod φ(N)) |
| RSA mã hóa | C=Mᵉ mod N |
| RSA giải mã | M=Cᵈ mod N |
| RSA ký cơ bản | S=Mᵈ mod N |
| ElGamal tạo khóa | β=αˣ mod p |
| ElGamal mã hóa | C₁=αᵏ mod p; C₂=Mβᵏ mod p |
| ElGamal giải mã | M=C₂(C₁ˣ)⁻¹ mod p |
| Chữ ký ElGamal | r=αᵏ mod p; s=k⁻¹(M−xr) mod (p−1) |
| Kiểm tra chữ ký ElGamal | αᴹ ≡ βʳrˢ (mod p) |
| Hill mã hóa | C=KP mod 26 (quy ước vector cột) |
| Hill giải mã | P=K⁻¹C mod 26 |
| Điều kiện Hill | UCLN(det K,26)=1 |
| Caesar mã hóa | C=(P+k) mod 26 |
| Caesar giải mã | P=(C−k+26) mod 26 |
| Vigenere mã hóa | Cᵢ=(Pᵢ+Kᵢ) mod 26 |
| Vigenere giải mã | Pᵢ=(Cᵢ−Kᵢ+26) mod 26 |

**Nhắc nhớ:** Các công thức RSA/ElGamal chữ ký trong bảng là mô hình toán học cơ bản phục vụ bài tập, không phải hướng dẫn triển khai mật mã an toàn.
