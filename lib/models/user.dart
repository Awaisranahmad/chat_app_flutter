import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final bool isOnline;
  final DateTime lastSeen;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.isOnline,
    required this.lastSeen,
    required this.createdAt,
  });

  /// Firestore returns [Timestamp] for date fields, while [toMap] stores
  /// [DateTime] — accept both so a map round-trips without a cast error.
  /// Anything else (missing, null, a string from a hand-edited document)
  /// falls back to now instead of crashing the user list.
  static DateTime _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  /// A field saved with the wrong type (e.g. a number typed into the
  /// Firestore console) must not crash parsing: `value as String?` would
  /// throw on it, so check the type and fall back to empty text.
  static String _toText(dynamic value) {
    if (value is String) return value.trim();
    return '';
  }

  static bool _toBool(dynamic value) => value is bool ? value : false;

  /// [uid] is the document id and always wins over any `uid` field stored
  /// inside the document, so a stale or wrong field cannot point a chat
  /// at the wrong user.
  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      name: _toText(data['name']),
      email: _toText(data['email']),
      isOnline: _toBool(data['isOnline']),
      lastSeen: _toDateTime(data['lastSeen']),
      createdAt: _toDateTime(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'uid': uid,
      'isOnline': isOnline,
      'lastSeen': lastSeen,
      'createdAt': createdAt,
    };
  }
}
