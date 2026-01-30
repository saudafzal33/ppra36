import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app/settings_controller.dart';
import 'app/theme.dart';
import 'data/hive_adapters.dart';
import 'state/bookmarks_store.dart';
import 'state/insights_store.dart';
import 'state/library_manager.dart';
import 'state/tools_store.dart';
import 'state/update_store.dart';
import 'ui/root_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(PPRARuleAdapter().typeId)) {
    Hive.registerAdapter(PPRARuleAdapter());
  }

  // Open frequently used boxes once at startup.
  // Keep these opens centralized so downstream stores can assume the boxes exist.
  await Hive.openBox('settings');
  await Hive.openBox('rules_cache');
  await Hive.openBox('update_center');
  await Hive.openBox('insights');

  final settings = SettingsController();
  await settings.load();

  runApp(PPRAApp(settings: settings));
}

class PPRAApp extends StatelessWidget {
  final SettingsController settings;
  const PPRAApp({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        // Initialize libraries and auto-load the last used library.
        ChangeNotifierProvider(create: (_) => LibraryManager(settings: settings)..init()),
        ChangeNotifierProvider(create: (_) => BookmarksStore()..load()),
        ChangeNotifierProvider(create: (_) => ToolsStore()..load()),
        ChangeNotifierProvider(create: (_) => UpdateStore()..load()),
        ChangeNotifierProvider(create: (_) => InsightsStore()..load()),
      ],
      child: Consumer<SettingsController>(
        builder: (context, s, _) {
          return MaterialApp(
            title: 'PPRA Navigator',
            theme: buildCorporateTheme(s, brightness: Brightness.light),
            darkTheme: buildCorporateTheme(s, brightness: Brightness.dark),
            themeMode: s.themeMode,
            debugShowCheckedModeBanner: false,
	            builder: (context, child) {
	              // 1) Apply global UI font scaling.
	              // 2) Force a sane default text style (prevents any weird inherited underline/color).
	              // 3) Keep global selection off (SelectableText handles selection better).
	              // 4) Overlay the brand footer on every route.
	              final themed = DefaultTextStyle.merge(
	                style: TextStyle(
	                  color: Theme.of(context).colorScheme.onSurface,
	                  decoration: TextDecoration.none,
	                ),
	                child: child ?? const SizedBox.shrink(),
	              );

	              final mq = MediaQuery.of(context);
	              final scaled = MediaQuery(
	                data: mq.copyWith(textScaler: TextScaler.linear(s.fontScale)),
	                child: themed,
	              );

	              return scaled;
},
            home: const RootShell(),
          );
        },
      ),
    );
  }
}
