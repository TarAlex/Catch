import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/application/providers/core_providers.dart';
import 'package:drop_to_knowledge/application/providers/inbox_providers.dart';
import 'package:drop_to_knowledge/core/theme/app_theme.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';
import 'package:drop_to_knowledge/presentation/widgets/inbox/filter_bar.dart';
import '../helpers/test_helpers.dart';

// Helper: pump FilterBar with a fake inbox repo so providers resolve.
Future<ProviderContainer> pumpFilterBar(WidgetTester tester) async {
  final repo = FakeInboxRepository(testItems);
  final container = ProviderContainer(
    overrides: [inboxRepositoryProvider.overrideWithValue(repo)],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(body: FilterBar()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  group('FilterBar', () {
    testWidgets('renders "All" chip by default', (tester) async {
      await pumpFilterBar(tester);
      expect(find.text('All'), findsOneWidget);
    });

    testWidgets('renders a chip for every ItemType', (tester) async {
      await pumpFilterBar(tester);
      for (final type in ItemType.values) {
        expect(find.text(type.label), findsOneWidget,
            reason: '${type.label} chip should be present');
      }
    });

    testWidgets('tapping a type chip updates typeFilterProvider', (tester) async {
      final container = await pumpFilterBar(tester);
      await tester.tap(find.text('Link'));
      await tester.pumpAndSettle();
      expect(container.read(typeFilterProvider), ItemType.url);
    });

    testWidgets('tapping "All" resets typeFilterProvider to null', (tester) async {
      final container = await pumpFilterBar(tester);
      // First select a type.
      await tester.tap(find.text('Link'));
      await tester.pumpAndSettle();
      // Then tap All.
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(container.read(typeFilterProvider), isNull);
    });

    testWidgets('typing in search field updates searchQueryProvider',
        (tester) async {
      final container = await pumpFilterBar(tester);
      await tester.enterText(find.byType(TextField), 'flutter');
      await tester.pumpAndSettle();
      expect(container.read(searchQueryProvider), 'flutter');
    });

    testWidgets('clear button appears after typing and clears query',
        (tester) async {
      final container = await pumpFilterBar(tester);
      await tester.enterText(find.byType(TextField), 'test query');
      await tester.pump();
      // Clear button should now be visible.
      expect(find.byIcon(Icons.clear_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.clear_rounded));
      await tester.pump();
      expect(container.read(searchQueryProvider), '');
    });

    testWidgets('clear button is absent when search field is empty',
        (tester) async {
      await pumpFilterBar(tester);
      expect(find.byIcon(Icons.clear_rounded), findsNothing);
    });
  });
}
