import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session.dart';

/// The versions of the app: the first screen for someone new, one for customers, one for professionals.
/// The team works on the web, so the app has nothing for them.
enum AppView { welcome, customer, pro }

/// Which version this phone shows.
///
/// A professional gets their own, and may look at the customers' one: the phone remembers it until they
/// sign out. Someone without an account is asked once what brings them.
class ViewController extends ChangeNotifier {
  ViewController(this._session, {this._welcomed = false, this._asCustomer = false}) : _signedIn = _session.isSignedIn {
    _session.addListener(_onSession);
  }

  /// What was chosen on this phone before.
  static Future<ViewController> load(Session session) async {
    final prefs = await SharedPreferences.getInstance();
    return ViewController(
      session,
      welcomed: prefs.getBool(_welcomedKey) ?? false,
      asCustomer: prefs.getBool(_asCustomerKey) ?? false,
    );
  }

  static const _welcomedKey = 'maalem.welcomed';
  static const _asCustomerKey = 'maalem.asCustomer';

  final Session _session;
  bool _welcomed;
  bool _asCustomer;
  bool _signedIn;

  AppView get current {
    final user = _session.user;
    if (user == null) return _welcomed ? AppView.customer : AppView.welcome;
    return user.isProvider && !_asCustomer ? AppView.pro : AppView.customer;
  }

  /// Look around as a customer, with or without an account.
  Future<void> showCustomer() => _set(welcomed: true, asCustomer: _session.isSignedIn);

  /// Back to the professional's own version.
  Future<void> showPro() => _set(asCustomer: false);

  void _onSession() {
    final signedIn = _session.isSignedIn;
    if (signedIn == _signedIn) return;
    _signedIn = signedIn;
    _set(welcomed: true, asCustomer: signedIn && _asCustomer);
  }

  Future<void> _set({bool? welcomed, required bool asCustomer}) async {
    _welcomed = welcomed ?? _welcomed;
    _asCustomer = asCustomer;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([prefs.setBool(_welcomedKey, _welcomed), prefs.setBool(_asCustomerKey, _asCustomer)]);
  }

  @override
  void dispose() {
    _session.removeListener(_onSession);
    super.dispose();
  }
}
