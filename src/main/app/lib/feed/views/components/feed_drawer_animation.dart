import 'package:material_ui/material_ui.dart';

/// Values that change on every frame while the feeds drawer opens or closes.
///
/// They are exposed through an inherited widget so that only the few widgets that depend on them (content padding,
/// drawer position, menu icon) rebuild during the animation, instead of the whole feed.
class FeedDrawerAnimation extends InheritedWidget {
  /// horizontal padding of the feed content, which makes room for the drawer when it's open
  final EdgeInsets padding;

  /// how far the drawer is opened, in pixels
  final double offset;

  /// full width of the opened drawer
  final double drawerWidth;

  const FeedDrawerAnimation({
    super.key,
    required this.padding,
    required this.offset,
    required this.drawerWidth,
    required super.child,
  });

  /// 0 when the drawer is closed, 1 when it is opened
  double get progress => drawerWidth == 0 ? 0 : offset / drawerWidth;

  static FeedDrawerAnimation? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FeedDrawerAnimation>();

  static EdgeInsets paddingOf(BuildContext context) => maybeOf(context)?.padding ?? EdgeInsets.zero;

  @override
  bool updateShouldNotify(FeedDrawerAnimation oldWidget) =>
      padding != oldWidget.padding || offset != oldWidget.offset || drawerWidth != oldWidget.drawerWidth;
}

/// A [SliverPadding] using the animated feed padding from [FeedDrawerAnimation]
class FeedSliverPadding extends StatelessWidget {
  final Widget sliver;

  const FeedSliverPadding({super.key, required this.sliver});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(padding: FeedDrawerAnimation.paddingOf(context), sliver: sliver);
  }
}
