import 'package:app/feed/models/feed.dart';
import 'package:app/feed/views/components/image_placeholder.dart';
import 'package:app/feed/views/components/sized_network_image.dart';
import 'package:app/identity/states/identity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FeedImage extends StatelessWidget {
  final double? width;
  final double? height;
  final Feed item;

  const FeedImage({super.key, required this.item, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final placeholder = ImagePlaceholder(width: width, height: height, icon: Icons.rss_feed, iconSize: 10);
    if ((item.image ?? '').isEmpty) {
      return placeholder;
    }

    var cubit = context.read<IdentityCubit>();
    return SizedNetworkImage(
      url: '${cubit.state.serverUrl!}/images/feeds/${item.id}',
      width: width,
      height: height,
      placeholder: placeholder,
    );
  }
}
