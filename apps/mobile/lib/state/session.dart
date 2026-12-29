import 'package:flutter/foundation.dart';

import '../api/client.dart';
import '../api/maalem_api.dart';
import '../api/models.dart';

/// The signed-in user, shared by the whole app.
///
/// Listeners (the router, the navigation bar) rebuild when the user signs in or
/// out, or when their profile changes.
class Session extends ChangeNotifier {
  Session(this.api) {
    api.client.onSessionExpired = () {
      if (_user != null) {
        _user = null;
        notifyListeners();
      }
    };
  }

  final MaalemApi api;
  Me? _user;
  bool _restored = false;

  Me? get user => _user;
  bool get isSignedIn => _user != null;

  /// Whether [restore] has finished (the splash screen waits for it).
  bool get restored => _restored;

  /// Load the user from stored tokens, if any.
  Future<void> restore() async {
    try {
      if (await api.client.tokens.read() != null) _user = await api.me();
    } on ApiException catch (e) {
      // Keep the tokens on network errors: the user is still signed in.
      if (e.isUnauthorized) await api.client.tokens.clear();
    } finally {
      _restored = true;
      notifyListeners();
    }
  }

  /// Try [restore] again if the phone had no signal when the app started.
  Future<void> resume() async {
    if (_restored && !isSignedIn && await api.client.tokens.read() != null) await restore();
  }

  Future<void> login(String email, String password) async {
    _user = await api.login(email.trim(), password);
    notifyListeners();
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String language,
    String? city,
  }) async {
    _user = await api.register(
      fullName: fullName.trim(),
      email: email.trim(),
      password: password,
      phone: phone.trim(),
      language: language,
      city: city,
    );
    notifyListeners();
  }

  /// Reload the user, for example after creating a professional profile.
  Future<void> refresh() async {
    _user = await api.me();
    notifyListeners();
  }

  void update(Me user) {
    _user = user;
    notifyListeners();
  }

  Future<void> logout({bool everywhere = false}) async {
    if (everywhere) {
      await api.logoutAll();
    } else {
      await api.logout();
    }
    _user = null;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    await api.deleteAccount();
    _user = null;
    notifyListeners();
  }
}
