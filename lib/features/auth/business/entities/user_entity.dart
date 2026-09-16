import 'package:equatable/equatable.dart';

/// Entity untuk data user dari API /api/v1/auth/me
/// Untuk role "wali_murid" tidak ada avatar/profile photo
class UserEntity extends Equatable {
  final String id;
  final String email;
  final String name;
  final String provider;
  final String noWhatsapp;
  final String role;
  final String accountStatus;
  final String onboardingStatus;
  final bool emailVerified;
  final DateTime? emailVerifiedAt;
  final bool isPasswordUpdated;
  final DateTime lastLoginAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.provider,
    required this.noWhatsapp,
    required this.role,
    required this.accountStatus,
    required this.onboardingStatus,
    required this.emailVerified,
    this.emailVerifiedAt,
    required this.isPasswordUpdated,
    required this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Check if onboarding is completed
  bool get isOnboardingCompleted => onboardingStatus == 'completed';

  /// Check if email is verified
  bool get isEmailVerified => emailVerified;

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        provider,
        noWhatsapp,
        role,
        accountStatus,
        onboardingStatus,
        emailVerified,
        emailVerifiedAt,
        isPasswordUpdated,
        lastLoginAt,
        createdAt,
        updatedAt,
      ];
}
