import "package:createher/core/theme/app_colors.dart";
import "package:createher/models/memory_item.dart";
import "package:createher/state/memory_vault_revision.dart";
import "package:createher/state/profile_session.dart";
import "package:createher/widgets/chat/gradient_background.dart";
import "package:flutter/material.dart";
import "package:intl/intl.dart";

class MemoryVaultScreen extends StatelessWidget {
  const MemoryVaultScreen({super.key});

  static const routeName = "/memory-vault";

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat.yMMMd().add_jm();

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text("Memory vault"),
        ),
        body: ValueListenableBuilder<int>(
          valueListenable: MemoryVaultRevision.listenable,
          builder: (context, _, __) {
            final items = ProfileSession.instance.profile.memoryVault;
            if (items.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    "Shared moments you build together will appear here. "
                    "Your team can also send memories from the admin dashboard.",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                  ),
                ),
              );
            }
            final sorted = [...items]
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: sorted.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final m = sorted[i];
                return Dismissible(
                  key: ValueKey<String>(m.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete_outline_rounded,
                        color: Colors.white),
                  ),
                  onDismissed: (_) {
                    ProfileSession.instance.removeMemoryItem(m.id);
                  },
                  child: Material(
                    color: AppColors.gradientBottom.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: m.kind == MemoryItemKind.image &&
                              (m.imageUrl != null && m.imageUrl!.isNotEmpty)
                          ? () => _openImage(context, m.imageUrl!)
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  m.kind == MemoryItemKind.image
                                      ? Icons.image_outlined
                                      : Icons.notes_rounded,
                                  size: 20,
                                  color: AppColors.accentPink,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    m.title?.isNotEmpty == true
                                        ? m.title!
                                        : (m.kind == MemoryItemKind.image
                                            ? "Image"
                                            : "Note"),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                Text(
                                  dateFmt.format(m.createdAt),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                            if (m.source == "admin") ...[
                              const SizedBox(height: 6),
                              Text(
                                "From your team",
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: AppColors.accentPink
                                          .withValues(alpha: 0.9),
                                    ),
                              ),
                            ],
                            if (m.kind == MemoryItemKind.image &&
                                m.imageUrl != null &&
                                m.imageUrl!.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: AspectRatio(
                                  aspectRatio: 16 / 10,
                                  child: Image.network(
                                    m.imageUrl!,
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (context, child, progress) {
                                      if (progress == null) return child;
                                      return Center(
                                        child: SizedBox(
                                          width: 28,
                                          height: 28,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.accentPink
                                                .withValues(alpha: 0.8),
                                          ),
                                        ),
                                      );
                                    },
                                    errorBuilder: (_, __, ___) => Container(
                                      color: Colors.black26,
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.broken_image_outlined,
                                        color: Colors.white54,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            if (m.text != null && m.text!.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                m.text!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(height: 1.45),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _openImage(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black87,
        insetPadding: const EdgeInsets.all(16),
        child: InteractiveViewer(
          child: Image.network(url, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
