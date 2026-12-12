import 'package:material_ui/material_ui.dart';
import 'package:raven_player/core/theme/app_icons.dart' show AppIconSizes;
import 'package:raven_player/core/theme/app_radius.dart';

class SettingsButton extends StatelessWidget {
  static const _width = 64.0;
  static const _height = 48.0;

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const SettingsButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size(_width, _height),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      icon: Icon(
        icon,
        color: Theme.of(context).colorScheme.onSurface,
        size: AppIconSizes.large,
      ),
      onPressed: onPressed,
    );
  }
}
