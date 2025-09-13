import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../data/datasources/local_data_source/auth_local_data_source.dart';
import '../../data/datasources/local_data_source/auth_local_data_source_impl.dart';
import '../../data/datasources/remote_data_source/auth_remote_data_source.dart';
import '../../data/datasources/remote_data_source/auth_remote_data_source_impl.dart';
import '../../domain/repository/auth_repository.dart';
import '../../domain/repository/auth_repository_impl.dart';
import '../../domain/usecase/admin_login.dart';
import '../../domain/usecase/get_saved_token.dart';
import '../../domain/usecase/logout.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRemoteDataSourceImpl(apiClient);
});

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthLocalDataSourceImpl(prefs);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remote = ref.watch(authRemoteDataSourceProvider);
  final local = ref.watch(authLocalDataSourceProvider);
  return AuthRepositoryImpl(remote, local);
});

final adminLoginProvider = Provider<AdminLogin>(
  (ref) => AdminLogin(ref.watch(authRepositoryProvider)),
);

final getSavedTokenProvider = Provider<GetSavedToken>(
  (ref) => GetSavedToken(ref.watch(authRepositoryProvider)),
);

final logoutProvider = Provider<Logout>(
  (ref) => Logout(ref.watch(authRepositoryProvider)),
);
