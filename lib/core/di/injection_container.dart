import 'package:get_it/get_it.dart';
import '../network/api_client.dart';
import '../theme/theme_cubit.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/reels/presentation/bloc/reel_bloc.dart';
import '../../features/create/presentation/bloc/create_reel_bloc.dart';
import '../../features/create/presentation/bloc/create_story_bloc.dart';
import '../../features/stories/presentation/bloc/stories_feed_bloc.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/explore/presentation/bloc/explore_bloc.dart';
import '../../features/search/presentation/bloc/search_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core
  sl.registerLazySingleton(() => ThemeCubit());
  sl.registerLazySingleton(() => ApiClient());

  // Features - Auth
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()));
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => RefreshTokenUseCase(sl()));
  
  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<AuthLocalDataSource>(() => AuthLocalDataSourceImpl());
  
  // BLoCs
  sl.registerFactory(() => NotificationsBloc());
  sl.registerFactory(() => ExploreBloc(apiClient: sl()));
  sl.registerFactory(() => SearchBloc(apiClient: sl()));
  sl.registerFactory(() => AuthBloc(
    loginUseCase: sl(),
    registerUseCase: sl(),
    logoutUseCase: sl(),
  ));
  
  sl.registerFactory(() => ReelBloc(apiClient: sl()));
  sl.registerLazySingleton(() => CreateReelBloc(apiClient: sl()));
  sl.registerLazySingleton(() => CreateStoryBloc(apiClient: sl()));
  sl.registerFactory(() => StoriesFeedBloc(apiClient: sl()));
}
