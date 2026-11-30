import '../models/modio_comment.dart';
import '../models/modio_mod.dart';
import '../models/modio_user.dart';
import 'modio_client.dart';

enum ModSort {
  trending('-downloads_today'),
  popular('-ratings_weighted_aggregate'),
  newest('-date_live'),
  updated('-date_updated'),
  downloads('-downloads_total');

  const ModSort(this.value);
  final String value;
}

class EmailAuthResult {
  const EmailAuthResult(this.accessToken, this.expiresAt);
  final String accessToken;
  final DateTime? expiresAt;
}

class ModioApi {
  const ModioApi(this.client);
  final ModioClient client;

  static const _game = 'games/${ModioClient.gameRef}';

  Future<void> requestEmailCode(String email) =>
      client.post('/oauth/emailrequest', {'email': email});

  Future<EmailAuthResult> exchangeEmailCode(String code) async {
    final res = await client.post('/oauth/emailexchange', {
      'security_code': code,
    });
    final m = res as Map<String, dynamic>;
    return EmailAuthResult(
      m['access_token'] as String,
      m['date_expires'] is int
          ? DateTime.fromMillisecondsSinceEpoch(
              (m['date_expires'] as int) * 1000,
            )
          : null,
    );
  }

  Future<ModioUser> getMe() async =>
      ModioUser.fromJson(await client.get('/me') as Map<String, dynamic>);

  Future<ModioPage<ModioMod>> getMods({
    String query = '',
    ModSort sort = ModSort.popular,
    List<String> tags = const [],
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await client.get('/$_game/mods', {
      '_limit': '$limit',
      '_offset': '$offset',
      '_sort': sort.value,
      if (query.isNotEmpty) '_q': query,
      if (tags.isNotEmpty) 'tags': tags.join(','),
    }) as Map<String, dynamic>;
    return _mods(res);
  }

  Future<ModioMod> getMod(int id) async => ModioMod.fromJson(
    await client.get('/$_game/mods/$id') as Map<String, dynamic>,
  );

  Future<ModioPage<ModioComment>> getComments(
    int modId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await client.get('/$_game/mods/$modId/comments', {
      '_limit': '$limit',
      '_offset': '$offset',
    }) as Map<String, dynamic>;
    return ModioPage(
      data: [
        for (final c in res['data'] as List? ?? const [])
          ModioComment.fromJson(c as Map<String, dynamic>),
      ],
      count: res['result_count'] as int? ?? 0,
      total: res['result_total'] as int? ?? 0,
    );
  }

  Future<ModioComment> addComment(
    int modId,
    String content, {
    int? replyId,
  }) async {
    final res = await client.post('/$_game/mods/$modId/comments', {
      'content': content,
      if (replyId != null && replyId > 0) 'reply_id': '$replyId',
    });
    return ModioComment.fromJson(res as Map<String, dynamic>);
  }

  Future<ModioComment> updateComment(
    int modId,
    int commentId,
    String content,
  ) async {
    final res = await client.put('/$_game/mods/$modId/comments/$commentId', {
      'content': content,
    });
    return ModioComment.fromJson(res as Map<String, dynamic>);
  }

  Future<void> deleteComment(int modId, int commentId) =>
      client.delete('/$_game/mods/$modId/comments/$commentId');

  Future<void> rateComment(int modId, int commentId, int karma) => client.post(
    '/$_game/mods/$modId/comments/$commentId/karma',
    {'karma': '$karma'},
  );

  Future<void> rateMod(int modId, int rating) =>
      client.post('/$_game/mods/$modId/ratings', {'rating': '$rating'});

  Future<ModioMod> subscribe(int modId) async => ModioMod.fromJson(
    await client.post('/$_game/mods/$modId/subscribe') as Map<String, dynamic>,
  );

  Future<void> unsubscribe(int modId) =>
      client.delete('/$_game/mods/$modId/subscribe');

  Future<ModioPage<ModioMod>> getSubscriptions({
    int limit = 50,
    int offset = 0,
  }) async {
    final res = await client.get('/me/subscribed', {
      'game_id': '${ModioClient.gameId}',
      '_limit': '$limit',
      '_offset': '$offset',
    }) as Map<String, dynamic>;
    return _mods(res);
  }

  Future<List<ModioMod>> getAllSubscriptions() async {
    final all = <ModioMod>[];
    var offset = 0;
    while (true) {
      final page = await getSubscriptions(limit: 100, offset: offset);
      all.addAll(page.data);
      if (page.data.length < 100) break;
      offset += 100;
    }
    return all;
  }

  Future<int> getMyRating(int modId) async {
    final res = await client.get('/me/ratings', {
      'game_id': '${ModioClient.gameId}',
      'mod_id': '$modId',
      '_limit': '1',
    }) as Map<String, dynamic>;
    final data = res['data'] as List? ?? const [];
    if (data.isEmpty) return 0;
    return data.first['rating'] as int? ?? 0;
  }

  Future<List<TagGroup>> getTagGroups() async {
    final res = await client.get('/$_game/taggroups') as Map<String, dynamic>;
    return [
      for (final g in res['data'] as List? ?? const [])
        TagGroup.fromJson(g as Map<String, dynamic>),
    ];
  }

  ModioPage<ModioMod> _mods(Map<String, dynamic> res) => ModioPage(
    data: [
      for (final m in res['data'] as List? ?? const [])
        ModioMod.fromJson(m as Map<String, dynamic>),
    ],
    count: res['result_count'] as int? ?? 0,
    total: res['result_total'] as int? ?? 0,
  );
}
