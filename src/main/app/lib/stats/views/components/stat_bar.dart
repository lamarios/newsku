import 'package:app/utils/motion.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

/// Horizontal bar filled proportionally to [value] / [max], animated when it appears
class StatBar extends StatelessWidget {
  final int value;
  final int max;
  final Color? color;
  final double height;

  const StatBar({super.key, required this.value, required this.max, this.color, this.height = 8});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      height: height,
      decoration: BoxDecoration(color: colors.surfaceContainerHighest, borderRadius: .circular(height)),
      child: SingleMotionBuilder(
        value: max == 0 ? 0 : value / max,
        from: 0,
        builder: (context, value, child) =>
            FractionallySizedBox(heightFactor: 1, widthFactor: value.clamp(0, 1), alignment: .centerLeft, child: child),
        motion: motionOrNone(context, MaterialSpringMotion.expressiveSpatialSlow()),
        child: Container(
          decoration: BoxDecoration(color: color ?? colors.primary, borderRadius: .circular(height)),
        ),
      ),
    );
  }
}
