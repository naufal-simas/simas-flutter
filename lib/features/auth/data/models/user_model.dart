import 'package:simas_mobile/features/auth/business/entities/user_entity.dart';

/// Model untuk data user dari API response
/// Extends UserEntity dan menambahkan JSON serialization
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    required super.provider,
    required super.noWhatsapp,
    required super.role,
    required super.accountStatus,
    required super.onboardingStatus,
    required super.emailVerified,
    super.emailVerifiedAt,
    required super.isPasswordUpdated,
    super.lastLoginAt,
    required super.createdAt,
    required super.updatedAt,
    super.googleId,
    super.avatarUrl,
  });

  /// Parse dari API response (response sudah dalam bentuk user object)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      provider: json['provider'] as String,
      noWhatsapp: json['no_whatsapp'] as String,
      role: json['role'] as String,
      accountStatus: json['account_status'] as String,
      onboardingStatus: json['onboarding_status'] as String,
      emailVerified: json['email_verified'] as bool,
      emailVerifiedAt: json['email_verified_at'] != null
          ? DateTime.parse(json['email_verified_at'] as String)
          : null,
      isPasswordUpdated: json['is_password_updated'] as bool,
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      googleId: json['google_id'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'provider': provider,
      'no_whatsapp': noWhatsapp,
      'role': role,
      'account_status': accountStatus,
      'onboarding_status': onboardingStatus,
      'email_verified': emailVerified,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'is_password_updated': isPasswordUpdated,
      'last_login_at': lastLoginAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'google_id': googleId,
      'avatar_url': avatarUrl,
    };
  }

  /// Convert dari Entity ke Model
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      name: entity.name,
      provider: entity.provider,
      noWhatsapp: entity.noWhatsapp,
      role: entity.role,
      accountStatus: entity.accountStatus,
      onboardingStatus: entity.onboardingStatus,
      emailVerified: entity.emailVerified,
      emailVerifiedAt: entity.emailVerifiedAt,
      isPasswordUpdated: entity.isPasswordUpdated,
      lastLoginAt: entity.lastLoginAt,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      googleId: entity.googleId,
      avatarUrl: entity.avatarUrl,
    );
  }
}
