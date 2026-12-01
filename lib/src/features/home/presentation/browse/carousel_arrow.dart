import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:appimagepool/src/utils/extensions/extensions.dart';
import 'package:libadwaita/libadwaita.dart';

class CarouselArrow extends ConsumerWidget {
  const CarouselArrow({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(context, ref) {
    return SizedBox(
      height: 44,
      width: 44,
      child: AdwButton.circular(
        onPressed: onPressed,
        backgroundColor: Theme.of(context)
            .appBarTheme
            .backgroundColor
            ?.withValues(alpha: 0.70),
        child: Icon(
          icon,
          color: context.textTheme.bodyLarge!.color,
          size: 30,
        ),
      ),
    );
  }
}
