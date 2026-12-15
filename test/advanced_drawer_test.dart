import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_test/flutter_test.dart';

const _childKey = Key('child');

double _childLeft(WidgetTester tester) {
  return tester.getTopLeft(find.byKey(_childKey)).dx;
}

void main() {
  group('controller', () {
    testWidgets(
        'hideDrawer animates when the parent rebuilds in the same frame',
        (tester) async {
      final controller = AdvancedDrawerController();
      late StateSetter setParentState;
      var selected = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              setParentState = setState;

              return AdvancedDrawer(
                controller: controller,
                drawer: Text('Selected $selected'),
                child: const SizedBox.expand(key: _childKey),
              );
            },
          ),
        ),
      );

      controller.showDrawer();
      await tester.pumpAndSettle();
      expect(_childLeft(tester), 600);

      // Same as a menu item that selects a page and closes the drawer.
      setParentState(() => selected = 1);
      controller.hideDrawer();

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));

      final left = _childLeft(tester);
      expect(left, greaterThan(0));
      expect(left, lessThan(600));

      await tester.pumpAndSettle();
      expect(_childLeft(tester), 0);
    });

    testWidgets(
        'showDrawer animates when the parent rebuilds in the same frame',
        (tester) async {
      final controller = AdvancedDrawerController();
      late StateSetter setParentState;
      var counter = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              setParentState = setState;

              return AdvancedDrawer(
                controller: controller,
                drawer: Text('Counter $counter'),
                child: const SizedBox.expand(key: _childKey),
              );
            },
          ),
        ),
      );

      setParentState(() => counter++);
      controller.showDrawer();

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));

      final left = _childLeft(tester);
      expect(left, greaterThan(0));
      expect(left, lessThan(600));

      await tester.pumpAndSettle();
      expect(_childLeft(tester), 600);
    });

    testWidgets('follows a new controller and ignores the old one',
        (tester) async {
      final first = AdvancedDrawerController();
      final second = AdvancedDrawerController();

      Widget build(AdvancedDrawerController controller) {
        return MaterialApp(
          home: AdvancedDrawer(
            controller: controller,
            drawer: const SizedBox(),
            child: const SizedBox.expand(key: _childKey),
          ),
        );
      }

      await tester.pumpWidget(build(first));
      await tester.pumpWidget(build(second));

      first.showDrawer();
      await tester.pumpAndSettle();
      expect(_childLeft(tester), 0);

      second.showDrawer();
      await tester.pumpAndSettle();
      expect(_childLeft(tester), 600);
    });
  });

  group('gestures', () {
    Widget build({
      bool rtlOpening = false,
      double dragStartAreaRatio = 1.0,
      bool disabledGestures = false,
    }) {
      return MaterialApp(
        home: AdvancedDrawer(
          rtlOpening: rtlOpening,
          dragStartAreaRatio: dragStartAreaRatio,
          disabledGestures: disabledGestures,
          drawer: const SizedBox(),
          child: const SizedBox.expand(key: _childKey),
        ),
      );
    }

    testWidgets('a drag anywhere opens and closes the drawer by default',
        (tester) async {
      await tester.pumpWidget(build());

      await tester.dragFrom(const Offset(400, 300), const Offset(350, 0));
      await tester.pumpAndSettle();
      expect(_childLeft(tester), 600);

      await tester.dragFrom(const Offset(700, 300), const Offset(-350, 0));
      await tester.pumpAndSettle();
      expect(_childLeft(tester), 0);
    });

    testWidgets('disabledGestures ignores drags', (tester) async {
      await tester.pumpWidget(build(disabledGestures: true));

      await tester.dragFrom(const Offset(100, 300), const Offset(500, 0));
      await tester.pumpAndSettle();
      expect(_childLeft(tester), 0);
    });

    testWidgets('dragStartAreaRatio limits where an opening drag starts',
        (tester) async {
      await tester.pumpWidget(build(dragStartAreaRatio: 0.25));

      await tester.dragFrom(const Offset(400, 300), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(_childLeft(tester), 0);

      await tester.dragFrom(const Offset(100, 300), const Offset(400, 0));
      await tester.pumpAndSettle();
      expect(_childLeft(tester), 600);

      // Closing drag can start anywhere.
      await tester.dragFrom(const Offset(700, 300), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(_childLeft(tester), 0);
    });

    testWidgets('dragStartAreaRatio counts from the right with rtlOpening',
        (tester) async {
      await tester.pumpWidget(
        build(rtlOpening: true, dragStartAreaRatio: 0.25),
      );

      await tester.dragFrom(const Offset(100, 300), const Offset(-50, 0));
      await tester.pumpAndSettle();
      expect(tester.getTopRight(find.byKey(_childKey)).dx, 800);

      await tester.dragFrom(const Offset(700, 300), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(tester.getTopRight(find.byKey(_childKey)).dx, 200);
    });

    testWidgets('dragStartAreaRatio 0 disables opening by drag',
        (tester) async {
      await tester.pumpWidget(build(dragStartAreaRatio: 0));

      await tester.dragFrom(const Offset(0, 300), const Offset(500, 0));
      await tester.pumpAndSettle();
      expect(_childLeft(tester), 0);
    });
  });
}
