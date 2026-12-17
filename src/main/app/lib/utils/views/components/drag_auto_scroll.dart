import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolls a vertical scroll view while something is dragged close to its top or bottom edge.
///
/// A scroll view can't be scrolled while a [Draggable] holds the pointer, so without this, drag targets that are out
/// of view can't be reached. The pointer is followed with a [Listener] around the scroll view rather than with the
/// [Draggable] callbacks, because those stop once the dragged widget leaves the tree.
///
/// [builder] gets the controller to give to the scroll view.
class DragAutoScroll extends StatefulWidget {
  /// whether a drag is in progress
  final bool enabled;
  final Widget Function(BuildContext context, ScrollController controller) builder;

  const DragAutoScroll({super.key, required this.enabled, required this.builder});

  @override
  State<DragAutoScroll> createState() => _DragAutoScrollState();
}

class _DragAutoScrollState extends State<DragAutoScroll> with SingleTickerProviderStateMixin {
  /// distance from the edges where scrolling starts
  static const _edge = 80.0;

  /// pixels per second, reached when the pointer is at the edge or past it
  static const _maxSpeed = 1500.0;

  final _controller = ScrollController();
  late final Ticker _ticker = createTicker(_tick);
  Duration _lastTick = Duration.zero;

  /// pixels per second, negative scrolls up
  double _velocity = 0;

  void _onPointerMove(PointerMoveEvent event) {
    final box = context.findRenderObject() as RenderBox?;
    if (!widget.enabled || box == null || !box.hasSize) return _stop();

    final y = box.globalToLocal(event.position).dy;
    final height = box.size.height;

    // the closer to the edge, the faster
    if (y < _edge) {
      _velocity = -_maxSpeed * (1 - y.clamp(0, _edge) / _edge);
    } else if (y > height - _edge) {
      _velocity = _maxSpeed * (1 - (height - y).clamp(0, _edge) / _edge);
    } else {
      _velocity = 0;
    }

    if (_velocity == 0) {
      _stop();
    } else if (!_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final seconds = (elapsed - _lastTick).inMicroseconds / Duration.microsecondsPerSecond;
    _lastTick = elapsed;
    if (!_controller.hasClients) return;

    final position = _controller.position;
    final target = (position.pixels + _velocity * seconds).clamp(position.minScrollExtent, position.maxScrollExtent);
    if (target != position.pixels) {
      position.jumpTo(target);
    }
  }

  void _stop() {
    _velocity = 0;
    if (_ticker.isActive) _ticker.stop();
  }

  @override
  void didUpdateWidget(covariant DragAutoScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerMove: _onPointerMove,
      onPointerUp: (_) => _stop(),
      onPointerCancel: (_) => _stop(),
      child: widget.builder(context, _controller),
    );
  }
}
