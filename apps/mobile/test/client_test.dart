import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maalem/api/client.dart';
import 'package:maalem/api/token_store.dart';
import 'package:maalem/state/session.dart';

import 'support/fake_backend.dart';

void main() {
  test('sends the language and the access token', () async {
    final backend = FakeBackend();
    final api = await backend.api();
    api.client.language = 'ar';
    await api.me();
    final request = backend.requests.single;
    expect(request.url.toString(), 'https://api.test/api/v1/me');
    expect(request.headers['accept-language'], 'ar');
    expect(request.headers['authorization'], 'Bearer access-1');
  });

  test('drops empty query values', () async {
    final backend = FakeBackend();
    final api = await backend.api(signedIn: false);
    await api.providers(q: '', page: 2);
    expect(backend.requests.single.url.queryParameters, {'sort': 'recommended', 'page': '2'});
  });

  test('refreshes an expired token once and retries', () async {
    final backend = FakeBackend();
    final api = await backend.api();
    backend.validAccessToken = 'access-2';
    var refreshes = 0;
    backend.routes['POST /auth/refresh'] = (_) {
      refreshes++;
      return {'access_token': 'access-2', 'refresh_token': 'refresh-2'};
    };
    // Two requests fail at the same time: only one refresh is made.
    await Future.wait([api.me(), api.me()]);
    expect(refreshes, 1);
    expect((await api.client.tokens.read())!.refreshToken, 'refresh-2');
  });

  test('ends the session when the refresh token is refused', () async {
    final backend = FakeBackend();
    final api = await backend.api();
    backend.validAccessToken = 'other';
    backend.routes['POST /auth/refresh'] = (_) => throw FakeError(401, 'not_authenticated');
    var expired = false;
    api.client.onSessionExpired = () => expired = true;
    await expectLater(api.me(), throwsA(isA<ApiException>().having((e) => e.isUnauthorized, 'unauthorized', true)));
    expect(expired, isTrue);
    expect(await api.client.tokens.read(), isNull);
  });

  for (final (what, failure) in [
    ('the server is in trouble', FakeError(503, 'unavailable')),
    ('the server is busy', FakeError(429, 'throttled')),
    ('the signal drops', http.ClientException('Connection closed')),
  ]) {
    test('stays signed in when $what while refreshing', () async {
      final backend = FakeBackend();
      final api = await backend.api();
      backend.validAccessToken = 'other';
      backend.routes['POST /auth/refresh'] = (_) => throw failure;
      final session = Session(api);
      await session.restore();
      expect(await api.client.tokens.read(), isNotNull);

      // Back to normal: the same tokens still work.
      backend.validAccessToken = 'access-1';
      await session.resume();
      expect(session.isSignedIn, isTrue);
    });
  }

  test('gives up on an answer that stalls halfway', () async {
    final client = MockClient.streaming(
      (_, _) async => http.StreamedResponse(StreamController<List<int>>().stream, 200),
    );
    final api = ApiClient(
      baseUrl: 'https://api.test',
      tokens: MemoryTokenStore(),
      httpClient: client,
      timeout: const Duration(milliseconds: 20),
    );
    await expectLater(api.get('/me'), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'network_error')));
  });

  test('never follows a redirect, which could take the token elsewhere', () async {
    http.BaseRequest? sent;
    final client = MockClient.streaming((request, _) async {
      sent = request;
      return http.StreamedResponse(const Stream.empty(), 302, headers: {'location': 'http://other.test/'});
    });
    final api = ApiClient(
      baseUrl: 'https://api.test',
      tokens: MemoryTokenStore(const TokenPair(accessToken: 'a', refreshToken: 'r')),
      httpClient: client,
    );
    await expectLater(api.get('/me'), throwsA(isA<ApiException>()));
    expect(sent!.followRedirects, isFalse);
  });

  test('maps error responses, with field messages', () async {
    final backend = FakeBackend();
    final api = await backend.api(signedIn: false);
    backend.routes['POST /auth/register'] = (_) => throw FakeError(422, 'validation_error', [
      {
        'field': 'password',
        'messages': ['Too short.'],
      },
    ]);
    await expectLater(
      api.register(fullName: 'A B', email: 'a@b.ma', password: 'x'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', 'validation_error')
            .having((e) => e.fields['password'], 'password', 'Too short.'),
      ),
    );
  });

  test('login stores the tokens', () async {
    final backend = FakeBackend();
    final api = await backend.api(signedIn: false);
    backend.routes['POST /auth/login'] = (_) => {
      'access_token': 'access-1',
      'refresh_token': 'r',
      'user': fixture('me_customer'),
    };
    final me = await api.login('amina@demo.maalem.ma', 'maalem-demo');
    expect(me.fullName, 'Amina Customer');
    expect(await api.client.tokens.read(), isA<TokenPair>());
  });
}
