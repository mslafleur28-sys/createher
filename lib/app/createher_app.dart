import "package:createher/core/theme/app_theme.dart";
import "package:createher/screens/avatar/avatar_customization_screen.dart";
import "package:createher/screens/home/home_screen.dart";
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
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (_) => const SplashScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        AvatarCustomizationScreen.routeName: (_) =>
            const AvatarCustomizationScreen(),
        QuickRandomScreen.routeName: (_) => const QuickRandomScreen(),
        PersonalityTestScreen.routeName: (_) => const PersonalityTestScreen(),
        ProfileSummaryScreen.routeName: (_) => const ProfileSummaryScreen(),
      },
    );
  }
}
