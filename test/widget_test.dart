import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:christone/shared/widgets/avatars/user_avatar.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';

void main() {
  testWidgets('StatusBadge displays label correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatusBadge(
            label: 'Active',
            status: BadgeStatus.accepted,
          ),
        ),
      ),
    );

    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets('UserAvatar displays initials when no image is provided', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: UserAvatar(name: 'John Doe'),
        ),
      ),
    );

    expect(find.text('JD'), findsOneWidget);
  });
}
