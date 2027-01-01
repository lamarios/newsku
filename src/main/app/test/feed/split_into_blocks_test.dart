import 'package:app/feed/models/feed.dart';
import 'package:app/feed/models/feed_category.dart';
import 'package:app/feed/models/feed_item.dart';
import 'package:app/feed/utils.dart';
import 'package:app/layouts/models/layout_block.dart';
import 'package:app/layouts/models/layout_block_settings.dart';
import 'package:flutter_test/flutter_test.dart';

FeedItem _item(int id, {String? category}) => FeedItem(
  id: '$id',
  feed: Feed(
    id: 'feed',
    category: category == null ? null : FeedCategory(id: category, name: category),
  ),
);

LayoutBlock _grid(int? items, {String? category}) => LayoutBlock(
  type: .bigGrid,
  order: 0,
  settings: LayoutBlockSettings(items: items, categoryId: category),
);

const _headline = LayoutBlock(type: .bigHeadline, order: 0);

List<List<String?>> _split(List<FeedItem> items, List<LayoutBlock> blocks) => [
  for (final block in FeedUtils.splitIntoBlocks(items, blocks)) block.items.map((i) => i.id).toList(),
];

void main() {
  final items = [for (var i = 0; i < 6; i++) _item(i)];

  test('fills blocks in order and gives the rest to the last one', () {
    expect(_split(items, [_headline, _grid(2), _grid(1)]), [
      ['0'],
      ['1', '2'],
      ['3', '4', '5'],
    ]);
  });

  test('stops once there are no items left', () {
    expect(_split(items, [_grid(4), _grid(4), _grid(4), _grid(4)]), [
      ['0', '1', '2', '3'],
      ['4', '5'],
    ]);
    expect(_split([], [_headline]), isEmpty);
    expect(_split(items, []), isEmpty);
  });

  test('category blocks pick their items and leave the others in order', () {
    final mixed = [_item(0), _item(1, category: 'a'), _item(2, category: 'b'), _item(3, category: 'a'), _item(4)];

    expect(_split(mixed, [_grid(1, category: 'a'), _grid(2), _grid(null)]), [
      ['1'],
      ['0', '2'],
      ['3', '4'],
    ]);
  });

  test('leaves out blocks without matching items or size', () {
    expect(_split(items, [_grid(3, category: 'a'), _grid(null), _grid(1)]), [
      ['0', '1', '2', '3', '4', '5'],
    ]);
  });
}
