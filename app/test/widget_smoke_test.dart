import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/core/theme/app_theme.dart';
import 'package:golpo_ai/shared/widgets/big_action_tile.dart';
import 'package:golpo_ai/shared/widgets/status_chip.dart';

void main() {
  testWidgets('dashboard tile renders Bangla label and is tappable', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('bn'),
      home: Scaffold(
        body: SizedBox(
          width: 200,
          child: BigActionTile(
            icon: Icons.auto_stories_rounded,
            label: 'নতুন গল্প তৈরি করুন',
            color: AppTheme.seed,
            onTap: () => taps++,
          ),
        ),
      ),
    ));
    expect(find.text('নতুন গল্প তৈরি করুন'), findsOneWidget);
    await tester.tap(find.byType(BigActionTile));
    expect(taps, 1);
    // Large touch target for older users.
    expect(tester.getSize(find.byType(BigActionTile)).height, greaterThanOrEqualTo(120));
  });

  testWidgets('status chip shows localized status', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      home: Scaffold(body: StatusChip(status: 'completed')),
    ));
    expect(find.text('Video ready'), findsOneWidget);
  });
}
