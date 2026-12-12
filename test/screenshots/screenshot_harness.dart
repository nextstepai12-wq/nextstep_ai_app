import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/student_main_screen.dart';

/// Declarative spec for a UI screenshot capture.
///
/// Adding a new screen requires only adding one [ScreenshotSpec] entry to the
/// list in `capture_screenshots.dart`.
class ScreenshotSpec {
  const ScreenshotSpec({
    required this.name,
    required this.builder,
    this.beforePump,
    this.beforeCapture,
    this.themes = const <ThemeMode>[ThemeMode.light, ThemeMode.dark],
  });

  final String name;
  final Widget Function() builder;
  final Future<void> Function()? beforePump;
  final Future<void> Function(WidgetTester tester)? beforeCapture;
  final List<ThemeMode> themes;
}

class ScreenshotHarness {
  ScreenshotHarness._();

  static const Size phoneLogicalSize = Size(390, 844);
  static const double devicePixelRatio = 3.0;

  static Directory? _hiveTempDir;
  static bool _fontsLoaded = false;

  static Future<void> setUpAll() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{
      'access_token': 'screenshot-mock-token',
      'user_id': 'student-001',
      'user_role': 'student',
      'user_name': 'أحمد العتيبي',
      'user_email': 'ahmad@nextstep.ai',
    });

    _hiveTempDir = await Directory.systemTemp.createTemp('nextstep_shots_');
    Hive.init(_hiveTempDir!.path);

    final Box<dynamic> assessmentBox =
        await Hive.openBox<dynamic>('assessment_cache');
    await assessmentBox.put('answers', <String, int>{
      'q1': 4,
      'q2': 5,
      'q3': 4,
      'q4': 5,
    });
    await assessmentBox.put('completed', false);

    final Box<dynamic> settingsBox =
        await Hive.openBox<dynamic>('settings_cache');
    await settingsBox.put('settings', <String, dynamic>{'themeMode': 'light'});

    await Hive.openBox<dynamic>('training_cache');

    await _loadFonts();
  }

  static Future<void> tearDownAll() async {
    await Hive.close();
    final Directory? dir = _hiveTempDir;
    _hiveTempDir = null;
    if (dir != null && dir.existsSync()) {
      await dir.delete(recursive: true);
    }
  }

  static Future<void> _loadFonts() async {
    if (_fontsLoaded) return;

    const List<String> cairoAssets = <String>[
      'assets/fonts/Cairo-Regular.ttf',
      'assets/fonts/Cairo-Medium.ttf',
      'assets/fonts/Cairo-SemiBold.ttf',
      'assets/fonts/Cairo-Bold.ttf',
      'assets/fonts/Cairo-ExtraBold.ttf',
    ];

    final FontLoader cairoLoader = FontLoader('Cairo');
    for (final String path in cairoAssets) {
      final File file = File(path);
      if (!file.existsSync()) {
        throw StateError('Missing bundled Cairo font file: $path');
      }
      final Uint8List bytes = await file.readAsBytes();
      cairoLoader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    }
    await cairoLoader.load();

    final File materialIconsFile = _locateMaterialIconsFont();
    final Uint8List iconBytes = await materialIconsFile.readAsBytes();
    final FontLoader materialLoader = FontLoader('MaterialIcons')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(iconBytes)));
    await materialLoader.load();

    _fontsLoaded = true;
  }

  static File _locateMaterialIconsFont() {
    const String relativeFontPath =
        'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';

    final String? envRoot = Platform.environment['FLUTTER_ROOT'];
    if (envRoot != null && envRoot.isNotEmpty) {
      final File candidate = File('$envRoot/$relativeFontPath');
      if (candidate.existsSync()) return candidate;
    }

    Directory dir = File(Platform.resolvedExecutable).parent;
    for (int i = 0; i < 10; i++) {
      final File candidate = File('${dir.path}/$relativeFontPath');
      if (candidate.existsSync()) return candidate;
      final Directory parent = dir.parent;
      if (parent.path == dir.path) break;
      dir = parent;
    }

    final File packageConfig = File('.dart_tool/package_config.json');
    if (packageConfig.existsSync()) {
      final String raw = packageConfig.readAsStringSync();
      final RegExpMatch? match =
          RegExp(r'"flutterRoot"\s*:\s*"file://([^"]+)"').firstMatch(raw);
      if (match != null) {
        final String rootPath = Uri.decodeFull(match.group(1)!);
        final File candidate = File('$rootPath/$relativeFontPath');
        if (candidate.existsSync()) return candidate;
      }
    }

    throw StateError(
      'Unable to locate MaterialIcons-Regular.otf in Flutter SDK.',
    );
  }

  static void registerSpecs(List<ScreenshotSpec> specs) {
    for (final ScreenshotSpec spec in specs) {
      for (final ThemeMode mode in spec.themes) {
        final String themeName = mode == ThemeMode.dark ? 'dark' : 'light';
        testWidgets(
          'capture ${spec.name} ($themeName)',
          (WidgetTester tester) async {
            await _capture(tester, spec, mode, themeName);
          },
        );
      }
    }
  }

  static Future<void> seedAssessment({
    required int answeredCount,
    required bool completed,
  }) async {
    final Box<dynamic> assessmentBox = Hive.box<dynamic>('assessment_cache');
    final Map<String, int> answers = <String, int>{
      for (int i = 1; i <= answeredCount; i++) 'q$i': 4 + (i % 2),
    };
    await assessmentBox.put('answers', answers);
    await assessmentBox.put('completed', completed);
  }

  static Future<void> _capture(
    WidgetTester tester,
    ScreenshotSpec spec,
    ThemeMode themeMode,
    String themeName,
  ) async {
    StudentMainScreen.tabNotifier.value = 0;

    if (spec.beforePump != null) {
      await tester.runAsync(spec.beforePump!);
    }

    tester.view.physicalSize = phoneLogicalSize * devicePixelRatio;
    tester.view.devicePixelRatio = devicePixelRatio;
    addTearDown(tester.view.reset);

    final bool previousDisableShadows = debugDisableShadows;
    debugDisableShadows = false;
    try {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (BuildContext context, Widget? _) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              locale: const Locale('ar', 'SA'),
              supportedLocales: const <Locale>[Locale('ar', 'SA')],
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                GlobalMaterialLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              builder: (BuildContext context, Widget? child) {
                return Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                );
              },
              home: spec.builder(),
            );
          },
        ),
      );

      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      if (spec.beforeCapture != null) {
        await spec.beforeCapture!(tester);
        await tester.pumpAndSettle(const Duration(milliseconds: 100));
      }

      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${spec.name}_$themeName.png'),
      );
    } finally {
      debugDisableShadows = previousDisableShadows;
    }
  }
}
