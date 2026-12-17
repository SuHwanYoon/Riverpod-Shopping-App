// 앱에서 공통으로 사용할 Dio 클라이언트를 Riverpod으로 제공합니다.
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_shopping_app/core/constants.dart';
import 'package:riverpod_shopping_app/features/auth/auth_provider.dart';
import 'package:riverpod_shopping_app/features/auth/auth_state.dart';

// API 요청마다 Dio를 직접 만들지 않고, 이 Provider에서 설정된 인스턴스를 재사용합니다.
final dioProvider = Provider((Ref ref) {
  // 모든 요청에 공통으로 적용할 기본 설정을 지정합니다.
  final dio = Dio(
    BaseOptions(
      // API의 기본 주소이므로 요청할 때는 경로만 전달할 수 있습니다.
      baseUrl: AppConstants.baseUrl,
      // 연결을 맺는 시간과 서버 응답을 기다리는 시간을 각각 제한합니다.
      // 제한 시간을 넘기면 요청이 무한히 대기하지 않고 오류로 끝납니다.
      connectTimeout: AppConstants.connectionTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      // Content-Type은 보내는 본문의 형식을, Accept는 원하는 응답 형식을 알립니다.
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // 인터셉터는 요청과 응답 처리 과정에 끼어들어 통신 내용을 확인합니다.
  // 헤더와 본문에 토큰이나 개인정보가 포함되면 로그에도 노출될 수 있으므로 디버그 모드에서만 활성화합니다.
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        // 요청 정보, 요청 헤더와 본문을 각각 로그에 포함합니다.
        request: true,
        requestHeader: true,
        requestBody: true,
        // 서버가 돌려준 응답 헤더와 본문을 각각 로그에 포함합니다.
        responseHeader: true,
        responseBody: true,
        // 요청 처리 중 발생한 오류도 로그에 포함합니다.
        error: true,
      ),
    );
  }

  // 설정이 완료된 Dio를 Provider의 값으로 반환합니다.
  return dio;
});

// 현재 인증 정보를 공용 Dio의 헤더에 반영해 인증 요청에 사용할 클라이언트를 제공합니다.
final authenticatedDioProvider = Provider<Dio>((ref) {
  // read는 이 시점의 상태를 읽지만 이후 인증 상태 변경을 구독하지는 않습니다.
  final authState = ref.read(authProvider);
  // 새 클라이언트를 만들지 않으므로 아래 헤더 변경은 공용 Dio에도 적용됩니다.
  final dio = ref.read(dioProvider);
  // 인증 성공 상태에서만 사용자 토큰을 꺼내고, 그 외 상태에서는 토큰이 없습니다.
  final token = authState is AuthStateAuthenticated
      ? authState.user.token
      : null;
  if (token != null) {
    // 서버가 토큰을 인증 정보로 인식하도록 Bearer 방식의 헤더를 설정합니다.
    dio.options.headers['Authorization'] = 'Bearer $token';
  } else {
    // 토큰이 없으면 이전 사용자의 인증 헤더가 남지 않도록 제거합니다.
    dio.options.headers.remove('Authorization');
  }

  // 헤더 설정을 마친 동일한 Dio 인스턴스를 반환합니다.
  return dio;
});
