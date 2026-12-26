import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/app_theme.dart';
import '../model/species.dart';

/// Shows the track of an animal, as long as there are no photos.
class SpeciesAvatar extends StatelessWidget {
  const SpeciesAvatar(this.species, {super.key, this.size = 72});

  final Species species;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.24),
    decoration: BoxDecoration(
      color: AppColors.primaryLight,
      borderRadius: BorderRadius.circular(size * 0.25),
    ),
    child: SvgPicture.asset(species.trackAsset, excludeFromSemantics: true),
  );
}
