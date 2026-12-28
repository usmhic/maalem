import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Access and refresh tokens returned by `/auth/login`, `/auth/register` and `/auth/refresh`.
class TokenPair {
  const TokenPair({required this.accessToken, required this.refreshToken});

  factory TokenPair.fromJson(Map<String, dynamic> json) =>
      TokenPair(accessToken: json['access_token'] as String, refreshToken: json['refresh_token'] as String);

  final String accessToken;
  final String refreshToken;

  Map<String, String> toJson() => {'access_token': accessToken, 'refresh_token': refreshToken};
}

/// Where the session tokens are kept between launches.
abstract interface class TokenStore {
  Future<TokenPair?> read();
  Future<void> write(TokenPair tokens);
  Future<void> clear();
}

/// Keeps tokens encrypted by the Android Keystore, or in the iOS Keychain: readable while the phone is
/// unlocked, and never copied to a backup or another phone.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage(iOptions: iosOptions);

  static const iosOptions = IOSOptions(accessibility: KeychainAccessibility.unlocked_this_device);

  static const _key = 'maalem.tokens';
  final FlutterSecureStorage _storage;
  TokenPair? _cache;
  bool _loaded = false;

  @override
  Future<TokenPair?> read() async {
    if (_loaded) return _cache;
    final raw = await _storage.read(key: _key);
    _cache = raw == null ? null : TokenPair.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    _loaded = true;
    return _cache;
  }

  @override
  Future<void> write(TokenPair tokens) async {
    _cache = tokens;
    _loaded = true;
    await _storage.write(key: _key, value: jsonEncode(tokens.toJson()));
  }

  @override
  Future<void> clear() async {
    _cache = null;
    _loaded = true;
    await _storage.delete(key: _key);
  }
}

/// In-memory store, for tests and previews.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this._tokens]);

  TokenPair? _tokens;

  @override
  Future<TokenPair?> read() async => _tokens;

  @override
  Future<void> write(TokenPair tokens) async => _tokens = tokens;

  @override
  Future<void> clear() async => _tokens = null;
}
