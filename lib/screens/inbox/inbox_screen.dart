import "package:createher/core/theme/app_colors.dart";
import "package:createher/models/conversation.dart";
import "package:createher/screens/chat/chat_screen.dart";
import "package:createher/screens/memory/memory_vault_screen.dart";
import "package:createher/services/chat_service.dart";
import "package:createher/widgets/chat/glass_container.dart";
import "package:createher/widgets/chat/gradient_background.dart";
import "package:createher/widgets/chat/human_badge.dart";
import "package:createher/widgets/chat/powered_by_footer.dart";
import "package:flutter/material.dart";
import "package:intl/intl.dart";

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  static const routeName = "/inbox";

  @override
  Widget build(BuildContext context) {
    final chat = ChatService.instance;
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      color: AppColors.textPrimary,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Messages",
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          const HumanBackedBadge(),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: "Memory vault",
                      onPressed: () => Navigator.of(context)
                          .pushNamed(MemoryVaultScreen.routeName),
                      icon: const Icon(Icons.inventory_2_outlined),
                      color: AppColors.textPrimary,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<void>(
                  stream: chat.onChanged,
                  builder: (context, _) {
                    final items = chat.conversations;
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        return _ConversationTile(conversation: items[i]);
                      },
                    );
                  },
                ),
              ),
              const PoweredByHumansFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat.MMMd().add_jm().format(conversation.lastMessageAt);
    final avatar = CircleAvatar(
      radius: 26,
      backgroundColor: AppColors.accentPink.withValues(alpha: 0.25),
      child: Text(
        conversation.avatarLetter,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
    );

    return GlassContainer(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.of(context).pushNamed(
            ChatScreen.routeName,
            arguments: conversation.id,
          );
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (conversation.humanOnline)
              _PulsingAvatarWrap(child: avatar)
            else
              avatar,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (conversation.unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentPink,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            "${conversation.unreadCount}",
                            style: const TextStyle(
                              color: Color(0xFF1A0D2E),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (conversation.humanOnline)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: HumanOnlineRow(dense: true),
                    ),
                  Text(
                    conversation.lastPreview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      time,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsingAvatarWrap extends StatefulWidget {
  const _PulsingAvatarWrap({required this.child});

  final Widget child;

  @override
  State<_PulsingAvatarWrap> createState() => _PulsingAvatarWrapState();
}

class _PulsingAvatarWrapState extends State<_PulsingAvatarWrap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = 0.5 + 0.5 * Curves.easeInOut.transform(_c.value);
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.humanPulse.withValues(alpha: 0.45 * t),
                blurRadius: 12 * t,
                spreadRadius: 1.2 * t,
              ),
            ],
          ),
          child: widget.child,
        );
      },
    );
  }
}
