import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Builds a sliver that depends on how much of its start is covered by the slivers before it, e.g. a floating app bar.
///
/// Unlike [SliverLayoutBuilder], which rebuilds each time any of its constraints change and so on every scrolled frame,
/// this only rebuilds when the overlap does.
class SliverOverlapBuilder extends AbstractLayoutBuilder<double> {
  /// The overlap is clamped between 0 and this, changes above it don't cause a rebuild
  final double maxOverlap;

  @override
  final Widget Function(BuildContext context, double overlap) builder;

  const SliverOverlapBuilder({super.key, required this.maxOverlap, required this.builder});

  @override
  RenderAbstractLayoutBuilderMixin<double, RenderSliver> createRenderObject(BuildContext context) =>
      _RenderSliverOverlapBuilder(maxOverlap);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    // always followed by a rebuild, see updateShouldRebuild
    (renderObject as _RenderSliverOverlapBuilder).maxOverlap = maxOverlap;
  }
}

class _RenderSliverOverlapBuilder extends RenderProxySliver
    with RenderObjectWithLayoutCallbackMixin, RenderAbstractLayoutBuilderMixin<double, RenderSliver> {
  double maxOverlap;

  _RenderSliverOverlapBuilder(this.maxOverlap);

  @override
  double get layoutInfo => constraints.overlap.clamp(0.0, maxOverlap);

  @override
  void performLayout() {
    // builds the child if needed
    runLayoutCallback();
    super.performLayout();
  }
}
