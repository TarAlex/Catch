import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';
import 'package:drop_to_knowledge/presentation/widgets/common/type_badge.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('TypeBadge', () {
    testWidgets('renders the correct label for ItemType.url', (tester) async {
      await pumpWidget(tester, const TypeBadge(ItemType.url));
      expect(find.text('Link'), findsOneWidget);
    });

    testWidgets('renders the correct label for ItemType.note', (tester) async {
      await pumpWidget(tester, const TypeBadge(ItemType.note));
      expect(find.text('Note'), findsOneWidget);
    });

    testWidgets('renders the correct label for ItemType.image',
        (tester) async {
      await pumpWidget(tester, const TypeBadge(ItemType.image));
      expect(find.text('Image'), findsOneWidget);
    });

    testWidgets('renders the correct label for ItemType.document',
        (tester) async {
      await pumpWidget(tester, const TypeBadge(ItemType.document));
      expect(find.text('Document'), findsOneWidget);
    });

    testWidgets('renders the correct label for ItemType.audio', (tester) async {
      await pumpWidget(tester, const TypeBadge(ItemType.audio));
      expect(find.text('Audio'), findsOneWidget);
    });

    testWidgets('renders the correct label for ItemType.video', (tester) async {
      await pumpWidget(tester, const TypeBadge(ItemType.video));
      expect(find.text('Video'), findsOneWidget);
    });

    testWidgets('renders label for every ItemType without throwing',
        (tester) async {
      for (final type in ItemType.values) {
        await pumpWidget(tester, TypeBadge(type));
        expect(find.text(type.label), findsOneWidget,
            reason: '$type should render its label');
      }
    });

    testWidgets('compact mode renders smaller icon (10px)', (tester) async {
      await pumpWidget(
        tester,
        const TypeBadge(ItemType.url, compact: true),
      );
      // Find the Icon widget inside the badge.
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.size, 10.0);
    });

    testWidgets('normal mode renders 12px icon', (tester) async {
      await pumpWidget(tester, const TypeBadge(ItemType.url));
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.size, 12.0);
    });

    testWidgets('badge is a Row with exactly two children (icon + text)',
        (tester) async {
      await pumpWidget(tester, const TypeBadge(ItemType.note));
      final row = tester.widget<Row>(
        find.descendant(
          of: find.byType(TypeBadge),
          matching: find.byType(Row),
        ),
      );
      // Icon + SizedBox + Text = 3 children, but we check both visible widgets.
      expect(row.children.length, 3);
    });
  });
}
