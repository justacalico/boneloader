import 'modio_user.dart';

class ModioComment {
  const ModioComment({
    required this.id,
    required this.modId,
    this.user,
    this.dateAdded,
    this.replyId = 0,
    this.threadPosition = '',
    this.karma = 0,
    this.karmaGuest = 0,
    this.content = '',
  });

  final int id;
  final int modId;
  final ModioUser? user;
  final DateTime? dateAdded;
  final int replyId;
  final String threadPosition;
  final int karma;
  final int karmaGuest;
  final String content;

  int get depth => threadPosition.isEmpty ? 1 : threadPosition.split('.').length;

  factory ModioComment.fromJson(Map<String, dynamic> j) => ModioComment(
        id: j['id'] as int? ?? 0,
        modId: j['mod_id'] as int? ?? j['resource_id'] as int? ?? 0,
        user: j['user'] is Map<String, dynamic>
            ? ModioUser.fromJson(j['user'] as Map<String, dynamic>)
            : null,
        dateAdded: j['date_added'] is int
            ? DateTime.fromMillisecondsSinceEpoch((j['date_added'] as int) * 1000)
            : null,
        replyId: j['reply_id'] as int? ?? 0,
        threadPosition: j['thread_position'] as String? ?? '',
        karma: j['karma'] as int? ?? 0,
        karmaGuest: j['karma_guest'] as int? ?? 0,
        content: j['content'] as String? ?? '',
      );
}
