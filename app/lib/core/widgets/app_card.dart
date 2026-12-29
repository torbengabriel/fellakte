import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

/// A rounded surface that can be tapped if there is [onTap].
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.onTap,
    required this.child,
    this.padding = const EdgeInsets.all(8),
  });

  final VoidCallback? onTap;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}
