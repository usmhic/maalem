import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maalem/api/client.dart';
import 'package:maalem/api/maalem_api.dart';
import 'package:maalem/api/token_store.dart';

/// A JSON response recorded from the demo API (see `tool/capture_fixtures.py`).
Object? fixture(String name) => jsonDecode(File('test/fixtures/$name.json').readAsStringSync());

/// The recording of [name] in the request's language (`name.en.json`) when there is one,
/// else the French recording. Reference data such as service names is translated.
Object? localizedFixture(String name, http.Request request) {
  final lang = request.headers['accept-language'] ?? 'fr';
  final file = File('test/fixtures/$name.$lang.json');
  return file.existsSync() ? jsonDecode(file.readAsStringSync()) : fixture(name);
}

typedef Handler = Object? Function(http.Request request);

/// An in-memory API: routes `METHOD /path` (under `/api/v1`, without the query) to handlers.
///
/// Requests without a route answer 404 in the API's error shape, and every request
/// is recorded in [requests] so tests can check what the app sent.
class FakeBackend {
  FakeBackend({bool signedInAsProvider = false}) {
    final me = signedInAsProvider ? 'me_provider' : 'me_customer';
    routes.addAll({
      'GET /config': (_) => fixture('config'),
      'GET /categories': (r) => localizedFixture('categories', r),
      'GET /cities': (r) => localizedFixture('cities', r),
      'GET /cities/tanger/districts': (r) => localizedFixture('districts', r),
      'GET /providers': (r) => localizedFixture('providers', r),
      'GET /providers/youssef-plomberie': (r) => localizedFixture('provider', r),
      'GET /providers/youssef-plomberie/reviews': (_) => fixture('provider_reviews'),
      'GET /me': (_) => fixture(me),
      'GET /bookings': (r) => fixture(r.url.queryParameters['scope'] == 'past' ? 'bookings_past' : 'bookings_active'),
      // A professional has conversations as one, and as a customer of others.
      'GET /conversations': (_) => [
        if (signedInAsProvider) ...fixture('pro_conversations')! as List<Object?>,
        ...(fixture('conversations')! as List<Object?>).skip(signedInAsProvider ? 1 : 0),
      ],
      'GET /conversations/unread-count': (_) => {'unread': 1},
      'GET /notifications': (_) => fixture('notifications'),
      'GET /pro/dashboard': (_) => fixture('pro_dashboard'),
      'GET /pro/profile': (_) => fixture('pro_profile'),
      'GET /pro/bookings': (_) => fixture('pro_bookings'),
      'GET /pro/services': (_) => fixture('pro_services'),
      'GET /pro/availability': (_) => fixture('pro_availability'),
      'GET /pro/time-off': (_) => fixture('pro_time_off'),
      'GET /pro/earnings/summary': (_) => fixture('pro_earnings_summary'),
      'GET /pro/earnings': (_) => fixture('pro_earnings'),
      'GET /pro/payouts': (_) => fixture('pro_payouts'),
      'GET /pro/reviews': (_) => fixture('pro_reviews'),
      'POST /auth/logout': (_) => {'ok': true},
    });
    for (final name in ['booking_awaiting_payment', 'booking_confirmed', 'booking_completed']) {
      final booking = fixture(name)! as Map<String, Object?>;
      routes['GET /bookings/${booking['reference']}'] = (_) => booking;
    }
    final pending = fixture('pro_booking_pending')! as Map<String, Object?>;
    routes['GET /pro/bookings/${pending['reference']}'] = (_) => pending;
    final conversations = fixture('conversations')! as List<Object?>;
    for (final c in conversations.cast<Map<String, Object?>>()) {
      // Only one demo conversation has messages; the others answer with the same list.
      routes['GET /conversations/${c['id']}'] = (_) => c;
      routes['GET /conversations/${c['id']}/messages'] = (_) => fixture('messages');
      routes['POST /conversations/${c['id']}/read'] = (_) => {'ok': true};
    }
  }

  final routes = <String, Handler>{};
  final requests = <http.Request>[];

  /// Tokens the fake accepts. Other bearer tokens answer 401.
  String validAccessToken = 'access-1';

  late final http.Client client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path.replaceFirst('/api/v1', '');
    final key = '${request.method} $path';
    final handler = routes[key];
    if (handler == null) return _json(404, {'code': 'not_found', 'detail': 'No route for $key', 'errors': []});
    final auth = request.headers['Authorization'];
    if (auth != null && auth != 'Bearer $validAccessToken') {
      return _json(401, {'code': 'not_authenticated', 'detail': 'Expired', 'errors': []});
    }
    try {
      return _json(200, handler(request));
    } on FakeError catch (e) {
      return _json(e.status, {'code': e.code, 'detail': e.code, 'errors': e.errors});
    }
  });

  /// The API facade over this backend, with tokens already stored when [signedIn].
  Future<MaalemApi> api({bool signedIn = true}) async {
    final store = MemoryTokenStore();
    if (signedIn) await store.write(TokenPair(accessToken: validAccessToken, refreshToken: 'refresh-1'));
    return MaalemApi(ApiClient(baseUrl: 'https://api.test', tokens: store, httpClient: client));
  }

  static http.Response _json(int status, Object? body) => http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// Thrown by a handler to answer with an API error.
class FakeError implements Exception {
  FakeError(this.status, this.code, [this.errors = const []]);

  final int status;
  final String code;
  final List<Object?> errors;
}
