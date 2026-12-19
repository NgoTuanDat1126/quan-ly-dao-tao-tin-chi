# Chương 5. Hệ mã RSA

## 5.1. Tạo khóa
Chọn hai số nguyên tố khác nhau p,q:
\[
N=pq,\qquad\varphi(N)=(p-1)(q-1)
\]
Chọn e sao cho 1<e<φ(N) và UCLN(e,φ(N))=1. Tìm d:
\[
ed\equiv1\pmod{\varphi(N)}
\]
Khóa công khai: (N,e). Khóa bí mật: (N,d); trong triển khai có thể lưu thêm p,q để tối ưu giải mã.

## 5.2. Mã hóa và giải mã
Với bản rõ dạng số 0 ≤ M < N:
\[
C=M^e\bmod N
\]
\[
M=C^d\bmod N
\]

## 5.3. Chữ ký RSA cơ bản
Mô hình toán học đơn giản:
\[
S=M^d\bmod N
\]
Xác minh bằng M′=Sᵉ mod N; nếu M′=M thì phép kiểm tra đúng theo mô hình cơ bản. Trong thực tế phải ký trên giá trị băm đã được mã hóa theo chuẩn chữ ký, không ký trực tiếp thông điệp bằng RSA thô.

## 5.4. Phân biệt mã hóa và chữ ký
- Mã hóa: người gửi dùng khóa công khai của người nhận; người nhận giải mã bằng khóa bí mật.
- Chữ ký: người ký dùng khóa bí mật; người kiểm tra dùng khóa công khai.
- Mục tiêu mã hóa là bảo mật nội dung; mục tiêu chữ ký là xác thực nguồn gốc và kiểm tra toàn vẹn.

## Lỗi thường gặp và cách kiểm tra
| Lỗi | Cách kiểm tra |
|---|---|
| Chọn e không nguyên tố cùng nhau với φ(N) | Tính UCLN |
| Tính sai φ(N) | Kiểm tra p,q là hai số nguyên tố khác nhau |
| Tìm sai d | Kiểm tra ed mod φ(N)=1 |
| Nhầm N và φ(N) | N=pq; φ(N)=(p−1)(q−1) |
| Nhầm khóa | Ghi rõ thao tác mã hóa/giải mã/ký/xác minh |

**An toàn thực tế:** RSA thô trong bài tập không an toàn để triển khai. Dùng RSA-OAEP cho mã hóa và RSA-PSS cho chữ ký thông qua thư viện uy tín.
