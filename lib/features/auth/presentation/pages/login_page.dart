import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../movie/presentation/pages/movie_list_page.dart';
import '../controller/auth_controller.dart';
import '../state/auth_state.dart';

class AdminLoginPage extends ConsumerStatefulWidget {
  const AdminLoginPage({super.key});

  @override
  ConsumerState<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends ConsumerState<AdminLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      await ref
          .read(authControllerProvider.notifier)
          .login(
            phoneNumber: _phoneController.text.trim(),
            password: _passwordController.text.trim(),
          );
    }
  }

  void _maybeRedirectIfAuthenticated(AuthState authState) {
    if (authState.isAuthenticated) {
      // جلوگیری از چند بار هدایت شدن
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MovieListPage()),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authStateAsync = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            icon: const Icon(Icons.exit_to_app),
          ),
        ],
      ),
      body: authStateAsync.when(
        // حالت لودینگ اولیه (چک کردن وضعیت احراز هویت)
        loading: () => const Center(child: CircularProgressIndicator()),

        // اگر خطا داشتیم در چک اولیه یا ورود
        error: (e, _) => Center(child: Text('خطا: $e')),

        // وقتی اطلاعات کاربر لود شد
        data: (authState) {
          // اگر لاگین است ریدایرکت شود
          if (authState.isAuthenticated) {
            _maybeRedirectIfAuthenticated(authState);

            // جلوگیری از رندر فرم، تا هنگام ریدایرکت فقط لودر نمایش داده شود
            return const Center(child: CircularProgressIndicator());
          }

          // اگر هنوز لاگین نیست فرم ورود را نمایش بده
          return _buildLoginForm(authState);
        },
      ),
    );
  }

  // استخراج فرم به تابع جدا برای خوانایی
  Widget _buildLoginForm(AuthState authState) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Card(
                elevation: 6,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'ورود مدیر',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),
                          // شماره موبایل
                          TextFormField(
                            controller: _phoneController,
                            decoration: const InputDecoration(
                              labelText: 'شماره موبایل',
                              suffixIcon: Icon(Icons.phone_android),
                            ),
                            keyboardType: TextInputType.phone,
                            validator: (value) => value == null || value.isEmpty
                                ? 'الزامی'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          // رمز عبور
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'رمز عبور',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'الزامی'
                                : null,
                          ),
                          const SizedBox(height: 24),
                          // دکمه ورود
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: authState.isLoading ? null : _submit,
                              child: authState.isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('ورود'),
                            ),
                          ),
                          // پیام خطا
                          if (authState.errorMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Text(
                                authState.errorMessage!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
