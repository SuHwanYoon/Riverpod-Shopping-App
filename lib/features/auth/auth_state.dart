import 'package:riverpod_shopping_app/models/user.dart';

/// 인증 과정에서 화면이 표현할 수 있는 상태들의 공통 타입입니다.
/// 하위 상태를 이 파일의 클래스로 제한해, 상태 분기에서 모든 경우를 처리할 수 있게 합니다.
sealed class AuthState {
  const AuthState();
}

/// 아직 인증 작업을 시작하지 않은 상태입니다.
class AuthStateInitial extends AuthState {
  const AuthStateInitial();
}

/// 로그인 등 인증 작업이 진행 중인 상태입니다.
class AuthStateLoading extends AuthState {
  const AuthStateLoading();
}

/// 인증에 성공해 현재 사용자의 정보를 보유한 상태입니다.
class AuthStateAuthenticated extends AuthState {
  final User user;
  const AuthStateAuthenticated(this.user);
}

/// 인증에 실패해 화면에 전달할 오류 메시지를 보유한 상태입니다.
class AuthStateError extends AuthState {
  final String message;
  const AuthStateError(this.message);
}
