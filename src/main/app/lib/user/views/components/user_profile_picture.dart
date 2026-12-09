import 'package:app/identity/states/identity.dart';
import 'package:app/main.dart';
import 'package:material_ui/material_ui.dart';

class UserProfilePicture extends StatelessWidget {
  final double size;

  const UserProfilePicture({super.key, this.size = 25});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final username = getIt.get<IdentityCubit>().currentUser?.username ?? '';
    final text = username.isEmpty ? '' : username.substring(0, 1).toUpperCase();

    // keeps the initial proportional to the avatar, bodyMedium for the default 25px size
    final fontSize = (textTheme.bodyMedium?.fontSize ?? 14) * size / 25;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.secondaryContainer),
      child: Center(
        child: Text(
          text,
          style: textTheme.bodyMedium?.copyWith(color: colors.onSecondaryContainer, fontSize: fontSize),
        ),
      ),
    );
  }
}
