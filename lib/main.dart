import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialise Firebase
  await Firebase.initializeApp();

  // Register the background FCM message handler before the app starts
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  runApp(
    // ProviderScope at the root — makes all providers accessible throughout
    const ProviderScope(
      child: HostelEaseApp(),
    ),
  );
}

class HostelEaseApp extends ConsumerStatefulWidget {
  const HostelEaseApp({super.key});

  @override
  ConsumerState<HostelEaseApp> createState() => _HostelEaseAppState();
}

class _HostelEaseAppState extends ConsumerState<HostelEaseApp> {
  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    final notifService = ref.read(notificationServiceProvider);
    await notifService.initialise();

    // Store FCM token on the user's Firestore document
    final token = await notifService.getToken();
    if (token != null) {
      final authService = ref.read(authServiceProvider);
      await authService.updateFcmToken(token);
    }

    // Refresh token when it rotates
    notifService.tokenStream.listen((newToken) async {
      final authService = ref.read(authServiceProvider);
      await authService.updateFcmToken(newToken);
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'HostelEase',
      debugShowCheckedModeBanner: false,

      // ─── Themes ───────────────────────────────────────────
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,

      // ─── Router ───────────────────────────────────────────
      routerConfig: router,
    );
  }
}
