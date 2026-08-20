import '../models/user_model.dart';
import '../services/local_storage_service.dart';
import '../../core/constants/app_constants.dart';

abstract class AuthRepository {
  Future<UserModel> getCurrentUser();
  Future<UserModel> saveUser(UserModel user);
  Future<bool> verifyAdminPin(String pin);
  Future<UserModel> switchRole(UserRole targetRole);
}

class LocalAuthRepository implements AuthRepository {
  final LocalStorageService _storage;

  LocalAuthRepository({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService.instance;

  @override
  Future<UserModel> getCurrentUser() async {
    final rawUser = await _storage.getJsonObject(AppConstants.keyUserProfile);
    if (rawUser != null) {
      return UserModel.fromJson(rawUser);
    }
    final defaultUser = UserModel.defaultUser();
    await _storage.setJsonObject(AppConstants.keyUserProfile, defaultUser.toJson());
    return defaultUser;
  }

  @override
  Future<UserModel> saveUser(UserModel user) async {
    await _storage.setJsonObject(AppConstants.keyUserProfile, user.toJson());
    return user;
  }

  @override
  Future<bool> verifyAdminPin(String pin) async {
    return pin.trim() == AppConstants.defaultAdminPin;
  }

  @override
  Future<UserModel> switchRole(UserRole targetRole) async {
    UserModel current = await getCurrentUser();
    if (targetRole == UserRole.admin) {
      current = UserModel.defaultAdmin();
    } else {
      current = UserModel.defaultUser();
    }
    await saveUser(current);
    return current;
  }
}
