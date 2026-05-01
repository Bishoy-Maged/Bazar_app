import 'package:bazar_app/api/api_client.dart';
import 'package:bazar_app/api/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlatziApi {
  PlatziApi({ApiClient? client})
      : _client = client ??
            ApiClient(baseUrl: 'https://api.escuelajs.co/api/v1');

  final ApiClient _client;

  static const _kAccessTokenKey = 'platzi_access_token';
  static const _kRefreshTokenKey = 'platzi_refresh_token';
  static const kIsLoggedInKey = 'isLoggedIn';
  static const kUserIdKey = 'userId';
  static const kUserNameKey = 'userName';
  static const kUserEmailKey = 'userEmail';

  Future<PlatziUser> signup({
    required String name,
    required String email,
    required String password,
    String? avatarUrl,
  }) async {
    final json = await _client.postJson(
      '/users/',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'avatar': avatarUrl ?? 'https://picsum.photos/800',
      },
    );
    return PlatziUser.fromJson(json);
  }

  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    final json = await _client.postJson(
      '/auth/login',
      body: {
        'email': email,
        'password': password,
      },
    );
    final tokens = AuthTokens.fromJson(json);
    if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
      throw ApiException('Login failed: missing tokens', details: json);
    }
    await _saveTokens(tokens);

    final user = await profile();
    await _saveSession(user);

    return tokens;
  }

  Future<PlatziUser> profile() async {
    final access = await accessToken();
    if (access == null || access.isEmpty) {
      throw ApiException('Not authenticated (missing access token)');
    }

    final json = await _client.getJson(
      '/auth/profile',
      headers: {
        'Authorization': 'Bearer $access',
      },
    );
    return PlatziUser.fromJson(json);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAccessTokenKey);
    await prefs.remove(_kRefreshTokenKey);
    await prefs.setBool(kIsLoggedInKey, false);
    await prefs.remove(kUserIdKey);
    await prefs.remove(kUserNameKey);
    await prefs.remove(kUserEmailKey);
  }

  Future<void> _saveSession(PlatziUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kIsLoggedInKey, true);
    await prefs.setInt(kUserIdKey, user.id);
    await prefs.setString(kUserNameKey, user.name);
    await prefs.setString(kUserEmailKey, user.email);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(kIsLoggedInKey) ?? false;
  }

  static Future<int?> userId() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(kUserIdKey)) return null;
    return prefs.getInt(kUserIdKey);
  }

  static Future<String?> userName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(kUserNameKey);
  }

  static Future<String?> userEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(kUserEmailKey);
  }

  Future<String?> accessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kAccessTokenKey);
  }

  Future<void> _saveTokens(AuthTokens tokens) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAccessTokenKey, tokens.accessToken);
    await prefs.setString(_kRefreshTokenKey, tokens.refreshToken);
  }
}

