import "package:createher/core/theme/app_colors.dart";
import "package:createher/models/conversation.dart";
import "package:createher/services/chat_service.dart";
import "package:createher/widgets/chat/chat_bubble.dart";
import "package:createher/widgets/chat/glass_container.dart";
import "package:createher/widgets/chat/gradient_background.dart";
import "package:createher/widgets/chat/human_badge.dart";
import "package:createher/widgets/chat/powered_by_footer.dart";
import "package:createher/widgets/chat/typing_indicator.dart";
import "package:flutter/material.dart";

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversationId});

  static const routeName = "/chat";

  final String conversationId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  final _chat = ChatService.instance;
  int _lastMsgLen = 0;
  bool _lastTyping = false;

  @override
  void initState() {
    super.initState();
    _chat.markRead(widget.conversationId);
    _lastMsgLen = _chat.messagesFor(widget.conversationId).length;
    _lastTyping = _chat.isTyping(widget.conversationId);
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Conversation? _meta() {
    try {
      return _chat.conversations.firstWhere((c) => c.id == widget.conversationId);
    } catch (_) {
      return null;
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) {
        return;
      }
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final meta = _meta();
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 12, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      color: AppColors.textPrimary,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meta?.title ?? "Chat",
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const HumanBackedBadge(compact: true),
                              if (meta?.humanOnline ?? false) ...[
                                const SizedBox(width: 10),
                                const HumanOnlineRow(dense: true),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<void>(
                  stream: _chat.onChanged,
                  builder: (context, _) {
                    final msgs = _chat.messagesFor(widget.conversationId);
                    final typing = _chat.isTyping(widget.conversationId);
                    if (msgs.length != _lastMsgLen ||
                        typing != _lastTyping) {
                      _lastMsgLen = msgs.length;
                      _lastTyping = typing;
                      _scrollToEnd();
                    }
                    if (msgs.isNotEmpty) {
                      _chat.markRead(widget.conversationId);
                    }
                    return ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      itemCount: msgs.length + (typing ? 1 : 0),
                      itemBuilder: (context, i) {
                        if (typing && i == msgs.length) {
                          return const Padding(
                            padding: EdgeInsets.only(bottom: 10),
                            child: TypingIndicator(),
                          );
                        }
                        final m = msgs[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ChatBubble(
                            key: ValueKey(m.id),
                            message: m,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const PoweredByHumansFooter(),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: GlassContainer(
                  borderRadius: 28,
                  padding: const EdgeInsets.only(left: 6, right: 6, top: 4, bottom: 4),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: "Send a heart",
                        onPressed: () {
                          _chat.sendHeart(widget.conversationId);
                        },
                        icon: const Icon(Icons.favorite_rounded),
                        color: AppColors.accentPink,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _text,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: const InputDecoration(
                            hintText: "Message…",
                            border: InputBorder.none,
                            isDense: true,
                          ),
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      Material(
                        color: AppColors.accentPink,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: IconButton(
                          onPressed: _send,
                          icon: const Icon(Icons.send_rounded),
                          color: const Color(0xFF1A0D2E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _send() {
    final t = _text.text;
    _text.clear();
    _chat.sendText(widget.conversationId, t);
  }
}
