import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_bottom_nav.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_add_user_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/assessment_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/major_detail_screen.dart';
import 'package:nextstep_ai_app/features/training_center/data/repos/training_center_repository.dart';
import 'package:nextstep_ai_app/features/training_center/logic/training_application_bloc/training_application_bloc.dart';
import 'package:nextstep_ai_app/features/training_center/ui/screens/training_application_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/widgets/university_bottom_nav.dart';

void main() {
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('nextstep_ds_test');
    Hive.init(dir.path);
    await Hive.openBox<dynamic>('training_cache');
  });

  tearDownAll(() async {
    await Hive.close();
  });

  const major = <String, dynamic>{
    'id': 1,
    'name': 'هندسة الحاسوب',
    'university': 'الجامعة الإسلامية',
    'match': 92,
    'duration': 4,
    'description': 'تخصص تجريبي',
  };

  testWidgets('major detail renders in dark mode without exceptions',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const MajorDetailScreen(majorData: major),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('هندسة الحاسوب'), findsOneWidget);
  });

  testWidgets('admin add user form renders in dark mode',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const AdminAddUserScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('إضافة مستخدم جديد'), findsWidgets);
  });

  testWidgets('training application notice renders in dark mode',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: BlocProvider<TrainingApplicationBloc>(
          create: (_) => TrainingApplicationBloc(
            repository: TrainingCenterRepository(
              cacheBox: Hive.box<dynamic>('training_cache'),
            ),
          ),
          child: const TrainingApplicationScreen(programId: 'p1'),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('التقديم غير متاح'), findsWidgets);
  });

  testWidgets('assessment question card scrolls at large text scale',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.3),
            ),
            child: child!,
          ),
          home: const AssessmentScreen(),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('التالي'), findsOneWidget);
  });

  testWidgets('bottom nav stays compact inside a Scaffold', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar: AppBottomNav(
            items: const <AppNavItem>[
              AppNavItem(icon: Icons.home_rounded, label: 'الرئيسية'),
              AppNavItem(icon: Icons.psychology_rounded, label: 'التقييم'),
              AppNavItem(icon: Icons.explore_rounded, label: 'التوصيات'),
              AppNavItem(icon: Icons.person_rounded, label: 'حسابي'),
            ],
            currentIndex: 0,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    final Size navSize = tester.getSize(find.byType(AppBottomNav));
    expect(navSize.height, lessThan(100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('university bottom nav exposes its selected tab to semantics',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: UniversityBottomNav(
            currentIndex: 3,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    final selectedItem = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics && widget.properties.label == 'الطلاب',
    );
    expect(selectedItem, findsOneWidget);
    final semantics = tester.getSemantics(selectedItem);
    expect(semantics.flagsCollection.isSelected, Tristate.isTrue);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });
}
