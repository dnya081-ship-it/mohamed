import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/core/utils/helpers.dart';

/// User resource returned by Laravel (or local demo profiles).
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.username,
    this.phone,
    this.avatarUrl,
    this.role,
    this.departmentId,
    this.departmentName,
    this.jobTitle,
    this.emailVerifiedAt,
    this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final String? username;
  final String? phone;
  final String? avatarUrl;

  /// Official role. Null only if the payload has not provided one yet.
  final UserRole? role;
  final int? departmentId;
  final String? departmentName;
  final String? jobTitle;
  final DateTime? emailVerifiedAt;
  final DateTime? createdAt;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  /// Display string for headers (department title or role fallback).
  String roleDisplayLabel({required String fallback}) {
    if (departmentName != null && departmentName!.trim().isNotEmpty) {
      return departmentName!.trim();
    }
    return switch (role) {
      UserRole.generalManager => 'General Manager',
      UserRole.departmentManager => 'Department Manager',
      UserRole.employee => 'Employee',
      null => fallback,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final department = json['department'];
    int? departmentId = Helpers.asIntOrNull(
      json['department_id'] ?? json['departmentId'],
    );
    String? departmentName = _optionalString(json['department_name']);

    if (department is Map<String, dynamic>) {
      departmentId ??= Helpers.asIntOrNull(department['id']);
      departmentName ??= _optionalString(department['name']);
    }

    return UserModel(
      id: Helpers.asInt(json['id']),
      name: Helpers.asString(json['name']),
      email: Helpers.asString(json['email']),
      username: _optionalString(json['username']),
      phone: _optionalString(json['phone']),
      avatarUrl: _optionalString(
        json['avatar_url'] ?? json['avatar'] ?? json['profile_photo_url'],
      ),
      role: UserRole.tryParse(json['role']),
      departmentId: departmentId,
      departmentName: departmentName,
      jobTitle: _optionalString(
        json['job_title'] ?? json['jobTitle'] ?? json['title'],
      ),
      emailVerifiedAt: Helpers.asDateTime(json['email_verified_at']),
      createdAt: Helpers.asDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'username': username,
      'phone': phone,
      'avatar_url': avatarUrl,
      'role': role?.apiValue,
      'department_id': departmentId,
      'department_name': departmentName,
      'job_title': jobTitle,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? username,
    String? phone,
    String? avatarUrl,
    UserRole? role,
    int? departmentId,
    String? departmentName,
    String? jobTitle,
    DateTime? emailVerifiedAt,
    DateTime? createdAt,
    bool clearAvatarUrl = false,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      role: role ?? this.role,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      jobTitle: jobTitle ?? this.jobTitle,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static String? _optionalString(Object? value) {
    final text = Helpers.asString(value, fallback: '').trim();
    return text.isEmpty ? null : text;
  }
}
