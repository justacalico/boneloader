class ModioUser {
  const ModioUser({
    required this.id,
    required this.username,
    required this.nameId,
    this.displayName,
    this.profileUrl,
    this.avatarUrl,
    this.dateJoined,
    this.dateOnline,
  });

  final int id;
  final String username;
  final String nameId;
  final String? displayName;
  final String? profileUrl;
  final String? avatarUrl;
  final DateTime? dateJoined;
  final DateTime? dateOnline;

  String get shownName => displayName?.isNotEmpty == true ? displayName! : username;

  factory ModioUser.fromJson(Map<String, dynamic> json) => ModioUser(
        id: json['id'] as int? ?? 0,
        username: json['username'] as String? ?? '',
        nameId: json['name_id'] as String? ?? '',
        displayName: json['display_name'] as String?,
        profileUrl: json['profile_url'] as String?,
        avatarUrl: (json['avatar'] as Map<String, dynamic>?)?['thumb_100x100'] as String?,
        dateJoined: _ts(json['date_joined']),
        dateOnline: _ts(json['date_online']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'name_id': nameId,
        'display_name': displayName,
        'profile_url': profileUrl,
        'avatar': {'thumb_100x100': avatarUrl},
        'date_joined': dateJoined == null ? null : dateJoined!.millisecondsSinceEpoch ~/ 1000,
        'date_online': dateOnline == null ? null : dateOnline!.millisecondsSinceEpoch ~/ 1000,
      };
}

DateTime? _ts(dynamic v) => v is int && v > 0 ? DateTime.fromMillisecondsSinceEpoch(v * 1000) : null;
