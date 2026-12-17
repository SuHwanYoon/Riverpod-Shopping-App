import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_shopping_app/features/auth/auth_provider.dart';
import 'package:riverpod_shopping_app/features/auth/auth_state.dart';

/// 인증 상태에 따라 로그인 폼, 진행 표시기 또는 빈 화면을 보여주는 화면입니다.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    // 화면이 제거될 때 입력 컨트롤러도 해제해 더 이상 쓰지 않는 리소스를 정리합니다.
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 인증 상태를 구독하므로 로그인 진행 결과가 바뀌면 화면을 다시 구성합니다.
    final authState = ref.watch(authProvider);

    // Scaffold가 화면의 기본 틀을 만들고, SafeArea와 Padding이 콘텐츠를
    // 시스템 영역과 화면 가장자리에서 띄운 뒤 상태별 위젯을 배치합니다.
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          // 초기 상태에서는 폼, 오류 상태에서는 오류 메시지가 포함된 폼,
          // 로딩 상태에서는 진행 표시기, 인증 완료 상태에서는 빈 위젯을 표시합니다.
          child: switch (authState) {
            AuthStateInitial() => _buildLoginForm(context, isLoading: false),
            AuthStateError(message: final message) => _buildLoginForm(
              context,
              isLoading: false,
              errorMessage: message,
            ),
            AuthStateLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            AuthStateAuthenticated() => const Center(child: SizedBox.shrink()),
          },
        ),
      ),
    );
  }

  Widget? _buildLoginForm(
    BuildContext context, {
    required bool isLoading,
    String? errorMessage,
  }) {
    // Form은 _formKey를 통해 제출 시 모든 입력란을 한 번에 검증할 수 있게 하고,
    // Column은 제목·오류 안내·입력란·버튼을 화면 중앙에 세로로 배치합니다.
    return Form(
      key: _formKey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Shopping App',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // 로그인 실패 메시지가 있을 때만 오류 색상의 안내 상자를 추가합니다.
          if (errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              // BoxDecoration으로 오류 안내 상자의 배경색과 둥근 모서리를 지정합니다.
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Text(
                errorMessage,
                // TextStyle은 오류 배경 위에서도 읽기 쉽도록 테마의 대비 색을 적용합니다.
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          // 이메일 입력은 필수이며, 정규식으로 기본적인 이메일 형식도 확인합니다.
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            // InputDecoration은 입력란의 라벨 등 시각적 안내를 설정합니다.
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          // 비밀번호는 입력 내용을 화면에 노출하지 않고, 비어 있지 않은지 검사합니다.
          TextFormField(
            controller: _passwordController,
            // InputDecoration은 입력란의 라벨을, obscureText는 입력값 가림을 설정합니다.
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          // 로딩 중에는 중복 제출을 막기 위해 버튼을 비활성화합니다.
          ElevatedButton(
            onPressed: isLoading ? null : _onLoginPressed,
            // ElevatedButton.styleFrom으로 버튼 여백과 모양을 지정합니다.
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              // RoundedRectangleBorder는 버튼 테두리 모양과 모서리 둥글기를 정의합니다.
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            child: const Text('Login', style: TextStyle(fontSize: 16.0)),
          ),
        ],
      ),
    );
  }

  void _onLoginPressed() {
    // 유효성 검사에 실패하면 요청을 보내지 않고, 입력된 값이 모두 유효할 때만 notifier에 전달합니다.
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final email = _emailController.text;
    final password = _passwordController.text;

    ref.read(authProvider.notifier).login(email, password);
  }
}
