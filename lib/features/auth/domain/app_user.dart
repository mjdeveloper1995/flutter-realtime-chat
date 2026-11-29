import 'package:equatable/equatable.dart';

/// The signed-in user, independent of Firebase types.
class AppUser extends Equatable {
  const AppUser({required this.id, required this.email, this.displayName});

  final String id;
  final String email;
  final String? displayName;

  String get name =>
      displayName?.isNotEmpty == true ? displayName! : email.split('@').first;

  @override
  List<Object?> get props => [id, email, displayName];
}
