import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/data/api_client.dart';

class MemoryTokenStore implements TokenStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String value) async => this.value = value;
  @override
  Future<void> clear() async => value = null;
}

void main() {
  late HttpServer server;
  late ApiClient client;
  late MemoryTokenStore store;
  late int rotations;
  late bool rejectRefresh;
  late bool revoked;
  late List<String> refreshKeys;

  setUp(() async {
    rotations = 0;
    rejectRefresh = false;
    revoked = false;
    refreshKeys = [];
    store = MemoryTokenStore();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    client = ApiClient(
        store: store, baseUri: Uri.parse('http://127.0.0.1:${server.port}'));
    server.listen((request) async {
      request.response.headers.contentType = ContentType.json;
      final path = request.uri.path;
      final body = await utf8.decoder.bind(request).join();
      JsonMap payload = {};
      if (path.endsWith('/login')) {
        payload = {
          'access_token': 'expired-access',
          'refresh_token': 'first-refresh'
        };
      } else if (path.endsWith('/auth/refresh')) {
        rotations++;
        refreshKeys.add(request.headers.value('X-Refresh-Request') ?? '');
        await Future<void>.delayed(const Duration(milliseconds: 40));
        if (rejectRefresh) {
          request.response.statusCode = 401;
          payload = {'message': 'Expired refresh token.'};
        } else {
          expect(jsonDecode(body)['refresh_token'], 'first-refresh');
          payload = {
            'access_token': 'fresh-access',
            'refresh_token': 'second-refresh'
          };
        }
      } else if (path.endsWith('/auth/logout')) {
        revoked = jsonDecode(body)['refresh_token'] == 'second-refresh';
        payload = {'ok': true};
      } else if (request.headers.value(HttpHeaders.authorizationHeader) !=
          'Bearer fresh-access') {
        request.response.statusCode = 401;
        payload = {'message': 'Access expired.'};
      } else {
        payload = {
          'user': {'id': 1}
        };
      }
      request.response.write(jsonEncode(payload));
      await request.response.close();
    });
  });

  tearDown(() async {
    client.close();
    await server.close(force: true);
  });

  test(
      'concurrent expired requests share one rotation and persist the new pair',
      () async {
    await client.login('fixture-phone', 'fixture-password');
    final pages =
        await Future.wait(List.generate(5, (_) => client.get('/office')));
    expect(pages.length, 5);
    expect(rotations, 1);
    expect(refreshKeys.single, matches(RegExp(r'^[0-9a-f-]{36}$')));
    final saved = jsonDecode(store.value!);
    expect(saved['access'], 'fresh-access');
    expect(saved['refresh'], 'second-refresh');
    await client.logout();
    expect(revoked, isTrue);
    expect(jsonDecode(store.value!)['access'], isNull);
    expect(jsonDecode(store.value!)['locale'], 'ru');
    expect(client.hasSession, isFalse);
  });

  test('rejected refresh expires the session without a retry loop', () async {
    await client.login('fixture-phone', 'fixture-password');
    rejectRefresh = true;
    var expired = 0;
    client.onSessionExpired = () => expired++;
    await expectLater(client.get('/office'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)));
    expect(rotations, 1);
    expect(expired, 1);
    expect(jsonDecode(store.value!)['access'], isNull);
    expect(jsonDecode(store.value!)['locale'], 'ru');
    expect(client.hasSession, isFalse);
  });
}
