import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/ui/widgets/resizable_panel.dart';

void main() {
  testWidgets('instructions fade at the bottom while more can scroll', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FccTheme.theme,
        home: Scaffold(
          body: ResizablePanel(
            title: 'Instructions',
            summaryHtml: '<p>Instructions</p>',
            maxHeight: 600,
            child: ListView(
              children: [for (var i = 0; i < 30; i++) Text('Line $i')],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    double fade() => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: find.byType(IgnorePointer).last,
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(fade(), 1);
    await tester.drag(find.text('Line 3'), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(fade(), 0);
  });
}
