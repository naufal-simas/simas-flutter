import 'package:equatable/equatable.dart';

/// Entity untuk onboarding slide items
class OnboardingItem extends Equatable {
  final String illustrationPath;
  final String title;
  final String description;

  const OnboardingItem({
    required this.illustrationPath,
    required this.title,
    required this.description,
  });

  @override
  List<Object?> get props => [illustrationPath, title, description];
}
