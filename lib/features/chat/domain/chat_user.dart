import 'package:equatable/equatable.dart';

/// A person you can chat with.
class ChatUser extends Equatable {
  const ChatUser({
    required this.id,
    required this.name,
    required this.email,
    this.online = false,
    this.lastSeen,
  });

  final String id;
  final String name;
  final String email;
  final bool online;
  final DateTime? lastSeen;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    final letters = parts.take(2).map((p) => p.isEmpty ? '' : p[0]).join();
    return letters.toUpperCase();
  }

  @override
  List<Object?> get props => [id, name, email, online, lastSeen];
}
