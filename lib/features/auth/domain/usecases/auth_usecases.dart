import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<Either<ApiException, User>> call(String email, String password) {
    return repository.login(email, password);
  }
}

class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  Future<Either<ApiException, User>> call(String username, String email, String password) {
    return repository.register(username, email, password);
  }
}

class LogoutUseCase {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  Future<Either<ApiException, void>> call() {
    return repository.logout();
  }
}

class RefreshTokenUseCase {
  final AuthRepository repository;

  RefreshTokenUseCase(this.repository);

  Future<Either<ApiException, String>> call() {
    return repository.refreshToken();
  }
}
