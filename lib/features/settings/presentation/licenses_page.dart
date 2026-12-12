import 'package:material_ui/material_ui.dart';
import 'package:raven_player/core/theme/app_icons.dart';
import 'package:raven_player/core/theme/app_radius.dart';
import 'package:raven_player/core/theme/app_spacing.dart';
import 'package:raven_player/l10n/app_localizations_x.dart';
import 'package:raven_player/oss_licenses.dart' as oss;
import 'package:raven_player/shared/app_bar/app_bar_button.dart';
import 'package:raven_player/shared/app_bar/base_app_bar.dart';
import 'package:raven_player/shared/loading/app_circular_progress_indicator.dart';

const _bundledLicenses = {
  oss.Package(
    name: 'Inter',
    description: 'Inter typeface',
    authors: ['The Inter Project Authors'],
    isMarkdown: false,
    isSdk: false,
    dependencies: [],
    devDependencies: [],
    version: '4.001',
    spdxIdentifiers: ['OFL-1.1'],
  ): 'assets/fonts/Inter-OFL.txt',
};

class LicensesPage extends StatefulWidget {
  const LicensesPage({super.key});

  @override
  State<LicensesPage> createState() => _LicensesPageState();
}

class _LicensesPageState extends State<LicensesPage> {
  static const _searchHeight = 52.0;
  static const _searchTop = AppSpacing.lg;
  static const _listTop = _searchTop + _searchHeight + AppSpacing.lg;

  static final _packages = _appPackages();
  final _scrollController = ScrollController(keepScrollOffset: false);
  String _query = '';

  static List<oss.Package> _appPackages() {
    final packages = <oss.Package>{};
    final pending = [oss.thisPackage];
    while (pending.isNotEmpty) {
      final package = pending.removeLast();
      if (packages.add(package)) {
        pending.addAll(package.dependencies.map((ref) => ref.resolve()));
      }
    }
    packages.addAll(
      oss.allDependencies.where((package) {
        return package.isSdk && package.name.startsWith('sky_engine/');
      }),
    );
    return [
      ...packages.where(
        (package) => package.license?.trim().isNotEmpty ?? false,
      ),
      ..._bundledLicenses.keys,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _search(String input) {
    final query = input.trim().toLowerCase().replaceAll('_', ' ');
    if (query == _query) return;

    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    setState(() => _query = query);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final searchBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide.none,
    );

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: _LicensesAppBar(title: l10n.settingsOpenSourceLicensesTitle),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildResults(context),
            Positioned(
              top: _searchTop,
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              height: _searchHeight,
              child: Semantics(
                label: l10n.licensesSearchLabel,
                child: TextField(
                  onChanged: _search,
                  textInputAction: TextInputAction.search,
                  cursorColor: colors.onSurface,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(AppIcons.search),
                    prefixIconColor: WidgetStateColor.resolveWith(
                      (states) => states.contains(WidgetState.focused)
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                    ),
                    filled: true,
                    fillColor: colors.surfaceContainer,
                    border: searchBorder,
                    focusedBorder: searchBorder.copyWith(
                      borderSide: BorderSide(color: colors.onSurface),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final l10n = context.l10n;
    if (_packages.isEmpty) return _status(Text(l10n.licensesEmpty));

    final results = _query.isEmpty
        ? _packages
        : _packages.where((package) {
            final name = package.name.toLowerCase().replaceAll('_', ' ');
            return name.contains(_query);
          }).toList();
    if (results.isEmpty) return _status(Text(l10n.licensesNoResults));

    return ListView.builder(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(top: _listTop, bottom: AppSpacing.lg),
      itemCount: results.length,
      itemBuilder: (_, index) => _PackageTile(package: results[index]),
    );
  }

  Widget _status(Widget child) => Padding(
    padding: const EdgeInsets.only(top: _listTop),
    child: Center(child: child),
  );
}

class _PackageTile extends StatelessWidget {
  final oss.Package package;

  const _PackageTile({required this.package});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (
      badgeBackground,
      badgeForeground,
    ) = theme.brightness == Brightness.dark
        ? (const Color(0xff18382a), const Color(0xff9ceabd))
        : (const Color(0xffddf3e4), const Color(0xff1c5e39));
    final version = package.version;
    final labels = package.spdxIdentifiers.isEmpty
        ? [context.l10n.licensesTextLabel]
        : package.spdxIdentifiers.map(
            (id) => switch (id) {
              'Apache-2.0' => 'Apache License 2.0',
              'MIT' => 'MIT License',
              'OFL-1.1' => 'SIL Open Font License 1.1',
              _ => id,
            },
          );

    return InkWell(
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => _PackageLicensesPage(package: package),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: Text(package.name, style: theme.textTheme.titleSmall),
                ),
                if (version != null)
                  Text(
                    version,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            if (package.authors.isNotEmpty)
              Text(
                package.authors.join(', '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final label in labels)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: badgeBackground,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: badgeForeground,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PackageLicensesPage extends StatelessWidget {
  final oss.Package package;

  const _PackageLicensesPage({required this.package});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: _LicensesAppBar(title: package.name, showIcon: false),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: _buildLicenseText(context, theme.textTheme.bodyMedium),
        ),
      ),
    );
  }

  Widget _buildLicenseText(BuildContext context, TextStyle? style) {
    final assetPath = _bundledLicenses[package];
    if (assetPath == null) {
      return SelectableText(package.license!, style: style);
    }

    return FutureBuilder<String>(
      future: DefaultAssetBundle.of(context).loadString(assetPath),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text(context.l10n.licensesLoadError);
        final text = snapshot.data;
        if (text == null) {
          return const Center(child: AppCircularProgressIndicator(size: 28));
        }
        return SelectableText(text, style: style);
      },
    );
  }
}

class _LicensesAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showIcon;

  const _LicensesAppBar({required this.title, this.showIcon = true});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BaseAppBar(
      centerTitle: true,
      leading: AppBarButton(
        icon: AppIcons.back,
        tooltip: context.l10n.tooltipBack,
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: showIcon
          ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                Icon(
                  AppIcons.openSourceLicenses,
                  color: theme.colorScheme.onSurface,
                  size: AppIconSizes.medium,
                ),
                Flexible(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          : Text(
              title,
              style: theme.textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
    );
  }
}
