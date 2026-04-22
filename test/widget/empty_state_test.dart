import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/presentation/widgets/common/empty_state_widget.dart';
import '../helpers/test_helpers.dart';

void main() {
  group('EmptyStateWidget', () {
    testWidgets('inbox variant shows correct title', (tester) async {
      await pumpWidget(tester, const EmptyStateWidget.inbox());
      expect(find.text('Your inbox is empty'), findsOneWidget);
    });

    testWidgets('inbox variant shows subtitle', (tester) async {
      await pumpWidget(tester, const EmptyStateWidget.inbox());
      expect(
        find.text(
            'Share links, files or text from any app to get started.'),
        findsOneWidget,
      );
    });

    testWidgets('noResults variant shows correct title', (tester) async {
      await pumpWidget(tester, const EmptyStateWidget.noResults());
      expect(find.text('No results'), findsOneWidget);
    });

    testWidgets('noResults variant shows subtitle', (tester) async {
      await pumpWidget(tester, const EmptyStateWidget.noResults());
      expect(
        find.text('Try a different keyword or clear the filter.'),
        findsOneWidget,
      );
    });

    testWidgets('custom action widget is rendered', (tester) async {
      await pumpWidget(
        tester,
        const EmptyStateWidget(
          icon: Icons.inbox_outlined,
          title: 'Custom title',
          action: Text('Action button'),
        ),
      );
      expect(find.text('Action button'), findsOneWidget);
    });

    testWidgets('no action widget when action is null', (tester) async {
      await pumpWidget(
        tester,
        const EmptyStateWidget(
          icon: Icons.inbox_outlined,
          title: 'Title only',
        ),
      );
      // Only the title text should appear.
      expect(find.text('Title only'), findsOneWidget);
    });

    testWidgets('icon is rendered inside a circular container', (tester) async {
      await pumpWidget(tester, const EmptyStateWidget.inbox());
      // The circular container is a Container with BoxDecoration.
      final containers = tester.widgetList<Container>(find.byType(Container));
      final circular = containers.where((c) {
        final decoration = c.decoration;
        return decoration is BoxDecoration &&
            decoration.shape == BoxShape.circle;
      });
      expect(circular, isNotEmpty);
    });
  });
}
