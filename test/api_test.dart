import 'dart:convert';

import 'package:boneloader/services/modio_api.dart';
import 'package:boneloader/services/modio_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers.dart';

void main() {
  group('ModioClient', () {
    test('sends api_key and auth headers', () async {
      http.Request? seen;
      final client = ModioClient(
        httpClient: MockClient((req) async {
          seen = req;
          return http.Response('{"ok": true}', 200);
        }),
        accessToken: 'TOKEN',
      );
      await client.get('/me');
      expect(seen!.url.queryParameters['api_key'], ModioClient.defaultApiKey);
      expect(seen!.headers['Authorization'], 'Bearer TOKEN');
      expect(seen!.headers['Cookie'], contains('TOKEN'));
      expect(seen!.headers['X-Modio-Platform'], 'windows');
    });

    test('omits auth headers without a token', () async {
      http.Request? seen;
      final client = ModioClient(
        httpClient: MockClient((req) async {
          seen = req;
          return http.Response('{}', 200);
        }),
      );
      await client.get('/me');
      expect(seen!.headers.containsKey('Authorization'), isFalse);
    });

    test('throws ModioException with server message and ref', () async {
      final client = ModioClient(
        httpClient: MockClient(
          (req) async => http.Response(
            jsonEncode({
              'error': {'message': 'nope', 'error_ref': 12},
            }),
            422,
          ),
        ),
      );
      expect(
        () => client.get('/x'),
        throwsA(
          isA<ModioException>()
              .having((e) => e.statusCode, 'statusCode', 422)
              .having((e) => e.message, 'message', 'nope')
              .having((e) => e.errorRef, 'errorRef', 12),
        ),
      );
    });

    test('uses reasonPhrase and tolerates non-json errors', () async {
      final client = ModioClient(
        httpClient: MockClient(
          (req) async =>
              http.Response('not json', 401, reasonPhrase: 'Unauthorized'),
        ),
      );
      expect(
        () => client.get('/x'),
        throwsA(
          isA<ModioException>()
              .having((e) => e.isAuth, 'isAuth', isTrue)
              .having((e) => '$e', 'toString', contains('401')),
        ),
      );
    });

    test('covers post put delete verbs', () async {
      final verbs = <String>[];
      final client = ModioClient(
        httpClient: MockClient((req) async {
          verbs.add(req.method);
          return http.Response('{}', 200);
        }),
      );
      await client.post('/a', {'k': 'v'});
      await client.put('/b', {'k': 'v'});
      await client.delete('/c');
      expect(verbs, ['POST', 'PUT', 'DELETE']);
    });
  });

  group('ModioApi', () {
    Future<http.Response> Function(http.Request) handler(
      String fragment,
      Object body,
    ) => (req) async {
      expect(req.url.path, contains(fragment));
      return jsonResponse(body);
    };

    test('email auth request and exchange', () async {
      var posts = 0;
      final api = ModioApi(
        ModioClient(
          httpClient: MockClient((req) async {
            posts++;
            if (req.url.path.contains('emailrequest')) {
              expect(req.bodyFields['email'], 'a@b.c');
              return jsonResponse({});
            }
            expect(req.url.path, contains('emailexchange'));
            expect(req.bodyFields['security_code'], '12345');
            return jsonResponse({
              'access_token': 'tok',
              'date_expires': 1899999999,
            });
          }),
        ),
      );
      await api.requestEmailCode('a@b.c');
      final res = await api.exchangeEmailCode('12345');
      expect(res.accessToken, 'tok');
      expect(res.expiresAt, isNotNull);
      expect(posts, 2);
    });

    test('exchange without expiry', () async {
      final api = apiResponding({
        'emailexchange': (req) async => jsonResponse({'access_token': 't'}),
      });
      final res = await api.exchangeEmailCode('x');
      expect(res.expiresAt, isNull);
    });

    test('getMe', () async {
      final api = apiResponding({'/me': handler('/me', userJson())});
      final u = await api.getMe();
      expect(u.username, 'tester');
    });

    test('getMods applies query sort tags and paging', () async {
      http.Request? seen;
      final api = ModioApi(
        ModioClient(
          httpClient: MockClient((req) async {
            seen = req;
            return jsonResponse({
              'data': [modJson()],
              'result_count': 1,
              'result_total': 40,
            });
          }),
        ),
      );
      final page = await api.getMods(
        query: 'bone',
        sort: ModSort.newest,
        tags: ['Map'],
        limit: 24,
      );
      expect(page.data.single.name, 'Cool Map');
      expect(page.total, 40);
      expect(seen!.url.path, contains('games/@bonelab/mods'));
      expect(seen!.url.queryParameters['_q'], 'bone');
      expect(seen!.url.queryParameters['_sort'], '-date_live');
      expect(seen!.url.queryParameters['tags'], 'Map');
      expect(seen!.url.queryParameters['_limit'], '24');
    });

    test('getMods minimal omits optional params', () async {
      http.Request? seen;
      final api = ModioApi(
        ModioClient(
          httpClient: MockClient((req) async {
            seen = req;
            return jsonResponse({
              'data': [],
              'result_count': 0,
              'result_total': 0,
            });
          }),
        ),
      );
      await api.getMods();
      expect(seen!.url.queryParameters.containsKey('_q'), isFalse);
      expect(seen!.url.queryParameters.containsKey('tags'), isFalse);
      expect(seen!.url.queryParameters['_sort'], '-ratings_weighted_aggregate');
    });

    test('getMod single', () async {
      final api = apiResponding({'mods/101': handler('mods/101', modJson())});
      expect((await api.getMod(101)).id, 101);
    });

    test('comments crud and karma', () async {
      final calls = <String>[];
      final api = ModioApi(
        ModioClient(
          httpClient: MockClient((req) async {
            calls.add('${req.method} ${req.url.path}');
            if (req.method == 'GET') {
              return jsonResponse({
                'data': [commentJson()],
                'result_count': 1,
                'result_total': 1,
              });
            }
            if (req.method == 'POST' && req.url.path.endsWith('karma')) {
              expect(req.bodyFields['karma'], '1');
              return jsonResponse({});
            }
            if (req.method == 'DELETE') return jsonResponse({});
            if (req.method == 'PUT') {
              expect(req.bodyFields['content'], 'edited');
              return jsonResponse(commentJson(id: 9));
            }
            return jsonResponse(commentJson(id: 9));
          }),
        ),
      );
      final page = await api.getComments(101);
      expect(page.data.single.content, 'Great mod!');
      expect(page.total, 1);
      final added = await api.addComment(101, 'hi', replyId: 3);
      expect(added.id, 9);
      await api.addComment(101, 'hi');
      final edited = await api.updateComment(101, 9, 'edited');
      expect(edited.id, 9);
      await api.deleteComment(101, 9);
      await api.rateComment(101, 9, 1);
      expect(calls.where((c) => c.startsWith('DELETE')), hasLength(1));
    });

    test('rateMod and getMyRating', () async {
      final api = ModioApi(
        ModioClient(
          httpClient: MockClient((req) async {
            if (req.method == 'POST' && req.url.path.endsWith('ratings')) {
              expect(req.bodyFields['rating'], '1');
              return jsonResponse({});
            }
            expect(req.url.path, contains('/me/ratings'));
            return jsonResponse({
              'data': [
                {'rating': -1},
              ],
            });
          }),
        ),
      );
      await api.rateMod(101, 1);
      expect(await api.getMyRating(101), -1);
    });

    test('getMyRating returns 0 when unrated', () async {
      final api = apiResponding({
        'ratings': (req) async => jsonResponse({'data': []}),
      });
      expect(await api.getMyRating(1), 0);
    });

    test('subscribe and unsubscribe', () async {
      final api = ModioApi(
        ModioClient(
          httpClient: MockClient((req) async {
            if (req.method == 'DELETE') return jsonResponse({});
            return jsonResponse(modJson());
          }),
        ),
      );
      expect((await api.subscribe(101)).id, 101);
      await api.unsubscribe(101);
    });

    test('getSubscriptions and getAllSubscriptions paging', () async {
      var calls = 0;
      final api = ModioApi(
        ModioClient(
          httpClient: MockClient((req) async {
            calls++;
            expect(req.url.queryParameters['game_id'], '3809');
            final offset = int.parse(req.url.queryParameters['_offset']!);
            final count = offset == 0 ? 100 : 1;
            return jsonResponse({
              'data': [for (var i = 0; i < count; i++) modJson(id: offset + i)],
              'result_count': count,
              'result_total': 101,
            });
          }),
        ),
      );
      final subs = await api.getAllSubscriptions();
      expect(subs, hasLength(101));
      expect(calls, 2);
      final page = await api.getSubscriptions();
      expect(page.data, isNotEmpty);
    });

    test('getTagGroups', () async {
      final api = apiResponding({
        'taggroups': (req) async => jsonResponse({
          'data': [
            {
              'name': 'Genre',
              'tags': ['Map'],
            },
          ],
        }),
      });
      final groups = await api.getTagGroups();
      expect(groups.single.name, 'Genre');
    });
  });

  test('ModSort values', () {
    expect(ModSort.trending.value, '-downloads_today');
    expect(ModSort.downloads.value, '-downloads_total');
    expect(ModSort.updated.value, '-date_updated');
  });
}
