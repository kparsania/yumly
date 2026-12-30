import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account_store.dart';
import '../../data/auth_session.dart';

class AuthSessionState {
  final bool isReady;
  final bool isLoggedIn;
  final String? phone;
  final String? name;

  const AuthSessionState({
    this.isReady = false,
    this.isLoggedIn = false,
    this.phone,
    this.name,
  });

  AuthSessionState copyWith({
    bool? isReady,
    bool? isLoggedIn,
    String? phone,
    String? name,
  }) {
    return AuthSessionState(
      isReady: isReady ?? this.isReady,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      phone: phone ?? this.phone,
      name: name ?? this.name,
    );
  }
}

class AuthSessionNotifier extends ChangeNotifier {
  AuthSessionState _state = const AuthSessionState();

  AuthSessionState get state => _state;
  bool get isReady => _state.isReady;
  bool get isLoggedIn => _state.isLoggedIn;
  String? get phone => _state.phone;
  String? get name => _state.name;

  AuthSessionNotifier() {
    restore();
  }

  Future<void> restore() async {
    final loggedIn = await AuthSession.isLoggedIn();
    final savedPhone = loggedIn ? await AuthSession.phone() : null;
    final account = savedPhone != null
        ? await AccountStore.find(savedPhone)
        : null;
    _state = AuthSessionState(
      isReady: true,
      isLoggedIn: account != null,
      phone: account != null ? savedPhone : null,
      name: account?['name'] as String?,
    );
    notifyListeners();
  }

  /// Starts the session of an account that is already verified.
  Future<void> login({required String phone}) async {
    final userPhone = phone.trim();
    final account = await AccountStore.find(userPhone);
    await AuthSession.saveLogin(phone: userPhone);
    _state = AuthSessionState(
      isReady: true,
      isLoggedIn: true,
      phone: userPhone,
      name: account?['name'] as String?,
    );
    notifyListeners();
  }

  Future<void> logout() async {
    await AuthSession.clear();
    _state = const AuthSessionState(isReady: true, isLoggedIn: false);
    notifyListeners();
  }
}

final authSessionProvider = ChangeNotifierProvider<AuthSessionNotifier>((ref) {
  return AuthSessionNotifier();
});
