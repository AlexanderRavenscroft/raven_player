import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raven_player/core/localization/app_languages.dart';
import 'package:raven_player/core/theme/app_icons.dart';
import 'package:raven_player/core/theme/app_radius.dart';
import 'package:raven_player/core/theme/app_spacing.dart';
import 'package:raven_player/features/settings/application/settings_notifier.dart';
import 'package:raven_player/l10n/app_localizations_x.dart';
import 'package:raven_player/shared/app_bar/app_bar_button.dart';
import 'package:raven_player/shared/app_bar/base_app_bar.dart';

class SelectLanguagePage extends ConsumerWidget {
  const SelectLanguagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final outline = BorderSide(color: colors.surfaceContainer);
    final selectedCode = ref.watch(
      settingsProvider.select((settings) => settings.languageCode),
    );

    Widget languageTile(
      String name, {
      required VoidCallback onTap,
      bool selected = false,
    }) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        minTileHeight: 56,
        minLeadingWidth: AppIconSizes.medium,
        horizontalTitleGap: AppSpacing.md,
        textColor: colors.onSurface,
        titleTextStyle: theme.textTheme.bodyLarge,
        selectedColor: colors.onSurface,
        title: Text(name),
        selected: selected,
        leading: SizedBox.square(
          dimension: AppIconSizes.medium,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? colors.secondary : null,
              border: selected
                  ? null
                  : Border.all(color: colors.onSurfaceVariant),
            ),
            child: selected
                ? Icon(
                    AppIcons.check,
                    color: colors.onSecondary,
                    size: AppIconSizes.small,
                  )
                : null,
          ),
        ),
        onTap: onTap,
      );
    }

    final tiles = [
      for (final code in AppLanguages.supportedCodes)
        languageTile(
          switch (code) {
            AppLanguages.english => 'English',
            AppLanguages.polish => 'Polski',
            _ => code,
          },
          selected: code == selectedCode,
          onTap: () async {
            await ref.read(settingsProvider.notifier).updateLanguageCode(code);
          },
        ),
    ];

    return Scaffold(
      appBar: BaseAppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            Icon(
              AppIcons.language,
              color: colors.onSurface,
              size: AppIconSizes.medium,
            ),
            Text(
              l10n.settingsLanguageTitle,
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
        leading: AppBarButton(
          icon: AppIcons.back,
          tooltip: l10n.tooltipBack,
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                l10n.selectLanguageHeading,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadius.sm),
                ),
                side: outline,
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var index = 0; index < tiles.length; index++) ...[
                    if (index > 0)
                      Divider(
                        height: outline.width,
                        thickness: outline.width,
                        color: outline.color,
                      ),
                    tiles[index],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
