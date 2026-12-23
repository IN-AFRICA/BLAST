import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/auth/session.dart';
import 'core/brand/ouverture.dart';
import 'core/routing/router.dart';
import 'core/settings/langue.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/brand_colors.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [preferencesProvider.overrideWithValue(preferences)],
    // Un échec s’affiche tout de suite, avec un bouton pour réessayer.
    retry: (_, _) => null,
  );
  runApp(
    UncontrolledProviderScope(container: container, child: const BlastApp()),
  );
}

class BlastApp extends ConsumerWidget {
  const BlastApp({super.key, this.ouverture = true});

  /// Faux dans les tests, qui commencent sur l’application.
  final bool ouverture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      routerConfig: ref.watch(routerProvider),
      locale: ref.watch(langueProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resoudreLangue,
      builder: (context, page) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: BrandColors.blanc,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: ouverture
            ? Ouverture(
                // Sur le web, recharger la page ne rejoue pas la scène.
                animee: !kIsWeb,
                prete: !ref.watch(restaurationProvider).isLoading,
                child: page!,
              )
            : page!,
      ),
    );
  }
}
