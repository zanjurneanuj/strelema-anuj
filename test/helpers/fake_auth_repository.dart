import 'package:strelema/core/database/app_database.dart';
import 'package:strelema/features/auth/models/user_model.dart';
import 'package:strelema/features/auth/repositories/auth_repository.dart';

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({this.currentUser}) : super(AppDatabase.instance);

  UserModel? currentUser;
  int loginCalls = 0;

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    loginCalls++;
    currentUser = UserModel(
      id: '1',
      name: email.split('@').first,
      email: email,
      createdAt: DateTime(2026),
    );
    return currentUser!;
  }

  @override
  Future<UserModel?> getCurrentUser() async => currentUser;

  @override
  Future<void> logout() async => currentUser = null;
}
