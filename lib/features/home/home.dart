import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_shopping_app/core/dio_client.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Provider의 Dio 클라이언트를 구독해 설정을 읽고, 값이 바뀌면 화면을 다시 빌드합니다.
    final dio = ref.watch(dioProvider);

    // 앱 바와 본문 영역을 갖춘 기본 화면 구조를 제공합니다.
    return Scaffold(
      appBar: AppBar(title: const Text('ShopWave')),
      // 상태 안내와 API 주소를 세로로 묶어 화면 중앙에 보여 줍니다.
      body: Center(
        child: Column(
          children: [
            const Text('riverpod is working!'),
            const SizedBox(height: 8),
            // 현재 Dio 설정의 기본 URL을 보여 주어 요청 대상 서버를 확인할 수 있습니다.
            Text(
              'API: ${dio.options.baseUrl}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
