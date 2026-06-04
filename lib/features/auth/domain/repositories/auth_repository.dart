import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<ApiException, User>> login(String email, String password);
  Future<Either<ApiException, User>> register(String username, String email, String password);
  Future<Either<ApiException, void>> logout();
  Future<Either<ApiException, String>> refreshToken();
}
