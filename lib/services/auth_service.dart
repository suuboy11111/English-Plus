import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Get auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    return _auth.currentUser != null;
  }

  // Register with email and password
  Future<Map<String, dynamic>> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      // Create user
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await userCredential.user?.updateDisplayName(displayName);
      await userCredential.user?.reload();

      // Send email verification with better error handling
      try {
        await userCredential.user?.sendEmailVerification();
        print('Email verification sent successfully to ${userCredential.user?.email}');
      } catch (e) {
        print('Error sending email verification: $e');
        // Continue anyway - user can resend later
      }

      // Save user info locally
      await _saveUserInfo(userCredential.user);

      return {
        'success': true,
        'user': userCredential.user,
        'message': 'Đăng ký thành công! Vui lòng kiểm tra email để xác nhận tài khoản.',
      };
    } on FirebaseAuthException catch (e) {
      String message = 'Đã xảy ra lỗi';
      if (e.code == 'weak-password') {
        message = 'Mật khẩu quá yếu. Vui lòng chọn mật khẩu mạnh hơn.';
      } else if (e.code == 'email-already-in-use') {
        message = 'Email này đã được sử dụng. Vui lòng đăng nhập hoặc dùng email khác.';
      } else if (e.code == 'invalid-email') {
        message = 'Email không hợp lệ.';
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Đã xảy ra lỗi: ${e.toString()}',
      };
    }
  }

  // Login with email and password
  Future<Map<String, dynamic>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check if email is verified
      if (!userCredential.user!.emailVerified) {
        await _auth.signOut();
        return {
          'success': false,
          'message': 'Vui lòng xác nhận email trước khi đăng nhập.',
          'needsVerification': true,
        };
      }

      // Save user info locally
      await _saveUserInfo(userCredential.user);

      return {
        'success': true,
        'user': userCredential.user,
        'message': 'Đăng nhập thành công!',
      };
    } on FirebaseAuthException catch (e) {
      String message = 'Đã xảy ra lỗi';
      if (e.code == 'user-not-found') {
        message = 'Không tìm thấy tài khoản với email này.';
      } else if (e.code == 'wrong-password') {
        message = 'Mật khẩu không đúng.';
      } else if (e.code == 'invalid-email') {
        message = 'Email không hợp lệ.';
      } else if (e.code == 'user-disabled') {
        message = 'Tài khoản đã bị vô hiệu hóa.';
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Đã xảy ra lỗi: ${e.toString()}',
      };
    }
  }

  // Resend verification email
  Future<Map<String, dynamic>> resendVerificationEmail() async {
    try {
      if (_auth.currentUser != null) {
        final user = _auth.currentUser!;
        print('Resending verification email to ${user.email}');
        
        await user.sendEmailVerification();
        
        print('Verification email sent successfully');
        return {
          'success': true,
          'message': 'Đã gửi lại email xác nhận đến ${user.email}. Vui lòng kiểm tra hộp thư (kể cả thư mục spam).',
        };
      }
      return {
        'success': false,
        'message': 'Không tìm thấy người dùng.',
      };
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException when resending email: ${e.code} - ${e.message}');
      String message = 'Đã xảy ra lỗi khi gửi email';
      if (e.code == 'too-many-requests') {
        message = 'Bạn đã yêu cầu gửi email quá nhiều lần. Vui lòng đợi một lúc rồi thử lại.';
      } else if (e.code == 'user-not-found') {
        message = 'Không tìm thấy người dùng.';
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      print('Error resending verification email: $e');
      return {
        'success': false,
        'message': 'Đã xảy ra lỗi: ${e.toString()}',
      };
    }
  }

  // Check email verification status
  Future<bool> checkEmailVerification() async {
    try {
      if (_auth.currentUser != null) {
        await _auth.currentUser!.reload();
        return _auth.currentUser!.emailVerified;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Verify email with code (if using email link verification)
  Future<Map<String, dynamic>> verifyEmailCode(String code) async {
    try {
      // Note: Firebase Auth doesn't use OTP codes by default for email verification
      // It uses email links. This is a placeholder for custom implementation
      // For now, we'll just check if email is verified
      await _auth.currentUser?.reload();
      if (_auth.currentUser?.emailVerified ?? false) {
        return {
          'success': true,
          'message': 'Email đã được xác nhận thành công!',
        };
      }
      return {
        'success': false,
        'message': 'Mã xác nhận không đúng hoặc đã hết hạn.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Đã xảy ra lỗi: ${e.toString()}',
      };
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
    await prefs.remove('user_display_name');
  }

  // Save user info locally
  Future<void> _saveUserInfo(User? user) async {
    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', user.email ?? '');
      await prefs.setString('user_display_name', user.displayName ?? '');
    }
  }

  // Get saved user info
  Future<Map<String, String?>> getSavedUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'email': prefs.getString('user_email'),
      'displayName': prefs.getString('user_display_name'),
    };
  }

  // Send password reset email
  Future<Map<String, dynamic>> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return {
        'success': true,
        'message': 'Đã gửi email đặt lại mật khẩu. Vui lòng kiểm tra hộp thư.',
      };
    } on FirebaseAuthException catch (e) {
      String message = 'Đã xảy ra lỗi';
      if (e.code == 'user-not-found') {
        message = 'Không tìm thấy tài khoản với email này.';
      } else if (e.code == 'invalid-email') {
        message = 'Email không hợp lệ.';
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Đã xảy ra lỗi: ${e.toString()}',
      };
    }
  }
}

