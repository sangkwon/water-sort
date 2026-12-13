import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/data/services/hive_service.dart';
import 'package:watersort/data/services/telemetry_service.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/theme/app_theme.dart';
import 'package:watersort/ui/providers.dart';
import 'package:watersort/ui/features/home/views/home_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TelemetryService.init();

  final hiveService = HiveService();
  await hiveService.init();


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
    // Rebuild the MaterialApp theme when the theme pack changes.
    ref.watch(homeViewModelProvider.select((state) => state.activeTheme));

    return MaterialApp(
      locale: localeCode != null ? Locale(localeCode) : null,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness:
              AppColors.isLight ? Brightness.dark : Brightness.light,
          statusBarBrightness:
              AppColors.isLight ? Brightness.light : Brightness.dark,
        ),
        // Fredoka reads smaller than the tall BebasNeue caps at the same
        // size, so the cafe theme scales all text up a little.
        child: AppColors.isLight
            ? MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(
                    MediaQuery.textScalerOf(context).scale(10) / 10 * 1.15,
                  ),
                ),
                child: child!,
              )
            : child!,
      ),
      home: const HomeView(),
      debugShowCheckedModeBanner: false,
    );
  }
}
