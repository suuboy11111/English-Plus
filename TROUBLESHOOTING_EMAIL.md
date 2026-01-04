# Khắc phục sự cố: Không nhận được email xác nhận

## Các bước kiểm tra

### 1. Kiểm tra thư mục Spam/Junk
- Email xác nhận có thể bị lọc vào thư mục Spam hoặc Junk
- Kiểm tra cả các thư mục con trong Spam
- Đánh dấu email là "Not Spam" nếu tìm thấy

### 2. Kiểm tra cấu hình Firebase

#### Bước 1: Kiểm tra Email/Password Authentication đã được bật
1. Vào [Firebase Console](https://console.firebase.google.com/)
2. Chọn project của bạn
3. Vào **Authentication** > **Sign-in method**
4. Đảm bảo **Email/Password** đã được **Enable**

#### Bước 2: Kiểm tra Email Templates
1. Vào **Authentication** > **Templates**
2. Chọn **Email address verification**
3. Kiểm tra xem template có được cấu hình đúng không
4. Có thể tùy chỉnh nội dung email tại đây

#### Bước 3: Kiểm tra Authorized domains
1. Vào **Authentication** > **Settings** > **Authorized domains**
2. Đảm bảo domain email của bạn được phép (thường đã có sẵn)

### 3. Kiểm tra trong Firebase Console

1. Vào **Authentication** > **Users**
2. Tìm user của bạn (email: suuboy11111@gmail.com)
3. Kiểm tra:
   - **Email verified**: Nếu là `false`, email chưa được xác nhận
   - **Provider**: Phải là `password`
   - **Created**: Thời gian tạo tài khoản

### 4. Thử gửi lại email xác nhận

Trong app:
1. Vào màn hình xác nhận email
2. Nhấn nút **"Gửi lại email xác nhận"**
3. Đợi vài phút rồi kiểm tra lại email

Hoặc trong Firebase Console:
1. Vào **Authentication** > **Users**
2. Tìm user của bạn
3. Nhấn vào menu (3 chấm) bên cạnh user
4. Chọn **"Resend verification email"**

### 5. Kiểm tra email có hợp lệ không

- Đảm bảo email không có lỗi chính tả
- Một số email provider có thể chặn email từ Firebase:
  - Gmail: Thường hoạt động tốt
  - Yahoo: Có thể cần kiểm tra spam
  - Outlook/Hotmail: Có thể cần kiểm tra spam
  - Email công ty: Có thể bị firewall chặn

### 6. Kiểm tra log trong app

Khi chạy app, kiểm tra log console:
- Tìm dòng: `Email verification sent successfully to...`
- Nếu có lỗi, sẽ hiển thị: `Error sending email verification: ...`

### 7. Giới hạn gửi email

Firebase có giới hạn số lần gửi email:
- Nếu gửi quá nhiều lần trong thời gian ngắn, sẽ bị chặn
- Thông báo: "too-many-requests"
- Giải pháp: Đợi 10-15 phút rồi thử lại

### 8. Test với email khác

Thử đăng ký với email khác để xác định:
- Vấn đề là với email cụ thể hay toàn bộ hệ thống
- Nếu email khác hoạt động, có thể email ban đầu bị chặn

### 9. Kiểm tra cấu hình Android

Đảm bảo:
- File `google-services.json` đã được đặt đúng vị trí: `android/app/google-services.json`
- Package name trong Firebase Console khớp với `applicationId` trong `build.gradle.kts`

### 10. Xác nhận thủ công trong Firebase Console

Nếu cần test ngay:
1. Vào **Authentication** > **Users**
2. Tìm user của bạn
3. Nhấn vào user
4. Trong phần **User information**, có thể đánh dấu **Email verified** = `true` (chỉ để test)

## Lưu ý quan trọng

1. **Email từ Firebase có thể mất 1-5 phút** để đến hộp thư
2. **Kiểm tra spam folder** là bước đầu tiên nên làm
3. **Một số email provider** có thể chặn email tự động
4. **Firebase có giới hạn** số lần gửi email trong một khoảng thời gian

## Liên hệ hỗ trợ

Nếu vẫn không nhận được email sau khi thử tất cả các bước trên:
1. Kiểm tra [Firebase Status](https://status.firebase.google.com/)
2. Xem [Firebase Documentation](https://firebase.google.com/docs/auth)
3. Kiểm tra [Firebase Support](https://firebase.google.com/support)







