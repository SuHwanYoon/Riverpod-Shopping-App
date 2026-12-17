import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_shopping_app/core/constants.dart';
import 'package:riverpod_shopping_app/core/dio_client.dart';
import 'package:riverpod_shopping_app/features/auth/auth_state.dart';
import 'package:riverpod_shopping_app/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 인증 상태를 보관하고, 앱 시작 시 저장된 토큰을 이용한 사용자 정보 복원을 시도합니다.
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // 초기 상태를 먼저 반환하고 세션 복원은 비동기로 진행합니다.
    _restoreSession();
    return const AuthStateInitial();
  }

  // ── Startup: restore session from saved token ─────────────
  /// 저장소에서 토큰을 읽고, 프로필 API 응답으로 인증 상태를 갱신합니다.
  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(AppConstants.tokenKey);

    // 토큰이 없으면 프로필 요청에 인증 정보를 보낼 수 없으므로 복원을 종료합니다.
    if (savedToken == null) {
      return;
    }

    try {
      // Dio 설정은 공용 provider에서 가져와 프로필 API를 호출합니다.
      final dio = ref.read(dioProvider);
      final response = await dio.get(
        AppConstants.profileRoute,
        options: Options(headers: {'Authorization': 'Bearer $savedToken'}),
      );
      // 응답의 사용자 정보를 모델로 변환해 현재 인증 상태에 반영합니다.
      final user = User.fromJson(response.data['user'] as Map<String, dynamic>);
      state = AuthStateAuthenticated(user);
    } catch (_) {
      // 요청 또는 응답 변환에 실패해도 현재는 오류 상태로 바꾸지 않습니다.
    }
  }

  // ── Login ────────────────────────────────────────────────
  /// 로그인 요청을 보내고, 결과에 따라 인증 상태를 성공 또는 오류로 갱신합니다.
  Future<void> login(String email, String password) async {
    // 요청 중 화면에서 진행 상태를 표시할 수 있도록 먼저 상태를 전환합니다.
    state = const AuthStateLoading();

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        AppConstants.loginRoute,
        data: {'email': email, 'password': password},
      );
      // 서버가 반환한 사용자 정보를 모델로 변환해 인증 완료 상태로 저장합니다.
      final user = User.fromJson(response.data as Map<String, dynamic>);
      state = AuthStateAuthenticated(user);
    } on DioException catch (e) {
      // 서버가 보낸 메시지가 있으면 사용하고, 없으면 HTTP 상태 코드에 맞는 안내를 선택합니다.
      final message =
          (e.response?.data as Map<String, dynamic>?)?['message'] as String? ??
          _httpErrorMessage(e.response?.statusCode);
      state = AuthStateError(message);
    } catch (_) {
      // 네트워크 오류 외의 예기치 않은 실패는 구체 정보 대신 일반 오류 상태로 알립니다.
      state = const AuthStateError('An unexpected error occurred');
    }
  }

  // ── Logout ───────────────────────────────────────────────
  /// 로그아웃 요청을 보내고, 세션을 정리한 뒤 인증 상태를 초기화합니다.
  Future<void> logout() async {
    // 저장된 세션을 먼저 지운 뒤 초기 상태로 바꿔, 로그아웃 후 이전 사용자 정보가 남지 않게 합니다.
    await _clearSession();
    state = const AuthStateInitial();
  }

  // ── Helpers ───────────────────────────────────────────────

  /// 기기에 저장된 인증 정보와 사용자 캐시를 삭제합니다.
  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    // 다음 실행이나 다른 화면에서 이전 세션을 복원하지 못하도록 관련 값을 모두 제거합니다.
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userIdKey);
    await prefs.remove('user_data');
  }

  /// HTTP 상태 코드를 로그인 화면에 전달할 오류 메시지로 바꿉니다.
  String _httpErrorMessage(int? code) => switch (code) {
    400 => 'Bad request',
    401 => 'Unauthorized',
    403 => 'Forbidden',
    429 => 'Too many requests',
    404 => 'Not found',
    500 => 'Internal server error',
    null => 'No response from server',
    _ => 'Login failed (error $code)',
  };
}

// 인증 상태를 관리하는 Riverpod 프로바이더입니다.
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
