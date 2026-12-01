import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/app_exception.dart';
import '../mock/mock_data.dart';
import '../models/models.dart';

abstract class AuthRepository {
  Future<User?> restoreSession();
  Future<User> login({required String identifier, required String password});
  Future<User> register({
    required String username,
    required String email,
    required String password,
    required List<String> conditions,
    required String city,
  });
  Future<void> requestPasswordReset({required String email});
  Future<User> updateProfile(User updated);
  Future<void> logout();
}

class MockAuthRepository implements AuthRepository {
  static const String _sessionKey = 'immuno_demo_logged_in';
  static const String _usernameKey = 'immuno_demo_username';

  User _currentUser = MockUsersData.demoUser;

  @override
  Future<User?> restoreSession() async {
    await Future<void>.delayed(MockSimulationConfig.simulatedDelay);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool loggedIn = prefs.getBool(_sessionKey) ?? false;
    if (!loggedIn) return null;

    final String? savedUsername = prefs.getString(_usernameKey);
    if (savedUsername != null && savedUsername.isNotEmpty) {
      _currentUser = _currentUser.copyWith(username: savedUsername);
    }
    return _currentUser;
  }

  @override
  Future<User> login({
    required String identifier,
    required String password,
  }) async {
    await simulateMockNetwork();
    final String normalized = identifier.trim().toLowerCase().replaceFirst('@', '');
    final bool isDemoUser = normalized == 'kupu_ungu' ||
        normalized == MockUsersData.demoUser.email.toLowerCase();
    if (!isDemoUser || password.length < AppConstants.passwordMinLength) {
      throw const AppException(
        'Username atau kata sandi belum cocok. Gunakan akun demo @kupu_ungu ya.',
      );
    }

    _currentUser = MockUsersData.demoUser;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sessionKey, true);
    await prefs.setString(_usernameKey, _currentUser.username);
    return _currentUser;
  }

  @override
  Future<User> register({
    required String username,
    required String email,
    required String password,
    required List<String> conditions,
    required String city,
  }) async {
    await simulateMockNetwork();
    _currentUser = MockUsersData.demoUser.copyWith(
      id: 'u_demo_registered',
      username: username.trim().toLowerCase(),
      email: email.trim(),
      conditions: conditions,
      city: city.trim(),
      joinedRoomIds: const <String>[],
    );
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sessionKey, true);
    await prefs.setString(_usernameKey, _currentUser.username);
    return _currentUser;
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    await simulateMockNetwork();
  }

  @override
  Future<User> updateProfile(User updated) async {
    await simulateMockNetwork();
    _currentUser = updated;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usernameKey, _currentUser.username);
    return _currentUser;
  }

  @override
  Future<void> logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    await prefs.remove(_usernameKey);
  }
}
