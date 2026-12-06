import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:limitless_code_template/core/constants/app_constants.dart';

/// The signed-in courier's session, kept in secure storage (Keychain /
/// encrypted prefs).
///
/// Loaded once at startup ([load], pre-resolved in DI), so [token] can be
/// read synchronously, e.g. by `AppInterceptors` to add the
/// `Authorization: Bearer <token>` header.
class AuthTokenStorage {
  AuthTokenStorage._(this._storage, this._token, this._userId);

  final FlutterSecureStorage _storage;
  String? _token;
  int? _userId;

  static Future<AuthTokenStorage> load(FlutterSecureStorage storage) async {
    final token = await storage.read(key: AppConstants.authTokenKey);
    final userId = await storage.read(key: AppConstants.userIdKey);
    return AuthTokenStorage._(storage, token, int.tryParse(userId ?? ''));
  }

  String? get token => _token;
  int? get userId => _userId;
  bool get isSignedIn => _token != null && _token!.isNotEmpty;

  Future<void> save({required String token, int? userId}) async {
    await _storage.write(key: AppConstants.authTokenKey, value: token);
    if (userId != null) {
      await _storage.write(key: AppConstants.userIdKey, value: '$userId');
    }
    _token = token;
    _userId = userId;
  }

  Future<void> clear() async {
    await _storage.delete(key: AppConstants.authTokenKey);
    await _storage.delete(key: AppConstants.userIdKey);
    _token = null;
    _userId = null;
  }
}
