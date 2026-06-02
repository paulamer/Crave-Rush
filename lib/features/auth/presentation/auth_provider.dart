import 'package:flutter/foundation.dart';
import '../domain/auth_repository.dart';
import '../domain/user_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _errorMessage;

  AuthProvider({required AuthRepository repository}) : _repository = repository {
    _listenToAuthState();
  }

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _user != null;

  void _listenToAuthState() {
    _repository.authStateChanges.listen(
      (user) {
        _user = user;
        _status =
            user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
        notifyListeners();
      },
      onError: (e) {
        _user = null;
        _status = AuthStatus.unauthenticated;
        _errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  Future<bool> signIn({required String email, required String password}) async {
    _setLoading();
    final result = await _repository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.fold(
      (failure) {
        _setError(failure.message);
        return false;
      },
      (user) {
        _user = user;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setLoading();
    final result = await _repository.signUpWithEmailAndPassword(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
    return result.fold(
      (failure) {
        _setError(failure.message);
        return false;
      },
      (user) {
        _user = user;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> signInWithGoogle() async {
    _setLoading();
    final result = await _repository.signInWithGoogle();
    return result.fold(
      (failure) {
        _setError(failure.message);
        return false;
      },
      (user) {
        _user = user;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      },
    );
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> sendPasswordReset(String email) async {
    _setLoading();
    final result = await _repository.sendPasswordResetEmail(email);
    return result.fold(
      (failure) {
        _setError(failure.message);
        return false;
      },
      (_) {
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return true;
      },
    );
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void updateUserData(UserModel updatedUser) {
    _user = updatedUser;
    notifyListeners();
  }

  void _setLoading() {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = AuthStatus.error;
    _errorMessage = message;
    notifyListeners();
  }
}

