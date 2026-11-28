import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_client.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final ApiClient api = ApiClient();
  AuthStatus status = AuthStatus.unknown;
  Map<String, dynamic>? user;

  AuthProvider() {
    // si le serveur répond 401 (token expiré), on déconnecte
    api.onUnauthorized = () => logout();
  }

  String get username => (user?['username'] ?? '') as String;
  String get email => (user?['email'] ?? '') as String;
  String get userId => (user?['id'] ?? '') as String;

  /// Appelé au démarrage : vérifie si une session existe encore.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('token');
    if (saved == null) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    api.token = saved;
    try {
      user = Map<String, dynamic>.from(await api.get('/api/me'));
      status = AuthStatus.authenticated;
    } catch (_) {
      await _clear();
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final data = await api.post('/api/auth/login',
        body: {'email': email, 'password': password});
    api.token = data['token'] as String;
    user = Map<String, dynamic>.from(data['user']);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', api.token!);
    status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> register(String email, String username, String password,
      String confirm) async {
    await api.post('/api/auth/register', body: {
      'email': email,
      'username': username,
      'password': password,
      'confirmPassword': confirm,
    });
    await login(email, password);
  }

  Future<void> logout() async {
    await _clear();
    notifyListeners();
  }

  Future<void> _clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    api.token = null;
    user = null;
    status = AuthStatus.unauthenticated;
  }
}