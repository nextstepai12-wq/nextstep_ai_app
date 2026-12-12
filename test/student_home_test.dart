import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/student_home_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/student_main_screen.dart';

void main() {
  late Directory hiveDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues(<String, String>{
      'user_name': 'أحمد العتيبي',
      'user_email': 'ahmad@nextstep.ai',
    });
    hiveDir = await Directory.systemTemp.createTemp('nextstep_student_home_');
    Hive.init(hiveDir.path);
    await Hive.openBox<dynamic>('assessment_cache');
  });

  tearDownAll(() async {
    await Hive.close();
    if (hiveDir.existsSync()) {
      await hiveDir.delete(recursive: true);
    }
  });

  Future<void> seedAssessment({
    required int answeredCount,
    required bool completed,
  }) async {
    final Box<dynamic> box = Hive.box<dynamic>('assessment_cache');
    await box.put(
      'answers',
      <String, int>{for (int i = 1; i <= answeredCount; i++) 'q$i': 4},
    );
    await box.put('completed', completed);
  }

  Widget wrapScreen(
    Widget child, {
    ThemeData? theme,
    double textScale = 1.0,
  }) {
    return MaterialApp(
      theme: theme ?? AppTheme.light,
      builder: (BuildContext context, Widget? inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: inner!,
        ),
      ),
      home: child,
    );
  }

  testWidgets('hides recommendations until assessment is complete',
      (WidgetTester tester) async {
    await tester.runAsync(() => seedAssessment(answeredCount: 4, completed: false));

    await tester.pumpWidget(wrapScreen(const StudentMainScreen()));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('مرحباً أحمد'), findsOneWidget);
    expect(find.text('4 من 6'), findsOneWidget);
    expect(find.text('تابع الخطوة 5'), findsOneWidget);
    expect(find.text('تظهر توصياتك بعد خطوتين'), findsOneWidget);
    expect(find.text('الملف الأكاديمي'), findsOneWidget);
    expect(find.text('اسأل المستشار'), findsOneWidget);
    expect(find.text('أقرب تخصص لك'), findsNothing);
    expect(find.text('توصيات أخرى'), findsNothing);
    expect(find.byTooltip('القائمة'), findsOneWidget);
    expect(find.byTooltip('الإشعارات'), findsOneWidget);
    // check
  });

  testWidgets('shows best match hero and other recommendations when completed',
      (WidgetTester tester) async {
    await tester.runAsync(() => seedAssessment(answeredCount: 6, completed: true));

    await tester.pumpWidget(wrapScreen(const StudentMainScreen()));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('اكتمل تقييمك'), findsOneWidget);
    expect(find.text('أقرب تخصص لك'), findsOneWidget);
    expect(find.text('98%'), findsOneWidget);
    expect(find.text('توصيات أخرى'), findsOneWidget);
    expect(find.text('بيانات تجريبية'), findsOneWidget);
    expect(find.text('كل التوصيات'), findsOneWidget);
    expect(find.text('تقييم الميول'), findsNothing);
    // check
  });

  testWidgets('scrolls cleanly on a small phone at large text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568) * 2.0;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(() => seedAssessment(answeredCount: 4, completed: false));

    await tester.pumpWidget(
      wrapScreen(const StudentMainScreen(), textScale: 1.3),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    final ScrollableState scrollable =
        tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();

    expect(find.text('اسأل المستشار'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders empty recommendations state in dark mode cleanly',
      (WidgetTester tester) async {
    await tester.runAsync(() => seedAssessment(answeredCount: 6, completed: true));

    await tester.pumpWidget(
      wrapScreen(
        const Scaffold(
          body: StudentHomeScreen(
            recommendationsOverride: <StudentMajorRecommendation>[],
          ),
        ),
        theme: AppTheme.dark,
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('لا توجد توصيات متاحة حالياً'), findsOneWidget);
    expect(find.text('لا توجد توصيات بعد'), findsOneWidget);
    // check
  });
}
