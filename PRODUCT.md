# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

- **Primary (current redesign focus):** Arabic-speaking high school and university students choosing an academic major and career path on mobile devices (RTL Arabic, one-handed phone use).
- **Secondary roles in the same app:** Universities managing programs/faculties/analytics, training centers managing courses/instructors/applications, and platform administrators.

## Product Purpose

NextStep AI helps students discover the academic majors and learning paths that best match their aptitudes and interests through a short 6-question assessment, personalized major recommendations with match percentages, and an interactive AI academic advisor chat. Success on the student home screen means a student immediately sees where they are in the assessment, can continue it or view recommendations without distraction, and can ask the advisor a question in one tap.

## Positioning

Combines an Arabic-first guided aptitude assessment, structured university major recommendations, and an on-demand AI academic advisor inside one RTL mobile platform spanning students, universities, and training centers.

## Operating Context

- Primary usage is on mobile phones (portrait 390×844 reference viewport) in Arabic (`ar_SA`, `TextDirection.rtl`), adapting across iOS and Android via Flutter.
- Students frequently return mid-assessment (e.g., 4 of 6 questions answered) and resume where they left off via local Hive persistence.
- Sample data is currently displayed for major recommendations and must remain clearly labeled with `SampleDataBadge` whenever sample data is rendered.

## Capabilities and Constraints

- **Framework:** Flutter (`go_router`, `flutter_bloc` + `get_it` in training center, local `StatefulWidget` + Hive / `FlutterSecureStorage` / `SharedPreferences` across student/university/admin).
- **Typography:** Bundled local static `Cairo` TTF weights (400–800) with OFL license; no runtime font fetching.
- **No new dependencies** and **no changes to logic, data models, or routing** during UI redesign phases.
- **Iconography:** Material Icons only; never use Unicode emoji or missing-glyph symbols as UI icons.
- **Accessibility & RTL:** Strict directional layouts (`EdgeInsetsDirectional`, `PositionedDirectional`, `AlignmentDirectional`), mirrored RTL arrows/chevrons, minimum 48×48 px touch targets.

## Brand Commitments

- **Name:** NextStep AI
- **Voice:** Calm, clear, direct Arabic academic guidance—never cluttered, promotional, or visually noisy.
- **Binding visual constraints from brief:** One primary brand color (`#1E3A8A`), teal (`#0F766E`) reserved strictly for progress and success states, type scale `28 / 20 / 16 / 13`, spacing scale `4 / 8 / 12 / 16 / 24 / 32`.

## Evidence on Hand

- Live Flutter app screens in `lib/features/` (Auth, Student, University, Admin, Training Center).
- Bundled local Cairo static fonts in `assets/fonts/`.
- Automated golden screenshot suite in `test/screenshots/` and GitHub Actions workflow `.github/workflows/ui-screenshots.yml`.
- **Absences not to fabricate:** Live backend recommendation scoring and real university directory data are not yet connected on student home (sample recommendations must keep `SampleDataBadge`).

## Product Principles

1. **One hero job per screen:** The student home screen exists to move the student through the assessment into recommendations; nothing should compete with that focus.
2. **Progressive disclosure over premature noise:** Do not show placeholder stats or fake recommendation cards before the assessment is complete.
3. **Calm restraint over decoration:** Every element earns its space through function; avoid decorative badges, floating duplicate CTAs, and boxed grids.
4. **Native RTL and mobile ergonomics first:** Directional affordances, untruncated Arabic copy, and ≥48 px touch targets are non-negotiable.

## Accessibility & Inclusion

- Minimum 48×48 px touch targets on all interactive controls.
- WCAG AA contrast (≥4.5:1 body text, ≥3:1 large text).
- Respect system `disableAnimations` / reduced motion and `TextScaler` without overflow or truncation.
- Full RTL (`ar_SA`) layout and mirrored directional icons.
