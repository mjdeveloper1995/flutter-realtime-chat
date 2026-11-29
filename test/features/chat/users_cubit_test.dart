import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_realtime_chat/features/chat/domain/chat_user.dart';
import 'package:flutter_realtime_chat/features/chat/presentation/bloc/users_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_chat_repository.dart';

const me = ChatUser(id: 'me', name: 'Mayur', email: 'mayur@example.com');
const asha = ChatUser(id: 'a', name: 'Asha', email: 'asha@example.com');
const ravi = ChatUser(id: 'r', name: 'Ravi', email: 'ravi@example.com');

void main() {
  blocTest<UsersCubit, UsersState>(
    'loads everyone except me, sorted by name',
    build: () => UsersCubit(FakeChatRepository(users: [ravi, me, asha])),
    act: (c) => c.load('me'),
    expect: () => const [
      UsersState(loading: false, users: [asha, ravi]),
    ],
  );

  blocTest<UsersCubit, UsersState>(
    'filters by search query',
    build: () => UsersCubit(FakeChatRepository(users: [ravi, me, asha])),
    act: (c) async {
      c.load('me');
      await Future<void>.delayed(Duration.zero);
      c.search('rav');
    },
    verify: (c) => expect(c.state.visible, [ravi]),
  );
}
