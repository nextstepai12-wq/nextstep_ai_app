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
    this.settle = true,
    this.pumpDuration = const Duration(milliseconds: 600),
    this.settleDelay = const Duration(milliseconds: 50),
  });

  final String name;
  final Widget Function() builder;
  final Future<void> Function()? beforePump;
  final Future<void> Function(WidgetTester tester)? beforeCapture;
  final List<ThemeMode> themes;

  /// Set to false for screens with repeating/ambient animations (e.g. pulse
  /// dots or continuous controllers) where [WidgetTester.pumpAndSettle] would
  /// time out.
  final bool settle;

  /// Total virtual time to pump when [settle] is false.
  final Duration pumpDuration;

  /// Real async wait after pumping so Hive/SharedPreferences futures resolve.
  final Duration settleDelay;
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
    await assessmentBox.put('questions', <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'question_text':
            'إلى أي مدى تجد نفسك مستمتعاً عند تفكيك المشكلات المعقدة وتصميم خطوات خوارزمية لحلها؟',
        'dimension': 'programming',
      },
      <String, dynamic>{
        'id': 2,
        'question_text':
            'كم تستمتع بحل المعادلات الرياضية واستكشاف الأنماط الكمية والمنطقية؟',
        'dimension': 'math',
      },
      <String, dynamic>{
        'id': 3,
        'question_text':
            'ما مدى راحتك في التواصل مع الآخرين وتقديم الأفكار والإقناع في بيئة عمل مشتركة؟',
        'dimension': 'communication',
      },
      <String, dynamic>{
        'id': 4,
        'question_text':
            'إلى أي مدى تشعر بالفضول لاكتشاف معلومات جديدة والتحقق منها بشكل علمي منهجي؟',
        'dimension': 'research',
      },
      <String, dynamic>{
        'id': 5,
        'question_text':
            'كم تستمتع بتطبيق المعرفة عملياً وحل المشكلات الواقعية بيديك؟',
        'dimension': 'practical',
      },
      <String, dynamic>{
        'id': 6,
        'question_text':
            'ما مدى ميلك لتنظيم المهام وقيادة الفرق واتخاذ القرارات الاستراتيجية؟',
        'dimension': 'management',
      },
    ]);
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

    final Box<dynamic> usersBox = await Hive.openBox<dynamic>('users_cache');
    await usersBox.put('users', <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'u-1',
        'name': 'أحمد العتيبي',
        'email': 'ahmad@nextstep.ai',
        'role': 'student',
        'email_confirmed': true,
        'created_at': '2026-11-28T10:00:00Z',
      },
      <String, dynamic>{
        'id': 'u-2',
        'name': 'سارة الحربي',
        'email': 'sara@nextstep.ai',
        'role': 'student',
        'email_confirmed': true,
        'created_at': '2026-12-01T14:30:00Z',
      },
      <String, dynamic>{
        'id': 'u-3',
        'name': 'جامعة الملك سعود',
        'email': 'admissions@ksu.edu.sa',
        'role': 'university',
        'email_confirmed': true,
        'created_at': '2026-12-04T09:15:00Z',
      },
      <String, dynamic>{
        'id': 'u-4',
        'name': 'خالد المنصور',
        'email': 'khalid@nextstep.ai',
        'role': 'admin',
        'email_confirmed': false,
        'created_at': '2026-12-10T16:45:00Z',
      },
    ]);

    final Box<dynamic> universitiesBox =
        await Hive.openBox<dynamic>('universities_cache');
    await universitiesBox.put('universities', <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'uni-1',
        'name': 'جامعة الملك سعود',
        'location': 'الرياض، المملكة العربية السعودية',
        'email': 'info@ksu.edu.sa',
        'phone': '+966114670000',
        'website_url': 'https://ksu.edu.sa',
        'status': 'active',
        'students_count': 4200,
        'programs_count': 18,
      },
      <String, dynamic>{
        'id': 'uni-2',
        'name': 'جامعة الملك عبدالعزيز',
        'location': 'جدة، المملكة العربية السعودية',
        'email': 'info@kau.edu.sa',
        'phone': '+966126400000',
        'website_url': 'https://kau.edu.sa',
        'status': 'active',
        'students_count': 3650,
        'programs_count': 14,
      },
      <String, dynamic>{
        'id': 'uni-3',
        'name': 'جامعة العلوم والتكنولوجيا',
        'location': 'الدمام، المملكة العربية السعودية',
        'email': 'contact@ust.edu.sa',
        'phone': '+966138000000',
        'website_url': 'https://ust.edu.sa',
        'status': 'pending',
        'students_count': 1250,
        'programs_count': 8,
      },
    ]);

    final Box<dynamic> notificationsBox =
        await Hive.openBox<dynamic>('notifications_cache');
    await notificationsBox.put('notifications', <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'n-1',
        'title': 'طلب اعتماد جامعة جديدة',
        'message': 'تقدمت جامعة العلوم والتكنولوجيا بطلب اعتماد الحساب.',
        'status': 'غير مقروء',
        'target': 'الإدارة',
        'created_at': '2026-12-12T10:30:00Z',
      },
      <String, dynamic>{
        'id': 'n-2',
        'title': 'تحديث نموذج التوصيات الذكي',
        'message': 'تم نشر النسخة المحدثة من خوارزمية مطابقة الميول بنجاح.',
        'status': 'مقروء',
        'target': 'الجميع',
        'created_at': '2026-12-11T18:00:00Z',
      },
    ]);

    final Box<dynamic> adminProfileBox =
        await Hive.openBox<dynamic>('admin_profile_cache');
    await adminProfileBox.put('profile', <String, dynamic>{
      'name': 'أحمد العتيبي',
      'email': 'ahmad@nextstep.ai',
      'phone': '+966 55 123 4567',
      'created_at': '2026-01-15',
    });

    final Box<dynamic> programsBox =
        await Hive.openBox<dynamic>('programs_cache');
    await programsBox.put('programs', <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'prog-1',
        'university_id': 'uni-1',
        'name': 'هندسة الذكاء الاصطناعي',
        'type': 'بكالوريوس',
        'duration': 4,
        'description': 'برنامج متكامل في تعلم الآلة والأنظمة الذكية.',
        'is_active': true,
      },
      <String, dynamic>{
        'id': 'prog-2',
        'university_id': 'uni-2',
        'name': 'الأمن السيبراني والشبكات',
        'type': 'بكالوريوس',
        'duration': 4,
        'description': 'تأهيل متخصصين في حماية الأنظمة والشبكات.',
        'is_active': true,
      },
      <String, dynamic>{
        'id': 'prog-3',
        'university_id': 'uni-3',
        'name': 'علم البيانات وتحليل النظم',
        'type': 'ماجستير',
        'duration': 2,
        'description': 'تحليل البيانات الضخمة وبناء النماذج التنبؤية.',
        'is_active': true,
      },
    ]);

    final Box<dynamic> llmBox =
        await Hive.openBox<dynamic>('llm_usage_cache');
    await llmBox.put('usage', <String, dynamic>{
      'total_calls': 12480,
      'estimated_cost': 48.75,
      'calls_today': 420,
      'calls_this_month': 9850,
      'daily_limit': 1000,
      'monthly_limit': 30000,
      'chart_data': <Map<String, dynamic>>[
        <String, dynamic>{'label': 'السبت', 'calls': 310},
        <String, dynamic>{'label': 'الأحد', 'calls': 420},
        <String, dynamic>{'label': 'الإثنين', 'calls': 390},
        <String, dynamic>{'label': 'الثلاثاء', 'calls': 510},
        <String, dynamic>{'label': 'الأربعاء', 'calls': 460},
      ],
      'recent_queries': <Map<String, dynamic>>[
        <String, dynamic>{
          'user': 'أحمد العتيبي',
          'query': 'ما أفضل تخصصات الذكاء الاصطناعي في السعودية؟',
          'tokens': 640,
          'cost': 0.004,
          'timestamp': '2026-12-12 11:30',
        },
        <String, dynamic>{
          'user': 'سارة الحربي',
          'query': 'مقارنة بين هندسة البرمجيات وعلوم الحاسب',
          'tokens': 520,
          'cost': 0.003,
          'timestamp': '2026-12-12 10:15',
        },
      ],
    });

    await Hive.openBox<dynamic>('pending_sync');
    await _loadFonts();
  }

  static Future<void> tearDownAll() async {
    try {
      await Hive.close().timeout(const Duration(seconds: 3));
    } catch (_) {}
    final Directory? dir = _hiveTempDir;
    _hiveTempDir = null;
    if (dir != null && dir.existsSync()) {
      try {
        await dir.delete(recursive: true);
      } catch (_) {}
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
        await Future<void>.delayed(spec.settleDelay);
      });

      if (spec.settle) {
        await tester.pumpAndSettle(const Duration(milliseconds: 100));
      } else {
        const int steps = 8;
        final Duration stepDuration = Duration(
          milliseconds:
              (spec.pumpDuration.inMilliseconds / steps).round().clamp(16, 250),
        );
        for (int i = 0; i < steps; i++) {
          await tester.pump(stepDuration);
        }
      }

      if (spec.beforeCapture != null) {
        await spec.beforeCapture!(tester);
        if (spec.settle) {
          await tester.pumpAndSettle(const Duration(milliseconds: 100));
        } else {
          await tester.pump(const Duration(milliseconds: 250));
        }
      }

      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${spec.name}_$themeName.png'),
      );
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      debugDisableShadows = previousDisableShadows;
    }
  }
}
