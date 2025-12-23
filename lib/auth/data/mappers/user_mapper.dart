import 'package:pocketbase/pocketbase.dart';
import '../../domain/models/user.dart';

/// Convierte RecordModel de PocketBase a modelo User
class UserMapper {
  static User fromRecord(RecordModel record) {
    return User(
      id: record.id,
      email: record.getStringValue('email'),
      name: record.getStringValue('name'),
      role: record.getStringValue('role'),
      avatar: record.getStringValue('avatar').isEmpty
          ? null
          : record.getStringValue('avatar'),
      created: DateTime.parse(record.created),
      updated: DateTime.parse(record.updated),
    );
  }

  static Map<String, dynamic> toJson(User user) {
    return {
      'id': user.id,
      'email': user.email,
      'name': user.name,
      'role': user.role,
      'avatar': user.avatar,
      'created': user.created.toIso8601String(),
      'updated': user.updated.toIso8601String(),
    };
  }
}
