import 'package:app/feed/views/components/sized_network_image.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  setUp(() => setupTests());

  group('decodeWidthFor', () {
    test('uses the box width when it is the limiting side', () {
      expect(decodeWidthFor(Size(400, 180), 3), 1280); // 1200 rounded up to a multiple of 128
    });

    test('leaves enough width for a 16/9 image to fill a taller box', () {
      expect(decodeWidthFor(Size(20, 144), 1), 256);
    });

    test('handles unbounded sizes', () {
      expect(decodeWidthFor(Size(double.infinity, 144), 1), 256);
      expect(decodeWidthFor(Size(256, double.infinity), 1), 256);
      expect(decodeWidthFor(Size.infinite, 1), null);
    });
  });

  test('resizedUrl asks for the smallest server size that is large enough', () {
    expect(resizedUrl('/image', null), '/image');
    expect(resizedUrl('/image', 128), '/image?width=128');
    expect(resizedUrl('/image', 640), '/image?width=1024');
    expect(resizedUrl('/image', 2048), '/image?width=1600');
  });

  testWidgets('decodes for the available width, and keeps the decoded size when the box shrinks', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<int?> decodeWidth(double boxWidth) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: boxWidth,
              child: SizedNetworkImage(url: '$validServerUrl/image', height: 72, placeholder: SizedBox()),
            ),
          ),
        ),
      );
      return tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage)).memCacheWidth;
    }

    expect(await decodeWidth(512), 512);
    expect(await decodeWidth(256), 512);
    expect(await decodeWidth(640), 640);
  });
}
