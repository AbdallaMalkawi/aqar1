import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'utils/router.dart';
import 'constants/app_theme.dart';

// ─── LANGUAGE PROVIDER ────────────────────────────────────────
class LanguageNotifier extends StateNotifier<Locale> {
  LanguageNotifier() : super(const Locale('en'));

  void toggle() {
    state = state.languageCode == 'en'
        ? const Locale('ar')
        : const Locale('en');
  }

  bool get isArabic => state.languageCode == 'ar';
}

final languageProvider =
    StateNotifierProvider<LanguageNotifier, Locale>(
  (ref) => LanguageNotifier(),
);

// ─── MAIN ─────────────────────────────────────────────────────
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await _checkSession();
  runApp(const ProviderScope(child: AqarApp()));
}

Future<void> _checkSession() async {
  const storage = FlutterSecureStorage();
  final token = await storage.read(key: 'jwt_token');
  if (token != null && token.isNotEmpty) {
    appRouter.go('/home');
  } else {
    appRouter.go('/login');
  }
}

// ─── ROOT APP ─────────────────────────────────────────────────
class AqarApp extends ConsumerWidget {
  const AqarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(languageProvider);

    return MaterialApp.router(
      title: 'Aqar',
      debugShowCheckedModeBanner: false,

      // ── Locale & RTL support ──────────────────────────────
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // ── Global theme ──────────────────────────────────────
      theme: AqarTheme.light,
      darkTheme: AqarTheme.dark,
      themeMode: ThemeMode.dark, // default to dark; screens override as needed

      routerConfig: appRouter,
    );
  }
}
