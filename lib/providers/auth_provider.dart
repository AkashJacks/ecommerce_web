import 'package:flutter/foundation.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository repository;

  AuthProvider({required this.repository}) {
    loadCurrentUser();
  }

  UserModel _currentUser = UserModel.defaultUser();
  UserModel get currentUser => _currentUser;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool get isAdmin => _currentUser.role == UserRole.admin;

  Future<void> loadCurrentUser() async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await repository.getCurrentUser();
    } catch (_) {
      _currentUser = UserModel.defaultUser();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> switchToAdmin(String pin) async {
    final isValid = await repository.verifyAdminPin(pin);
    if (!isValid) return false;

    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await repository.switchRole(UserRole.admin);
      return true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> switchToCustomer() async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await repository.switchRole(UserRole.user);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    final updated = _currentUser.copyWith(
      name: name,
      email: email,
      phone: phone,
      address: address,
    );
    _currentUser = await repository.saveUser(updated);
    notifyListeners();
  }
}
