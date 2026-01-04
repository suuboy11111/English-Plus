# Hướng dẫn cấu hình Firebase cho English Plus

Để sử dụng tính năng đăng nhập/đăng ký với xác thực email, bạn cần cấu hình Firebase.

## Bước 1: Tạo Firebase Project

1. Truy cập [Firebase Console](https://console.firebase.google.com/)
2. Nhấp vào "Add project" hoặc chọn project có sẵn
3. Điền tên project và làm theo hướng dẫn

## Bước 2: Thêm Android App vào Firebase

1. Trong Firebase Console, chọn "Add app" > Android
2. Điền thông tin:
   - **Package name**: Kiểm tra trong `android/app/build.gradle` (thường là `com.example.english_plus`)
   - **App nickname**: English Plus (tùy chọn)
3. Tải file `google-services.json`
4. Đặt file `google-services.json` vào thư mục `android/app/`

## Bước 3: Cấu hình Android

1. Mở file `android/build.gradle` và thêm:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

2. Mở file `android/app/build.gradle` và thêm ở cuối file:
```gradle
apply plugin: 'com.google.gms.google-services'
```

## Bước 4: Bật Email/Password Authentication

1. Trong Firebase Console, vào **Authentication**
2. Chọn tab **Sign-in method**
3. Bật **Email/Password** provider
4. Lưu cài đặt

## Bước 5: Bật Firestore Database

1. Trong Firebase Console, vào **Firestore Database**
2. Nhấp vào **Create database**
3. Chọn chế độ:
   - **Production mode**: Cho app production (cần cấu hình Security Rules)
   - **Test mode**: Cho development (cho phép đọc/ghi trong 30 ngày)
4. Chọn location cho database (chọn gần nhất với người dùng)
5. Nhấp **Enable** để tạo database

### Cấu hình Security Rules (Quan trọng cho Production)

1. Vào **Firestore Database** > **Rules**
2. Cập nhật rules để bảo vệ dữ liệu:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection - chỉ user đó mới đọc/ghi được dữ liệu của mình
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Vocabularies collection - tất cả user đều đọc được, chỉ admin mới ghi
    match /vocabularies/{vocabId} {
      allow read: if request.auth != null;
      allow write: if false; // Chỉ admin mới ghi được (cấu hình sau)
    }
    
    // Progress collection - chỉ user đó mới đọc/ghi được
    match /progress/{progressId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Achievements collection - chỉ user đó mới đọc/ghi được
    match /achievements/{achievementId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
  }
}
```

## Bước 6: Cấu hình Email Templates (Tùy chọn)

1. Trong Firebase Console, vào **Authentication** > **Templates**
2. Tùy chỉnh email xác nhận nếu muốn

## Bước 7: Cài đặt dependencies

Chạy lệnh:
```bash
flutter pub get
```

## Bước 8: Chạy app

```bash
flutter pub get
flutter run
```

## Cấu trúc Database trong Firestore

App sử dụng các collections sau:

### 1. `users` - Thông tin người dùng
- Document ID: `userId` (từ Firebase Auth)
- Fields:
  - `email`: String
  - `displayName`: String
  - `createdAt`: Timestamp
  - `updatedAt`: Timestamp

### 2. `vocabularies` - Từ vựng
- Document ID: Auto-generated
- Fields:
  - `word`: String
  - `meaning`: String
  - `category`: String
  - `example`: String
  - `pronunciation`: String
  - `createdAt`: Timestamp
  - `updatedAt`: Timestamp

### 3. `progress` - Tiến độ học tập
- Document ID: `{userId}_{vocabularyId}`
- Fields:
  - `userId`: String
  - `vocabularyId`: String
  - `word`: String
  - `score`: Number
  - `isCompleted`: Boolean
  - `lastPracticedAt`: Timestamp
  - `updatedAt`: Timestamp

### 4. `achievements` - Thành tích
- Document ID: `{userId}_{achievementId}`
- Fields:
  - `userId`: String
  - `achievementId`: String
  - `title`: String
  - `description`: String
  - `icon`: String
  - `unlockedAt`: Timestamp

## Sử dụng Firestore Service

App đã có sẵn `FirestoreService` trong `lib/services/firestore_service.dart`:

```dart
import 'package:english_plus/services/firestore_service.dart';

final firestoreService = FirestoreService();

// Lưu thông tin user
await firestoreService.saveUserData(
  userId: 'user123',
  email: 'user@example.com',
  displayName: 'John Doe',
);

// Lấy vocabularies
final vocabularies = await firestoreService.getVocabularies();

// Lưu tiến độ
await firestoreService.saveProgress(
  userId: 'user123',
  vocabularyId: 'vocab123',
  word: 'hello',
  score: 85,
  isCompleted: true,
);

// Stream real-time updates
firestoreService.vocabulariesStream().listen((vocabularies) {
  // Cập nhật UI khi có thay đổi
});
```

## Lưu ý

- Đảm bảo bạn đã cấu hình đúng package name trong Firebase
- File `google-services.json` phải được đặt đúng vị trí
- Email verification sẽ được gửi tự động khi đăng ký
- Người dùng phải xác nhận email trước khi có thể đăng nhập
- **KHÔNG cần cập nhật lại `google-services.json`** khi chỉ thêm database vào project hiện có
- Cấu hình Security Rules để bảo vệ dữ liệu trong production

## Troubleshooting

### Lỗi: "FirebaseApp not initialized"
- Kiểm tra file `google-services.json` đã được đặt đúng chưa
- Đảm bảo đã thêm plugin Google Services vào `build.gradle`

### Lỗi: "Email already in use"
- Email đã được đăng ký trước đó
- Có thể xóa user trong Firebase Console > Authentication

### Email verification không hoạt động
- Kiểm tra email có trong spam folder
- Đảm bảo Email/Password provider đã được bật
- Kiểm tra email template trong Firebase Console

### Lỗi: "Missing or insufficient permissions"
- Kiểm tra Security Rules trong Firestore Database
- Đảm bảo user đã đăng nhập (request.auth != null)
- Kiểm tra rules có cho phép user đọc/ghi dữ liệu không

### Lỗi: "Firestore database not found"
- Đảm bảo đã tạo Firestore Database trong Firebase Console
- Kiểm tra database đã được enable chưa





