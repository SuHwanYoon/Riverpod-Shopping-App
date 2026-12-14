// 앱에서 공통으로 사용할 Dio 클라이언트를 Riverpod으로 제공합니다.
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_shopping_app/core/constants.dart';

// API 요청마다 Dio를 직접 만들지 않고, 이 Provider에서 설정된 인스턴스를 재사용합니다.
final dioProvider = Provider((Ref ref) {
  // 모든 요청에 공통으로 적용할 기본 설정을 지정합니다.
  final dio = Dio(
    BaseOptions(
      // API의 기본 주소이므로 요청할 때는 경로만 전달할 수 있습니다.
      baseUrl: AppConstants.baseUrl,
      // 서버 연결 및 응답 대기 제한 시간입니다.
      connectTimeout: AppConstants.connectionTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      // 요청과 응답에서 JSON을 기본 형식으로 사용합니다.
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // 개발 중 요청·응답과 오류를 확인할 수 있도록 로그를 출력합니다.
  dio.interceptors.add(
    LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ),
  );

  // 설정이 완료된 Dio를 Provider의 값으로 반환합니다.
  return dio;
});
