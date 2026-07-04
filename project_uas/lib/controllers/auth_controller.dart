import '../services/firebase_service.dart';
import '../services/local_storage.dart';
import '../models/app_state.dart';


class AuthController {
  final FirebaseService _firebaseService;
  final LocalStorageService _localStorage;

  AuthController({
    FirebaseService? firebaseService,
    LocalStorageService? localStorage,
  })  : _firebaseService = firebaseService ?? FirebaseService(),
        _localStorage = localStorage ?? LocalStorageService();

  Future<UserData> login(String email, String password) async {
    final user = await _firebaseService.login(email, password);
    final name = user?.displayName?.isNotEmpty == true
        ? user!.displayName!
        : email.split('@').first;
    final userData = UserData(name: name, email: email, phone: user?.phoneNumber ?? '-');

    await _localStorage.saveSession(
      name: userData.name,
      email: userData.email,
      phone: userData.phone,
    );
    return userData;
  }

  Future<UserData> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    await _firebaseService.register(name: name, email: email, password: password);
    final userData = UserData(name: name, email: email, phone: phone);

    await _localStorage.saveSession(
      name: userData.name,
      email: userData.email,
      phone: userData.phone,
    );
    return userData;
  }

  Future<void> logout() async {
    await _firebaseService.logout();
    await _localStorage.clearSession();
  }

  Future<UserData?> restoreSession() async {
    final session = await _localStorage.loadSession();
    if (session == null) return null;
    return UserData(
      name: session['name']!,
      email: session['email']!,
      phone: session['phone']!,
    );
  }
}
