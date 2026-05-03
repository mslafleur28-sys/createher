import "package:createher/core/theme/app_colors.dart";
import "package:createher/screens/avatar/avatar_customization_screen.dart";
import "package:createher/screens/inbox/inbox_screen.dart";
import "package:createher/screens/quick_start/quick_random_screen.dart";
import "package:createher/state/profile_session.dart";
import "package:createher/widgets/branding/createher_wordmark.dart";
import "package:createher/widgets/chat/gradient_background.dart";
import "package:createher/widgets/landing/landing_feature_card.dart";
import "package:createher/widgets/landing/landing_hero_avatar.dart";
import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = "/home";

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _featuresKey = GlobalKey();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToFeatures() {
    final ctx = _featuresKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        alignment: 0.1,
      );
    }
  }

  void _aboutSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.gradientBottom,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "About createHER",
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.accentPink,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "createHER pairs thoughtful customization with real human presence "
              "so your companion feels personal, grounded, and present.",
              style: GoogleFonts.inter(
                fontSize: 15,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _contactSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.gradientBottom,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Contact",
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.accentPink,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Reach out through your account settings or support channel "
              "(placeholder — wire your help desk URL here).",
              style: GoogleFonts.inter(
                fontSize: 15,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 720;
              return CustomScrollView(
                controller: _scroll,
                slivers: [
                  SliverToBoxAdapter(child: _header(context, wide)),
                  SliverToBoxAdapter(child: _hero(context, constraints.maxWidth)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: wide ? 48 : 20,
                      ),
                      child: KeyedSubtree(
                        key: _featuresKey,
                        child: _featureGrid(wide),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: _ctas(context)),
                  const SliverToBoxAdapter(child: SizedBox(height: 36)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool wide) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          const CreateHerLogoMark(size: 32),
          const SizedBox(width: 10),
          const CreateHerWordmark(fontSize: 21),
          const Spacer(),
          if (wide) ...[
            _link("Features", _scrollToFeatures),
            _link("About", _aboutSheet),
            _link("Contact", _contactSheet),
          ] else
            PopupMenuButton<String>(
              icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
              color: AppColors.gradientBottom,
              onSelected: (v) {
                if (v == "f") {
                  _scrollToFeatures();
                } else if (v == "a") {
                  _aboutSheet();
                } else if (v == "c") {
                  _contactSheet();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: "f", child: Text("Features")),
                const PopupMenuItem(value: "a", child: Text("About")),
                const PopupMenuItem(value: "c", child: Text("Contact")),
              ],
            ),
        ],
      ),
    );
  }

  Widget _link(String label, VoidCallback onTap) {
    return TextButton(
      onPressed: onTap,
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w500,
          fontSize: 15,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _hero(BuildContext context, double width) {
    final headline = GoogleFonts.inter(
      fontSize: width >= 600 ? 34 : 26,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: AppColors.textPrimary,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      child: Column(
        children: [
          LandingHeroAvatar(
            diameter: 156,
            portraitNetworkUrl:
                ProfileSession.instance.profile.readyPlayerMeThumbnailUrl,
          ),
          const SizedBox(height: 28),
          Text(
            "Meet Your Perfect Virtual Companion",
            textAlign: TextAlign.center,
            style: headline,
          ),
          const SizedBox(height: 14),
          Text(
            "Personalize her world — then connect with real human warmth in every chat.",
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 16,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureGrid(bool wide) {
    final cards = [
      const LandingFeatureCard(
        emoji: "💬",
        title: "Dedicated Team Member",
        body: "Engage in deep, meaningful chats with a real person.",
      ),
      const LandingFeatureCard(
        emoji: "🎨",
        title: "Full Customization",
        body: "Personalize every aspect of your companion.",
      ),
      const LandingFeatureCard(
        emoji: "⏰",
        title: "Always Available",
        body: "24/7 companionship whenever you need.",
      ),
    ];
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            Expanded(child: cards[i]),
            if (i < cards.length - 1) const SizedBox(width: 16),
          ],
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          cards[i],
          if (i < cards.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _ctas(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        children: [
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              elevation: 10,
              shadowColor: AppColors.accentPink.withValues(alpha: 0.55),
            ),
            onPressed: () {
              Navigator.of(context).pushNamed(InboxScreen.routeName);
            },
            child: Text(
              "Start Chatting Now",
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide(
                      color: AppColors.accentPink.withValues(alpha: 0.65),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  onPressed: () {
                    ProfileSession.instance.reset();
                    Navigator.of(context)
                        .pushNamed(AvatarCustomizationScreen.routeName);
                  },
                  child: Text(
                    "Customize her",
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide(
                      color: AppColors.accentPink.withValues(alpha: 0.65),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  onPressed: () {
                    ProfileSession.instance.reset();
                    Navigator.of(context)
                        .pushNamed(QuickRandomScreen.routeName);
                  },
                  child: Text(
                    "Surprise me",
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
