import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Images up to this aspect ratio stay sharp when cropped to a narrower box, see [decodeWidthFor]
const double _maxSharpAspectRatio = 16 / 9;

/// Decode widths are rounded up to a multiple of this, so small size changes don't decode the image again
const int _decodeWidthStep = 128;

/// Widths the server can resize images to, same as SIZES in its ImageResizer. Asking for one of these rather than for
/// the exact decode width means that images displayed at similar sizes are only downloaded once.
const List<int> _serverWidths = [128, 256, 512, 1024, 1600];

/// Width, in physical pixels, at which to decode an image that covers a box of [size] logical pixels.
///
/// The aspect ratio of the image isn't known before decoding it. Only its width is constrained, so it's never
/// distorted, and that width also has to be enough for a landscape image to fill the height of the box.
///
/// Returns null, meaning full size, if [size] has no finite dimension to work with.
@visibleForTesting
int? decodeWidthFor(Size size, double devicePixelRatio) {
  final width = max(
    size.width.isFinite ? size.width : 0.0,
    size.height.isFinite ? size.height * _maxSharpAspectRatio : 0.0,
  );
  if (width <= 0) {
    return null;
  }
  return (width * devicePixelRatio / _decodeWidthStep).ceil() * _decodeWidthStep;
}

/// Url of the smallest version of an image that is at least [decodeWidth] wide, or the largest one available
@visibleForTesting
String resizedUrl(String url, int? decodeWidth) {
  if (decodeWidth == null) {
    return url;
  }
  final width = _serverWidths.firstWhere((w) => w >= decodeWidth, orElse: () => _serverWidths.last);
  return '$url?width=$width';
}

/// A cached image from the server covering its box, downloaded and decoded close to the size it's displayed at rather
/// than at its full size.
///
/// Feed images can be several thousand pixels wide, decoding them fully is slow and quickly fills the image cache.
class SizedNetworkImage extends StatefulWidget {
  /// one of the server's image endpoints, without query parameters
  final String url;
  final double? width;
  final double? height;

  /// shown while the image loads and if it fails to
  final Widget placeholder;

  const SizedNetworkImage({super.key, required this.url, required this.placeholder, this.width, this.height});

  @override
  State<SizedNetworkImage> createState() => _SizedNetworkImageState();
}

class _SizedNetworkImageState extends State<SizedNetworkImage> {
  /// Only ever grows, so shrinking the box (e.g. while the feeds drawer opens) reuses the image already decoded
  int? _decodeWidth;

  @override
  void didUpdateWidget(SizedNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _decodeWidth = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.width;
    final height = widget.height;
    if (width != null && height != null && width.isFinite && height.isFinite) {
      return _image(context, Size(width, height));
    }

    return LayoutBuilder(
      builder: (context, constraints) => _image(
        context,
        Size(
          constraints.constrainWidth(width ?? double.infinity),
          constraints.constrainHeight(height ?? double.infinity),
        ),
      ),
    );
  }

  Widget _image(BuildContext context, Size size) {
    final decodeWidth = decodeWidthFor(size, MediaQuery.devicePixelRatioOf(context));
    if (decodeWidth != null) {
      _decodeWidth = max(_decodeWidth ?? 0, decodeWidth);
    }

    return CachedNetworkImage(
      // a new url starts from the placeholder, while a new decode size keeps showing the current image until it's ready
      key: ValueKey(widget.url),
      useOldImageOnUrlChange: true,
      imageUrl: resizedUrl(widget.url, _decodeWidth),
      width: widget.width,
      height: widget.height,
      memCacheWidth: _decodeWidth,
      fit: BoxFit.cover,
      imageRenderMethodForWeb: .HttpGet,
      fadeInDuration: Duration(milliseconds: 150),
      fadeOutDuration: Duration(milliseconds: 150),
      placeholder: (context, url) => widget.placeholder,
      errorWidget: (context, url, error) => widget.placeholder,
    );
  }
}
