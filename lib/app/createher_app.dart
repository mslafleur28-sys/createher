import "package:createher/core/theme/app_theme.dart";
import "package:createher/screens/avatar/avatar_customization_screen.dart";
import "package:createher/screens/chat/chat_screen.dart";
import "package:createher/screens/home/home_screen.dart";
import "package:createher/screens/inbox/inbox_screen.dart";
import "package:createher/screens/memory/memory_vault_screen.dart";
import "package:createher/screens/personality/personality_test_screen.dart";
import "package:createher/screens/profile/profile_summary_screen.dart";
import "package:createher/screens/quick_start/quick_random_screen.dart";
import "package:createher/screens/splash/splash_screen.dart";
import "package:flutter/material.dart";

class CreateHerApp extends StatelessWidget {
  const CreateHerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "CreateHER",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.chatDark,
      themeMode: ThemeMode.dark,
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (_) => const SplashScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        InboxScreen.routeName: (_) => const InboxScreen(),
        MemoryVaultScreen.routeName: (_) => const MemoryVaultScreen(),
        AvatarCustomizationScreen.routeName: (_) => Theme(
              data: AppTheme.light,
              child: const AvatarCustomizationScreen(),
            ),
        QuickRandomScreen.routeName: (_) => Theme(
              data: AppTheme.light,
              child: const QuickRandomScreen(),
            ),
        PersonalityTestScreen.routeName: (_) => Theme(
              data: AppTheme.light,
              child: const PersonalityTestScreen(),
            ),
        ProfileSummaryScreen.routeName: (_) => Theme(
              data: AppTheme.light,
              child: const ProfileSummaryScreen(),
            ),
        ChatScreen.routeName: (ctx) {
          final id = ModalRoute.of(ctx)!.settings.arguments as String? ?? "";
          return ChatScreen(conversationId: id);
        },
      },
    );
  }
}
