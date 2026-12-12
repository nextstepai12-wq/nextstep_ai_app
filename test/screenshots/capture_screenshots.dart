import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nextstep_ai_app/features/student/ui/screens/student_main_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/university_home_screen.dart';

import 'screenshot_harness.dart';

Future<void> _seedInProgress() =>
    ScreenshotHarness.seedAssessment(answeredCount: 4, completed: false);

Future<void> _seedCompleted() =>
    ScreenshotHarness.seedAssessment(answeredCount: 6, completed: true);

/// Add a single [ScreenshotSpec] entry here to include a new screen in the
/// generated UI screenshot bundle.
final List<ScreenshotSpec> screenshotSpecs = <ScreenshotSpec>[
  ScreenshotSpec(
    name: 'student_home_4of6',
    builder: () => const StudentMainScreen(),
    beforePump: _seedInProgress,
    themes: const <ThemeMode>[ThemeMode.light, ThemeMode.dark],
  ),
  ScreenshotSpec(
    name: 'student_home_completed',
    builder: () => const StudentMainScreen(),
    beforePump: _seedCompleted,
    themes: const <ThemeMode>[ThemeMode.light, ThemeMode.dark],
  ),

  // University shell (5-tab glass nav + fixed Material icons & extendBody)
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
