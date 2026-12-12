import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_form.dart';

void main() {
  Widget host(Widget child, {TextScaler? textScaler}) {
    return MaterialApp(
      theme: AppTheme.light,
      builder: textScaler == null
          ? null
          : (context, app) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                child: app!,
              ),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  testWidgets('text field renders a visible label and inline validation',
      (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      host(
        Form(
          key: formKey,
          child: const AppTextField(
            label: 'البريد الإلكتروني',
            hint: 'user@example.com',
            validator: _required,
          ),
        ),
      ),
    );

    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('هذا الحقل مطلوب'), findsOneWidget);
  });

  testWidgets('dropdown exposes items and reports selection', (tester) async {
    String? selected = 'student';
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => AppDropdownField<String>(
            label: 'الدور',
            value: selected,
            items: const <DropdownMenuItem<String>>[
              DropdownMenuItem<String>(value: 'student', child: Text('طالب')),
              DropdownMenuItem<String>(value: 'admin', child: Text('إدارة')),
            ],
            onChanged: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );

    await tester.tap(find.text('طالب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إدارة').last);
    await tester.pumpAndSettle();

    expect(selected, 'admin');
  });

  testWidgets('switch tile toggles and announces its state', (tester) async {
    final semantics = tester.ensureSemantics();
    bool value = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => AppSwitchTile(
            title: 'الحساب نشط',
            subtitle: 'يمكن للمستخدم تسجيل الدخول',
            value: value,
            onChanged: (next) => setState(() => value = next),
          ),
        ),
      ),
    );

    expect(find.byType(Switch), findsOneWidget);
    await tester.tap(find.text('الحساب نشط'));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    semantics.dispose();
  });

  testWidgets('form section stays overflow-free at 320dp and large text',
      (tester) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      host(
        AppFormSection(
          title: 'بيانات الحساب',
          subtitle: 'حقول قصيرة وآمنة على الشاشات الصغيرة',
          icon: Icons.person_outline_rounded,
          children: <Widget>[
            AppTextField(
              label: 'الاسم الكامل',
              hint: 'أدخل اسمك',
              icon: Icons.person_outline_rounded,
            ),
            AppTextField(
              label: 'البريد الإلكتروني',
              hint: 'user@example.com',
              icon: Icons.mail_outline_rounded,
              ltr: true,
            ),
          ],
        ),
        textScaler: const TextScaler.linear(1.3),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

String? _required(String? value) {
  if (value == null || value.trim().isEmpty) return 'هذا الحقل مطلوب';
  return null;
}
