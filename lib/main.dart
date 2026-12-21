import 'package:material_ui/material_ui.dart';
import 'package:homeli/core/features/auth/providers/role_provider.dart';
import 'package:homeli/core/features/lister%20role/providers/my_listing_provider.dart';
import 'package:homeli/core/routing/app_router.dart';
import 'package:homeli/core/theme/app_theme.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  final sw = Stopwatch()..start();
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  debugPrint('binding: ${sw.elapsedMilliseconds}ms');

  await Supabase.initialize(
    url: 'https://depaphvgzaijinxbxche.supabase.co',
    publishableKey: 'sb_publishable_ey7FA_3TtPQomZIr9K6XYg_AWUJP896',
  );
  debugPrint('supabase: ${sw.elapsedMilliseconds}ms');

  final preferences = await SharedPreferences.getInstance();
  final hasSeenOnboarding =
      preferences.getBool(AppRouter.hasSeenOnboardingPreferenceKey) == true;
  final session = Supabase.instance.client.auth.currentSession;
  final hasExistingSession = session != null;
  final roleName = session?.user.userMetadata?['role'] as String?;
  final activeRole = roleName?.toUpperCase() == 'LISTER'
      ? UserRole.lister
      : UserRole.seeker;

  // Older installations may have an authenticated Supabase session but no
  // onboarding preference saved yet. Treat them as returning users.
  if (hasExistingSession && !hasSeenOnboarding) {
    await preferences.setBool(AppRouter.hasSeenOnboardingPreferenceKey, true);
  }

  AppRouter.initialLocation = hasExistingSession
      ? activeRole == UserRole.lister
            ? AppRouter.listerHome
            : AppRouter.seekerHome
      : hasSeenOnboarding
      ? AppRouter.signIn
      : AppRouter.onboarding;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserRoleProvider()..setRole(activeRole),
        ),
        ChangeNotifierProvider(create: (_) => MyListingsProvider()),
      ],
      child: MyApp(),
    ),
  );
  debugPrint('runApp called: ${sw.elapsedMilliseconds}ms');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    FlutterNativeSplash.remove();
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Homeli',
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
    );
  }
}
