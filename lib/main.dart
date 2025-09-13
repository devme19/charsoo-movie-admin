import 'package:charsoo_movie_admin/core/network/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/di/core_providers.dart';
import 'core/network/api_client.dart';
import 'features/auth/data/datasources/local_data_source/auth_local_data_source_impl.dart';
import 'features/auth/presentation/pages/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sharedPrefs = await SharedPreferences.getInstance();
  final authLocalDataSource = AuthLocalDataSourceImpl(sharedPrefs);
  final apiClient = ApiClient(
    baseUrl: AppConfig.baseUrl,
    authLocalDataSource: authLocalDataSource,
  );

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      apiClientProvider.overrideWithValue(apiClient),
    ],
  );

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'پنل ادمین چارسو مووی',
      home: const AdminLoginPage(),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
      ),
    );
  }
}
