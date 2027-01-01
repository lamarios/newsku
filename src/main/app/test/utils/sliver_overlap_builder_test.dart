import 'package:app/utils/views/components/sliver_overlap_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const double _barHeight = 100;
const double _maxOverlap = 40;

void main() {
  late List<double> builds;
  late List<double> actualOverlaps;
  late ScrollController controller;

  Future<void> pump(WidgetTester tester, {double maxOverlap = _maxOverlap}) => tester.pumpWidget(
    MaterialApp(
      home: CustomScrollView(
        controller: controller,
        slivers: [
          SliverPersistentHeader(floating: true, delegate: _Bar()),
          SliverOverlapBuilder(
            maxOverlap: maxOverlap,
            builder: (context, overlap) {
              builds.add(overlap);
              return SliverLayoutBuilder(
                builder: (context, constraints) {
                  actualOverlaps.add(constraints.overlap);
                  return SliverList.builder(
                    itemCount: 100,
                    itemBuilder: (_, i) => SizedBox(height: 100, child: Text('$i')),
                  );
                },
              );
            },
          ),
        ],
      ),
    ),
  );

  setUp(() {
    builds = [];
    actualOverlaps = [];
    controller = ScrollController();
  });

  tearDown(() => controller.dispose());

  testWidgets('does not rebuild while scrolling as long as the overlap is the same', (tester) async {
    await pump(tester);
    controller.jumpTo(1000);
    await tester.pump();
    builds.clear();
    actualOverlaps.clear();

    for (var i = 1; i <= 20; i++) {
      controller.jumpTo(1000 + i * 10);
      await tester.pump();
    }

    expect(builds, isEmpty);
    expect(actualOverlaps, hasLength(20), reason: 'a SliverLayoutBuilder rebuilds on every frame');
    // the content did scroll
    expect(find.text('0'), findsNothing);
    expect(tester.getTopLeft(find.text('12')).dy, 1200 + _barHeight - controller.offset);
  });

  testWidgets('follows the overlap of a floating bar up to the maximum', (tester) async {
    await pump(tester);
    controller.jumpTo(1000);
    await tester.pump();
    builds.clear();
    actualOverlaps.clear();

    // scrolling back reveals the bar progressively
    final gesture = await tester.startGesture(Offset(100, 200));
    await gesture.moveBy(Offset(0, 30));
    await tester.pump();
    expect(actualOverlaps.last, 30);
    expect(builds.last, 30);

    await gesture.moveBy(Offset(0, 40));
    await tester.pump();
    expect(actualOverlaps.last, 70);
    expect(builds.last, _maxOverlap);

    final count = builds.length;
    await gesture.moveBy(Offset(0, 20));
    await tester.pump();
    expect(actualOverlaps.last, 90);
    expect(builds, hasLength(count));
    await gesture.up();

    // a new maximum is applied
    await pump(tester, maxOverlap: 60);
    expect(builds.last, 60);
  });
}

class _Bar extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => _barHeight;

  @override
  double get maxExtent => _barHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => ColoredBox(color: Colors.red);

  @override
  bool shouldRebuild(_Bar oldDelegate) => false;
}
