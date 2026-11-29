import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/chat_repository.dart';
import '../../domain/chat_user.dart';

class UsersState extends Equatable {
  const UsersState({
    this.loading = true,
    this.users = const [],
    this.query = '',
  });

  final bool loading;
  final List<ChatUser> users;
  final String query;

  List<ChatUser> get visible {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return users;
    return users
        .where(
          (u) =>
              u.name.toLowerCase().contains(q) ||
              u.email.toLowerCase().contains(q),
        )
        .toList();
  }

  UsersState copyWith({bool? loading, List<ChatUser>? users, String? query}) =>
      UsersState(
        loading: loading ?? this.loading,
        users: users ?? this.users,
        query: query ?? this.query,
      );

  @override
  List<Object?> get props => [loading, users, query];
}

/// Live list of people to chat with, with search.
class UsersCubit extends Cubit<UsersState> {
  UsersCubit(this._repository) : super(const UsersState());

  final ChatRepository _repository;
  StreamSubscription<List<ChatUser>>? _subscription;

  void load(String currentUserId) {
    unawaited(_subscription?.cancel());
    _subscription = _repository
        .users(currentUserId: currentUserId)
        .listen((users) => emit(state.copyWith(loading: false, users: users)));
  }

  void search(String query) => emit(state.copyWith(query: query));

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
