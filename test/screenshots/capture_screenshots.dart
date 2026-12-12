import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nextstep_ai_app/features/student/ui/screens/student_home_calm_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/student_home_glass_screen.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/student_main_screen.dart';
import 'package:nextstep_ai_app/features/university/ui/screens/university_home_screen.dart';

import 'screenshot_harness.dart';

Future<void> _scrollToBottom(WidgetTester tester) async {
  final ScrollableState scrollable =
      tester.state<ScrollableState>(find.byType(Scrollable).first);
  scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
}

Future<void> _seedInProgress() =>
    ScreenshotHarness.seedAssessment(answeredCount: 4, completed: false);

Future<void> _seedCompleted() =>
    ScreenshotHarness.seedAssessment(answeredCount: 6, completed: true);

/// Add a single [ScreenshotSpec] entry here to include a new screen in the
/// generated UI screenshot bundle.
final List<ScreenshotSpec> screenshotSpecs = <ScreenshotSpec>[
  // Variant A (Calm) — 4/6 and completed, top and bottom, light theme
  ScreenshotSpec(
    name: 'variant_a_calm_4of6_top',
    builder: () => const StudentMainScreen(
      homeOverride: StudentHomeCalmScreen(),
    ),
    beforePump: _seedInProgress,
    themes: const <ThemeMode>[ThemeMode.light],
  ),
  ScreenshotSpec(
    name: 'variant_a_calm_4of6_bottom',
    builder: () => const StudentMainScreen(
      homeOverride: StudentHomeCalmScreen(),
    ),
    beforePump: _seedInProgress,
    beforeCapture: _scrollToBottom,
    themes: const <ThemeMode>[ThemeMode.light],
  ),
  ScreenshotSpec(
    name: 'variant_a_calm_completed_top',
    builder: () => const StudentMainScreen(
      homeOverride: StudentHomeCalmScreen(),
    ),
    beforePump: _seedCompleted,
    themes: const <ThemeMode>[ThemeMode.light],
  ),
  ScreenshotSpec(
    name: 'variant_a_calm_completed_bottom',
    builder: () => const StudentMainScreen(
      homeOverride: StudentHomeCalmScreen(),
    ),
    beforePump: _seedCompleted,
    beforeCapture: _scrollToBottom,
    themes: const <ThemeMode>[ThemeMode.light],
  ),

  // Variant B (Glass) — 4/6 and completed, top and bottom, light theme
  ScreenshotSpec(
    name: 'variant_b_glass_4of6_top',
    builder: () => const StudentMainScreen(
      homeOverride: StudentHomeGlassScreen(),
    ),
    beforePump: _seedInProgress,
    themes: const <ThemeMode>[ThemeMode.light],
  ),
  ScreenshotSpec(
    name: 'variant_b_glass_4of6_bottom',
    builder: () => const StudentMainScreen(
      homeOverride: StudentHomeGlassScreen(),
    ),
    beforePump: _seedInProgress,
    beforeCapture: _scrollToBottom,
    themes: const <ThemeMode>[ThemeMode.light],
  ),
  ScreenshotSpec(
    name: 'variant_b_glass_completed_top',
    builder: () => const StudentMainScreen(
      homeOverride: StudentHomeGlassScreen(),
    ),
    beforePump: _seedCompleted,
    themes: const <ThemeMode>[ThemeMode.light],
  ),
  ScreenshotSpec(
    name: 'variant_b_glass_completed_bottom',
    builder: () => const StudentMainScreen(
      homeOverride: StudentHomeGlassScreen(),
    ),
    beforePump: _seedCompleted,
    beforeCapture: _scrollToBottom,
    themes: const <ThemeMode>[ThemeMode.light],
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
