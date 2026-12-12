import 'package:material_ui/material_ui.dart';
import 'package:raven_player/core/theme/app_radius.dart';

class AppLinearProgressIndicator extends StatelessWidget {
  final double? value;
  final double? width;
  final double height;

  const AppLinearProgressIndicator({
    super.key,
    this.value,
    this.width,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        child: LinearProgressIndicator(
          value: value,
          minHeight: height,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        ),
      ),
    );
  }
}
