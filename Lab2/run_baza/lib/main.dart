import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import 'router.dart';

import 'package:provider/provider.dart';

import 'data/repositories.dart';
import 'data/session_controller.dart';
import 'data/race_repository.dart';
import 'data/plan_repository.dart';
import 'data/offer_repository.dart';
import 'data/request_repository.dart';
import 'data/profile_repository.dart';
import 'data/runner_profile.dart';
import 'models/race_catalog.dart';
import 'models/plan_model.dart';
import 'models/transfer_models.dart';
import 'models/profile_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final session = SessionController();
  await session.restore();
  runApp(RunBazaApp(session: session));
}

// Shared typography, surfaces and motion for the entire app.
ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF536D36),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFFD6F26B) : const Color(0xFF334C35),
        onPrimary: dark ? const Color(0xFF17251F) : Colors.white,
        surface: dark ? const Color(0xFF121B18) : const Color(0xFFF6F5EF),
        onSurface: dark ? const Color(0xFFF4F6EC) : const Color(0xFF182920),
        onSurfaceVariant: dark
            ? const Color(0xFFA8B6AC)
            : const Color(0xFF66736A),
        surfaceContainerLow: dark ? const Color(0xFF1D2923) : Colors.white,
        surfaceContainer: dark
            ? const Color(0xFF24352B)
            : const Color(0xFFECEEE5),
        surfaceContainerHighest: dark
            ? const Color(0xFF334334)
            : const Color(0xFFE4EBCF),
        primaryContainer: dark
            ? const Color(0xFF364924)
            : const Color(0xFFE1EDBC),
        onPrimaryContainer: dark
            ? const Color(0xFFD6F26B)
            : const Color(0xFF334C35),
        tertiary: dark ? const Color(0xFFFFBA8F) : const Color(0xFF9B4F2F),
        tertiaryContainer: dark
            ? const Color(0xFF3D3028)
            : const Color(0xFFF5E7DC),
        onTertiaryContainer: dark
            ? const Color(0xFFFFD9BF)
            : const Color(0xFF6C3927),
        outlineVariant: dark
            ? const Color(0xFF394B40)
            : const Color(0xFFDDE3D8),
      );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  TextStyle type(
    double size,
    FontWeight weight, {
    double height = 1.15,
    double spacing = 0,
  }) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: spacing,
    color: scheme.onSurface,
  );
  final text = base.textTheme
      .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface)
      .copyWith(
        displaySmall: type(44, FontWeight.w800, spacing: -2, height: 1.04),
        headlineLarge: type(34, FontWeight.w800, spacing: -1.3),
        headlineMedium: type(27, FontWeight.w700, spacing: -.8),
        titleLarge: type(22, FontWeight.w700, spacing: -.6),
        titleMedium: type(16, FontWeight.w600),
        bodyLarge: type(16, FontWeight.w400, height: 1.5),
        bodyMedium: type(14, FontWeight.w400, height: 1.5),
        labelSmall: type(
          10,
          FontWeight.w700,
          spacing: 1.1,
        ).copyWith(color: scheme.onSurfaceVariant),
      );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleMedium,
      toolbarHeight: 64,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 54),
        shape: shape,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 54),
        shape: shape,
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: const StadiumBorder(),
      side: BorderSide.none,
      backgroundColor: scheme.surfaceContainerLow,
      selectedColor: scheme.primaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.fixed,
      shape: shape,
      backgroundColor: scheme.onSurface,
      contentTextStyle: TextStyle(color: scheme.surface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      errorMaxLines: 3,
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      contentPadding: const EdgeInsets.all(19),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
    ),
  );
}

class RunBazaApp extends StatefulWidget {
  final GoRouter? router;
  final SessionController? session;
  final Repositories? repositories;
  const RunBazaApp({super.key, this.router, this.session, this.repositories});
  @override
  State<RunBazaApp> createState() => _RunBazaAppState();
}

class _RunBazaAppState extends State<RunBazaApp> {
  late final SessionController _session = widget.session ?? SessionController();
  late final GoRouter _router =
      widget.router ?? createRouter(session: _session);
  late final Repositories _repositories =
      widget.repositories ?? Repositories.http(_session.api);
  @override
  void dispose() {
    if (widget.router == null) _router.dispose();
    if (widget.session == null) _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: _session,
    child: ListenableBuilder(
      listenable: _session,
      builder: (context, _) => RunBazaScope(
        key: ValueKey(_session.generation),
        repositories: _repositories,
        load: _session.signedIn,
        child: Builder(
          builder: (context) {
            final appearance = context
                .watch<ProfileModel>()
                .profile
                ?.appearance;
            return MaterialApp.router(
              title: 'RunBaza',
              themeAnimationDuration: const Duration(milliseconds: 320),
              themeAnimationCurve: Curves.easeOutCubic,
              debugShowCheckedModeBanner: false,
              theme: buildTheme(Brightness.light),
              darkTheme: buildTheme(Brightness.dark),
              themeMode: switch (appearance) {
                AppAppearance.light => ThemeMode.light,
                AppAppearance.dark => ThemeMode.dark,
                _ => ThemeMode.system,
              },
              routerConfig: _router,
            );
          },
        ),
      ),
    ),
  );
}

/// The source is selected here. Screens depend only on state models.
class RunBazaScope extends StatelessWidget {
  final Widget child;
  final Repositories repositories;
  final bool load;
  const RunBazaScope({
    super.key,
    required this.child,
    required this.repositories,
    this.load = true,
  });

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<RaceRepository>.value(value: repositories.races),
      Provider<PlanRepository>.value(value: repositories.plan),
      Provider<OfferRepository>.value(value: repositories.offers),
      Provider<RequestRepository>.value(value: repositories.requests),
      Provider<ProfileRepository>.value(value: repositories.profile),
      ChangeNotifierProvider(
        lazy: false,
        create: (_) {
          final m = RaceCatalog(repositories.races);
          if (load) m.load();
          return m;
        },
      ),
      ChangeNotifierProvider(
        lazy: false,
        create: (_) {
          final m = PlanModel(repositories.plan);
          if (load) m.load();
          return m;
        },
      ),
      ChangeNotifierProvider(
        lazy: false,
        create: (_) {
          final m = OfferModel(repositories.offers);
          if (load) m.load();
          return m;
        },
      ),
      ChangeNotifierProvider(
        lazy: false,
        create: (_) {
          final m = RequestModel(repositories.requests);
          if (load) m.load();
          return m;
        },
      ),
      ChangeNotifierProvider(
        lazy: false,
        create: (_) {
          final m = ProfileModel(repositories.profile);
          if (load) m.load();
          return m;
        },
      ),
    ],
    child: child,
  );
}
