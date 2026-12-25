import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/ui/core/wide_screen.dart';
import 'package:watersort/data/services/hive_service.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_theme.dart';
import 'package:watersort/ui/core/web_app/web_app.dart';
import 'package:watersort/ui/core/web_fonts/web_fonts.dart';
import 'package:watersort/ui/providers.dart';
import 'package:watersort/ui/features/home/views/home_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  WebApp.init();
  final hiveService = HiveService();
  await Future.wait([hiveService.init(), WebFonts.load()]);

  runApp(
    ProviderScope(
      overrides: [
        hiveServiceProvider.overrideWithValue(hiveService),
      ],
      child: const WaterSortApp(),
    ),
  );
}

class WaterSortApp extends ConsumerWidget {
  const WaterSortApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = ref.watch(
      homeViewModelProvider.select((state) => state.localeCode),
    );

    return MaterialApp(
      locale: localeCode != null ? Locale(localeCode) : null,
      // On the web the title is that of web/index.html, for search engines.
      title: kIsWeb ? null : '',
      onGenerateTitle: kIsWeb ? null : (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.theme,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.systemOverlayStyle,
        // Fredoka reads small, so all text is scaled up a little.
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.textScalerOf(context).scale(10) / 10 * 1.15,
            ),
          ),
          child: Theme(
            data: WideScreen.theme(context, Theme.of(context)),
            child: child!,
          ),
        ),
      ),
      navigatorObservers: [homeRouteObserver],
      home: const HomeView(),
      debugShowCheckedModeBanner: false,
    );
  }
}
