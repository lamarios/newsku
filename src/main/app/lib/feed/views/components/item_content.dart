import 'package:app/feed/models/feed_item.dart';
import 'package:material_ui/material_ui.dart';
import 'package:html_unescape/html_unescape.dart';

class ItemContent extends StatelessWidget {
  final int? maxLines;
  final TextStyle? style;
  final TextOverflow? overflow;
  final FeedItem item;

  const ItemContent({super.key, required this.item, this.maxLines, this.style, this.overflow});

  /// Stripping is regex heavy and items get rebuilt a lot, so results are cached by their raw html.
  static final Map<String, String> _strippedCache = {};
  static const int _maxCacheSize = 1000;

  static final _scriptTags = RegExp(r'<script[^>]*>[\s\S]*?<\/script>', caseSensitive: false);
  static final _styleTags = RegExp(r'<style[^>]*>[\s\S]*?<\/style>', caseSensitive: false);
  static final _tags = RegExp(r'<[^>]+>');
  static final _decimalEntities = RegExp(r'&#(\d+);');
  static final _hexEntities = RegExp(r'&#x([A-Fa-f0-9]+);');
  static final _unescape = HtmlUnescape();

  static String stripHtmlTags(String html) {
    if (html.isEmpty) return html;

    final cached = _strippedCache.remove(html);
    if (cached != null) {
      // re-inserting keeps the most recently used entries at the end
      _strippedCache[html] = cached;
      return cached;
    }

    final stripped = _strip(html);
    if (_strippedCache.length >= _maxCacheSize) {
      _strippedCache.remove(_strippedCache.keys.first);
    }
    _strippedCache[html] = stripped;
    return stripped;
  }

  /// Turns a numeric entity into its character, leaving it as is if it isn't a valid code point
  static String _codePoint(Match m, {int radix = 10}) {
    final value = int.tryParse(m.group(1)!, radix: radix);
    if (value == null || value < 0 || value > 0x10FFFF) {
      return m.group(0)!;
    }
    return String.fromCharCode(value);
  }

  static String _strip(String html) {
    // Remove script/style blocks
    html = html.replaceAll(_scriptTags, '');
    html = html.replaceAll(_styleTags, '');

    // Remove all tags
    html = html.replaceAll(_tags, '');

    // Numeric decimal entities &#1234;
    html = html.replaceAllMapped(_decimalEntities, (m) => _codePoint(m));

    // Numeric hex entities &#x1F600;
    html = html.replaceAllMapped(_hexEntities, (m) => _codePoint(m, radix: 16));

    // Common named entities
    const entityMap = {
      '&nbsp;': ' ',
      '&amp;': '&',
      '&quot;': '"',
      '&apos;': "'",
      '&lt;': '<',
      '&gt;': '>',
      '&rsquo;': '’',
      '&lsquo;': '‘',
      '&rdquo;': '”',
      '&ldquo;': '“',
      '&ndash;': '–',
      '&mdash;': '—',
      '&hellip;': '…',
    };

    entityMap.forEach((key, value) {
      html = html.replaceAll(key, value);
    });

    return _unescape.convert(html.trim());
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Text(
      stripHtmlTags(item.description ?? item.content ?? ''),
      maxLines: maxLines,
      style: (style ?? textTheme.bodyMedium)?.copyWith(color: colors.secondary, height: 1.3),
      overflow: overflow,
    )
    /* return ClipRect(
      child: HtmlWidget(

        item.description ?? item.content ?? '',
        enableCaching: true,
        buildAsync: true,
        onLoadingBuilder: (context, element, loadingProgress) => SizedBox.shrink(),
        customWidgetBuilder: (element) {
          if (element.localName == 'img' || element.localName == 'video') {
            return SizedBox.shrink();
          }
          return null;
        },
      ),
    )*/
    ;
  }
}
