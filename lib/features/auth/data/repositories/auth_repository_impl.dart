import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<ApiException, User>> login(String email, String password) async {
    try {
      final data = await remoteDataSource.login(email, password);
      await localDataSource.cacheTokens(
        accessToken: data['access_token'],
        refreshToken: data['refresh_token'],
      );
      return Right(data['user'] as User);
    } on ApiException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(NetworkException(e.toString()));
    }
  }

  @override
  Future<Either<ApiException, User>> register(String username, String email, String password) async {
    try {
      final data = await remoteDataSource.register(username, email, password);
      await localDataSource.cacheTokens(
        accessToken: data['access_token'],
        refreshToken: data['refresh_token'],
      );
      return Right(data['user'] as User);
    } on ApiException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(NetworkException(e.toString()));
    }
  }

  @override
  Future<Either<ApiException, void>> logout() async {
    try {
      await remoteDataSource.logout();
      await localDataSource.clearTokens();
      return const Right(null);
    } on ApiException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(NetworkException(e.toString()));
    }
  }

  @override
  Future<Either<ApiException, String>> refreshToken() async {
    // Actually the refresh interceptor handles this automatically.
    // This is just a placeholder if manual refresh is needed.
    return Left(ServerException('Not implemented'));
  }
}
