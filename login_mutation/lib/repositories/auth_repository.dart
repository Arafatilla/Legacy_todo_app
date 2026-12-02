import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_repository.g.dart';

class AuthRepository {
  final _mockDb = {
    "admin@example.com": "password123",
    'user@test.com': "123456",
  };

  Future<void> login(String email, String password) async {
    if (!_mockDb.containsKey(email) || _mockDb[email] != password) {
      throw Exception(" wrong email or Password");
    }
  }
}

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepository();
}
