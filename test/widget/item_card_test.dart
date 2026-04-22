import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';
import 'package:drop_to_knowledge/presentation/widgets/inbox/item_card.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('ItemCard', () {
    final urlItem = makeItem(
      id: 'url-1',
      type: ItemType.url,
      title: 'Flutter docs',
      url: 'https://docs.flutter.dev',
      tags: ['flutter'],
    );

    final noteItem = makeItem(
      id: 'note-1',
      type: ItemType.note,
      title: 'Shopping list',
      content: 'Milk, eggs, bread',
    );

    final syncedItem = makeItem(
      id: 'sync-1',
      type: ItemType.url,
      title: 'Synced item',
      isVaultSynced: true,
    );

    // ── Rendering ──────────────────────────────────────────────────────────

    testWidgets('renders item title', (tester) async {
      await pumpWidget(
        tester,
        ItemCard(
          item: urlItem,
          onTap: () {},
          onDelete: () {},
        ),
      );
      expect(find.text('Flutter docs'), findsOneWidget);
    });

    testWidgets('renders TypeBadge for the item type', (tester) async {
      await pumpWidget(
        tester,
        ItemCard(item: urlItem, onTap: () {}, onDelete: () {}),
      );
      expect(find.text('Link'), findsOneWidget);
    });

    testWidgets('renders domain as subtitle for URL items', (tester) async {
      await pumpWidget(
        tester,
        ItemCard(item: urlItem, onTap: () {}, onDelete: () {}),
      );
      expect(find.text('docs.flutter.dev'), findsOneWidget);
    });

    testWidgets('renders content preview as subtitle for note items',
        (tester) async {
      await pumpWidget(
        tester,
        ItemCard(item: noteItem, onTap: () {}, onDelete: () {}),
      );
      expect(find.text('Milk, eggs, bread'), findsOneWidget);
    });

    testWidgets('renders tags with # prefix', (tester) async {
      await pumpWidget(
        tester,
        ItemCard(item: urlItem, onTap: () {}, onDelete: () {}),
      );
      expect(find.text('#flutter'), findsOneWidget);
    });

    testWidgets('renders vault-synced indicator for synced items',
        (tester) async {
      await pumpWidget(
        tester,
        ItemCard(item: syncedItem, onTap: () {}, onDelete: () {}),
      );
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('does not render vault-synced indicator for unsynced items',
        (tester) async {
      await pumpWidget(
        tester,
        ItemCard(item: urlItem, onTap: () {}, onDelete: () {}),
      );
      expect(find.text('Saved'), findsNothing);
    });

    // ── Tap callback ───────────────────────────────────────────────────────

    testWidgets('calls onTap when card is tapped', (tester) async {
      var tapped = false;
      await pumpWidget(
        tester,
        ItemCard(
          item: urlItem,
          onTap: () => tapped = true,
          onDelete: () {},
        ),
      );
      await tester.tap(find.byType(ItemCard));
      expect(tapped, isTrue);
    });

    // ── Swipe to delete ────────────────────────────────────────────────────

    testWidgets('swiping end-to-start reveals red delete background',
        (tester) async {
      await pumpWidget(
        tester,
        ItemCard(item: urlItem, onTap: () {}, onDelete: () {}),
      );
      // Drag past the dismiss threshold.
      await tester.drag(find.byType(Dismissible), const Offset(-300, 0));
      await tester.pump();
      // The delete background text should be visible.
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('delete confirmation dialog appears on full swipe',
        (tester) async {
      await pumpWidget(
        tester,
        ItemCard(item: urlItem, onTap: () {}, onDelete: () {}),
      );
      await tester.fling(
          find.byType(Dismissible), const Offset(-500, 0), 800);
      await tester.pumpAndSettle();
      // Confirm dialog should appear.
      expect(find.text('Delete item?'), findsOneWidget);
    });

    testWidgets('cancelling delete dialog does not call onDelete',
        (tester) async {
      var deleted = false;
      await pumpWidget(
        tester,
        ItemCard(
            item: urlItem, onTap: () {}, onDelete: () => deleted = true),
      );
      await tester.fling(
          find.byType(Dismissible), const Offset(-500, 0), 800);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(deleted, isFalse);
    });
  });
}
