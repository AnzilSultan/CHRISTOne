import 'package:christone/config/theme/app_theme.dart';
import 'package:christone/shared/widgets/avatars/user_avatar.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shared widgets read the app's `ChristOneColors` theme extension, so tests
/// must render them under the real app theme rather than a bare MaterialApp.
Widget _themed(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('StatusBadge displays label correctly', (WidgetTester tester) async {
    await tester.pumpWidget(_themed(
      const StatusBadge(label: 'Active', status: BadgeStatus.accepted),
    ));

    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets('UserAvatar displays initials when no image is provided', (WidgetTester tester) async {
    await tester.pumpWidget(_themed(const UserAvatar(name: 'John Doe')));

    expect(find.text('JD'), findsOneWidget);
  });
}
