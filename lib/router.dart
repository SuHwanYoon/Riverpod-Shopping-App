import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_shopping_app/features/auth/auth_provider.dart';
import 'package:riverpod_shopping_app/features/auth/auth_state.dart';
import 'package:riverpod_shopping_app/features/auth/login_screen.dart';

// 로그인 없이 접근 가능한 경로를 모아 리다이렉트 판단에 사용합니다.
final _publicRoutes = ['/login'];

/// 인증 상태에 따라 화면 이동을 갱신하는 GoRouter를 제공합니다.
final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = _AuthChangeNotifier(ref);

  return GoRouter(
    // 앱이 시작될 때 처음 표시할 경로를 지정합니다.
    initialLocation: '/login',
    // 인증 상태가 바뀌면 GoRouter에 알림을 보내 리다이렉트를 다시 평가하게 합니다.
    refreshListenable: authNotifier,
    // 현재 인증 상태와 경로를 확인해 이동을 허용하거나 다른 경로로 보냅니다.
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isPublicRoute = _publicRoutes.contains(state.matchedLocation);

      // 인증 상태가 아직 초기화 중이면 현재 경로 이동에 개입하지 않습니다.
      if (authState is AuthStateInitial) return null;

      if (authState is AuthStateAuthenticated) {
        // 인증된 사용자는 공개 경로에 있으면 그대로 두고,
        // 공개 경로가 아니면 로그인 경로로 이동시킵니다.
        return isPublicRoute ? null : '/login';
      }
      // 그 밖의 상태에서는 현재 경로로 이동하도록 둡니다.
      return null;
    },
    // 앱에서 사용할 경로와 각 경로의 화면을 등록합니다.
    routes: [
      GoRoute(
        // 이 라우트가 처리할 URL 경로입니다.
        path: '/login',
        // 해당 경로에 도착했을 때 표시할 위젯을 생성합니다.
        builder: (context, state) => const LoginScreen(),
      ),
    ],
  );
});

/// Riverpod 인증 상태 변경을 GoRouter가 구독할 수 있는 알림으로 변환합니다.
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(Ref ref) {
    // 인증 상태가 바뀔 때마다 ChangeNotifier 알림을 보내 라우터가 리다이렉트를 다시 계산하게 합니다.
    ref.listen<AuthState>(authProvider, (previous, next) {
      notifyListeners();
    });
  }
}
