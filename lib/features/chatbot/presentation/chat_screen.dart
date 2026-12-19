import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/chat_message.dart';
import '../../../services/ai_service.dart';
import '../../../shared/components/empty_state.dart';
import '../../../shared/components/error_message.dart';
import '../../../shared/components/error_view.dart';
import '../../subjects/data/subjects_providers.dart';
import '../data/chat_providers.dart';
import 'widgets/message_bubble.dart';

/// Novi razgovor (conversationId == null) ili nastavak postojećeg.
/// [subjectId] se koristi samo za novi razgovor i daje AI-ju kontekst predmeta.
class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key, this.conversationId, this.subjectId});

  final String? conversationId;
  final String? subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = conversationId;
    final Widget body;

    if (id == null) {
      final subjectName = subjectId == null
          ? null
          : ref.watch(subjectProvider(subjectId!)).value?.name;

      body = ChatView(
        subjectId: subjectId,
        subjectName: subjectName,
        initialMessages: const [],
      );
    } else {
      final conversation = ref.watch(conversationProvider(id));
      final messages = ref.watch(conversationMessagesProvider(id));

      if (conversation.hasError || messages.hasError) {
        body = ErrorView(
          message: errorMessage(conversation.error ?? messages.error!),
          onRetry: () {
            ref.invalidate(conversationProvider(id));
            ref.invalidate(conversationMessagesProvider(id));
          },
        );
      } else if (!conversation.hasValue || !messages.hasValue) {
        body = const Center(child: CircularProgressIndicator());
      } else {
        body = ChatView(
          conversationId: id,
          subjectName: conversation.requireValue?.subjectName,
          initialMessages: messages.requireValue,
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('AI asistent')),
      body: SafeArea(child: body),
    );
  }
}

class ChatView extends ConsumerStatefulWidget {
  const ChatView({
    super.key,
    required this.initialMessages,
    this.conversationId,
    this.subjectId,
    this.subjectName,
  });

  final List<ChatMessage> initialMessages;
  final String? conversationId;
  final String? subjectId;
  final String? subjectName;

  @override
  ConsumerState<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<ChatView> {
  static const _modes = {
    'chat': 'Pitanje',
    'explain': 'Objasni',
    'summarize': 'Sažmi',
    'concepts': 'Pojmovi',
    'plan': 'Plan učenja',
  };

  static const _hints = {
    'chat': 'Postavi pitanje...',
    'explain': 'Nalepi tekst koji želiš da ti objasnim...',
    'summarize': 'Nalepi tekst koji želiš da sažmem...',
    'concepts': 'Nalepi tekst iz kog izdvajam pojmove...',
    'plan': 'Npr. ispit za 10 dana, 5 tema...',
  };

  final _controller = TextEditingController();
  late final List<ChatMessage> _messages;
  String? _conversationId;
  String _mode = 'chat';
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _messages = [...widget.initialMessages];
    _conversationId = widget.conversationId;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _messages.add(ChatMessage.local('user', text));
      _sending = true;
      _error = null;
    });
    _controller.clear();

    try {
      final reply = await ref.read(aiServiceProvider).send(
            message: text,
            conversationId: _conversationId,
            subjectId: _conversationId == null ? widget.subjectId : null,
            mode: _mode,
          );
      if (!mounted) return;

      _conversationId = reply.conversationId;
      setState(() {
        _messages.add(ChatMessage.local('assistant', reply.reply));
        _mode = 'chat'; // režimi važe za jednu poruku
      });
      // Lista razgovora treba da prikaže novi/izmenjeni razgovor.
      ref.invalidate(conversationsProvider);
    } on AiException catch (e) {
      if (!mounted) return;
      // Vraćamo tekst u polje da korisnik može da pokuša ponovo.
      setState(() {
        _messages.removeLast();
        _error = e.message;
      });
      _controller.text = text;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    // Lista je obrnuta (reverse), pa je najnovija poruka uvek pri dnu.
    final itemCount = _messages.length + (_sending ? 1 : 0);

    return Column(
      children: [
        if (widget.subjectName != null)
          Container(
            width: double.infinity,
            color: AppColors.primaryLight,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.book_outlined,
                    size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Kontekst: ${widget.subjectName}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: _messages.isEmpty && !_sending
              ? const EmptyState(
                  icon: Icons.auto_awesome,
                  title: 'Kako mogu da pomognem?',
                  message:
                      'Pitaj bilo šta iz gradiva, nalepi tekst da ga objasnim '
                      'ili sažmem, ili zatraži plan učenja.',
                )
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: itemCount,
                  itemBuilder: (context, index) {
                    if (_sending && index == 0) {
                      return const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: _TypingBubble(),
                      );
                    }
                    final offset = _sending ? 1 : 0;
                    final message = _messages[_messages.length - 1 - (index - offset)];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: MessageBubble(message: message),
                    );
                  },
                ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ErrorMessage(message: _error!),
          ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final entry in _modes.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: _mode == entry.key,
                    onSelected: (_) => setState(() => _mode = entry.key),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 5,
                  maxLength: 4000,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: _hints[_mode],
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Pošalji',
                onPressed: _sending ? null : _send,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Mehur "AI piše..." dok čekamo odgovor.
class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text('AI razmišlja...',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}