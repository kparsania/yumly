import 'account_store.dart';

enum LoginResult { success, notRegistered, wrongPassword }

class AuthRepository {
  Future<LoginResult> login(String phone, String password) async {
    final account = await AccountStore.find(phone);
    if (account == null) return LoginResult.notRegistered;

    final hash = AccountStore.hashPassword(
      password,
      account['salt'] as String,
    );
    return hash == account['passwordHash']
        ? LoginResult.success
        : LoginResult.wrongPassword;
  }

  /// Returns false if the phone number is not registered.
  Future<bool> resetPassword(String phone, String password) async {
    final account = await AccountStore.find(phone);
    if (account == null) return false;

    await AccountStore.create(
      phone: phone,
      name: account['name'] as String,
      password: password,
    );
    return true;
  }
}
