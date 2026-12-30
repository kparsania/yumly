import 'account_store.dart';

enum SignUpResult { success, alreadyRegistered }

class SignUpRepository {
  Future<SignUpResult> signUp({
    required String phone,
    required String name,
    required String password,
  }) async {
    if (await AccountStore.find(phone) != null) {
      return SignUpResult.alreadyRegistered;
    }
    await AccountStore.create(phone: phone, name: name, password: password);
    return SignUpResult.success;
  }
}
