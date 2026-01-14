import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    // 인증 상태 리스너
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners();
    });
  }

  // 회원가입
  Future<bool> signUp(String email, String password) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 회원가입 성공 후 자동 로그인을 막기 위해 로그아웃
      await _auth.signOut();

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _error = _getErrorMessage(e.code);
      if (kDebugMode) {
        debugPrint('회원가입 오류: ${e.code} - ${e.message}');
      }
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = '회원가입 중 오류가 발생했습니다: ${e.toString()}';
      if (kDebugMode) {
        debugPrint('회원가입 예외: $e');
      }
      notifyListeners();
      return false;
    }
  }

  // 로그인
  Future<bool> signIn(String email, String password) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _error = _getErrorMessage(e.code);
      if (kDebugMode) {
        debugPrint('로그인 오류: ${e.code} - ${e.message}');
      }
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = '로그인 중 오류가 발생했습니다: ${e.toString()}';
      if (kDebugMode) {
        debugPrint('로그인 예외: $e');
      }
      notifyListeners();
      return false;
    }
  }

  // 로그아웃
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      _error = '로그아웃 중 오류가 발생했습니다.';
      notifyListeners();
    }
  }

  // 에러 메시지 변환
  String _getErrorMessage(String code) {
    switch (code) {
      case 'weak-password':
        return '비밀번호가 너무 약합니다. (최소 6자 이상)';
      case 'email-already-in-use':
        return '이미 사용 중인 이메일입니다.';
      case 'user-not-found':
        return '등록되지 않은 이메일입니다.';
      case 'wrong-password':
        return '비밀번호가 잘못되었습니다.';
      case 'invalid-email':
        return '유효하지 않은 이메일 형식입니다.';
      case 'operation-not-allowed':
        return '이메일/비밀번호 인증이 활성화되지 않았습니다.';
      case 'network-request-failed':
        return '네트워크 연결을 확인해주세요.';
      case 'too-many-requests':
        return '너무 많은 요청이 발생했습니다. 잠시 후 다시 시도해주세요.';
      case 'user-disabled':
        return '비활성화된 계정입니다.';
      default:
        if (kDebugMode) {
          return '인증 중 오류가 발생했습니다. (오류 코드: $code)';
        }
        return '인증 중 오류가 발생했습니다.';
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
