import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nextstep_ai_app/features/student/ui/screens/student_main_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/university_home_screen.dart';

import 'screenshot_harness.dart';

/// Add a single [ScreenshotSpec] entry here to include a new screen in the
/// generated UI screenshot bundle.
final List<ScreenshotSpec> screenshotSpecs = <ScreenshotSpec>[
  ScreenshotSpec(
    name: 'student_home_top',
    builder: () => const StudentMainScreen(),
  ),
  ScreenshotSpec(
    name: 'student_home_bottom',
    builder: () => const StudentMainScreen(),
    beforeCapture: (WidgetTester tester) async {
      final ScrollableState scrollable =
          tester.state<ScrollableState>(find.byType(Scrollable).first);
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    },
  ),
  ScreenshotSpec(
    name: 'university_home',
    builder: () => const UniversityHomeScreen(),
  ),
];

void main() {
  setUpAll(ScreenshotHarness.setUpAll);
  tearDownAll(ScreenshotHarness.tearDownAll);

  ScreenshotHarness.registerSpecs(screenshotSpecs);
}
