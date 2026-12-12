import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/features/admin/ui/widgets/admin_widgets.dart';

Widget _host(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.4),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: child,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('admin stat card renders label, value and helper at large text',
      (tester) async {
    await tester.pumpWidget(
      _host(
        const AdminStatCard(
          label: 'المستخدمون',
          value: '1,250',
          icon: Icons.group_rounded,
          helper: '980 موثّق • 270 غير موثّق',
        ),
      ),
    );

    expect(find.text('المستخدمون'), findsOneWidget);
    expect(find.text('1,250'), findsOneWidget);
    expect(find.text('980 موثّق • 270 غير موثّق'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin list item card exposes title, badges and invokes tap',
      (tester) async {
    int taps = 0;
    await tester.pumpWidget(
      _host(
        AdminListItemCard(
          title: 'جامعة الأزهر',
          subtitle: 'غزة، فلسطين',
          icon: Icons.account_balance_rounded,
          tone: AppTheme.light.colorScheme.primary,
          soft: AppTheme.light.colorScheme.primaryContainer,
          description: 'جامعة شريكة ضمن منصة الإرشاد الأكاديمي.',
          badges: const <Widget>[
            AppBadge(label: 'نشط', tone: AppBadgeTone.success, dense: true),
            AppBadge(label: '12 تخصص', tone: AppBadgeTone.info, dense: true),
          ],
          meta: const <Widget>[
            AdminMetaText(
              icon: Icons.mail_outline_rounded,
              label: 'info@azhar.edu',
            ),
          ],
          onTap: () => taps++,
        ),
      ),
    );

    expect(find.text('جامعة الأزهر'), findsOneWidget);
    expect(find.text('غزة، فلسطين'), findsOneWidget);
    expect(find.text('نشط'), findsOneWidget);
    expect(find.text('12 تخصص'), findsOneWidget);

    await tester.tap(find.text('جامعة الأزهر'));
    await tester.pump();
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin filter chips keep the selected chip visible',
      (tester) async {
    String selected = 'الكل';
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AdminFilterChips(
              options: const <String>['الكل', 'نشط', 'قيد الانتظار', 'محظور'],
              selected: selected,
              onSelected: (String value) => setState(() => selected = value),
              scrollable: false,
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('قيد الانتظار'));
    await tester.pumpAndSettle();

    final ChoiceChip chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'قيد الانتظار'),
    );
    expect(chip.selected, isTrue);
    expect(selected, 'قيد الانتظار');
    expect(tester.takeException(), isNull);
  });

  testWidgets('sliver page header fits large text on a narrow phone',
      (tester) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.4),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: CustomScrollView(
                slivers: <Widget>[
                  AppSliverPageHeader(
                    title: 'إدارة الجامعات',
                    subtitle: 'مراجعة الجامعات وحالة الاعتماد',
                    actions: <Widget>[
                      IconButton(
                        tooltip: 'إضافة',
                        onPressed: () {},
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                    expandedHeight: 132,
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('إدارة الجامعات'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
