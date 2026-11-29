import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/media/image_picker_service.dart';
import '../../../../core/push/active_chat.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../domain/chat_repository.dart';
import '../../domain/chat_user.dart';
import '../bloc/chat_cubit.dart';
import '../presence_text.dart';
import '../widgets/message_bubble.dart';
import '../widgets/user_avatar.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({required this.other, super.key});

  final ChatUser other;

  @override
  Widget build(BuildContext context) {
    final me = context.read<AuthCubit>().state!;
    return BlocProvider(
      create: (_) => ChatCubit(
        getIt<ChatRepository>(),
        currentUserId: me.id,
        otherUserId: other.id,
      ),
      child: _ChatView(other: other, myId: me.id),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView({required this.other, required this.myId});

  final ChatUser other;
  final String myId;

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _input = TextEditingController();
  late final ActiveChat _activeChat = getIt<ActiveChat>();
  late final String _chatId;

  @override
  void initState() {
    super.initState();
    _chatId = context.read<ChatCubit>().chatId;
    _activeChat.value = _chatId;
  }

  @override
  void dispose() {
    if (_activeChat.value == _chatId) _activeChat.value = null;
    _input.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    final source = await showModalBottomSheet<ImageSourceType>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('pickGallery'),
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Photo library'),
              onTap: () => Navigator.pop(context, ImageSourceType.gallery),
            ),
            ListTile(
              key: const Key('pickCamera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSourceType.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final cubit = context.read<ChatCubit>();
    final image = await getIt<ImagePickerService>().pick(source);
    if (image != null) await cubit.sendImage(image);
  }

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    context.read<ChatCubit>().send(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: BlocBuilder<ChatCubit, ChatState>(
          builder: (context, state) {
            final other = state.other ?? widget.other;
            final status = state.otherTyping ? 'typing…' : presenceText(other);
            return Row(
              children: [
                UserAvatar(
                  initials: other.initials,
                  radius: 18,
                  online: other.online,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(other.name, overflow: TextOverflow.ellipsis),
                      Text(
                        status,
                        key: const Key('chatStatus'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: state.otherTyping
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      body: BlocListener<ChatCubit, ChatState>(
        listenWhen: (a, b) => b.error != null && a.error != b.error,
        listener: (context, state) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.error!))),
        child: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatCubit, ChatState>(
                builder: (context, state) {
                  if (state.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.messages.isEmpty) {
                    return Center(
                      child: Text('Say hi to ${widget.other.name} 👋'),
                    );
                  }
                  final messages = state.messages.reversed.toList();
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, i) => MessageBubble(
                      message: messages[i],
                      isMine: messages[i].isMine(widget.myId),
                      isRead: state.isRead(messages[i]),
                    ),
                  );
                },
              ),
            ),
            BlocSelector<ChatCubit, ChatState, bool>(
              selector: (state) => state.uploading,
              builder: (context, uploading) => uploading
                  ? const LinearProgressIndicator(key: Key('uploading'))
                  : const SizedBox.shrink(),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
                child: Row(
                  children: [
                    IconButton(
                      key: const Key('attachButton'),
                      tooltip: 'Send a photo',
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      onPressed: _attach,
                    ),
                    Expanded(
                      child: TextField(
                        key: const Key('messageInput'),
                        controller: _input,
                        minLines: 1,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Message',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                        ),
                        onChanged: context.read<ChatCubit>().onTextChanged,
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filled(
                      key: const Key('sendButton'),
                      tooltip: 'Send',
                      icon: const Icon(Icons.send_rounded),
                      onPressed: _send,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
