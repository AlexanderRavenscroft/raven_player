import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raven_player/core/theme/app_icons.dart';
import 'package:raven_player/core/theme/app_theme.dart';
import 'package:raven_player/features/settings/application/settings_notifier.dart';
import 'package:raven_player/features/settings/presentation/licenses_page.dart';
import 'package:raven_player/features/settings/presentation/settings_page.dart';
import 'package:raven_player/l10n/app_localizations.dart';
import 'package:raven_player/models/user_settings.dart';
import 'package:raven_player/oss_licenses.dart' as oss;

void main() {
	testWidgets('opens licenses from Settings and keeps search visible while scrolling', (tester) async {
		tester.view.devicePixelRatio = 1;
		tester.view.physicalSize = const Size(390, 800);
		addTearDown(tester.view.resetDevicePixelRatio);
		addTearDown(tester.view.resetPhysicalSize);

		final package = oss.dependencies.singleWhere((package) => package.name == 'audio_service');

		await tester.pumpWidget(
			ProviderScope(
				overrides: [
					initialSettingsProvider.overrideWithValue(const UserSettings()),
				],
				child: MaterialApp(
					theme: AppTheme.dark,
					localizationsDelegates: AppLocalizations.localizationsDelegates,
					supportedLocales: AppLocalizations.supportedLocales,
					home: const SettingsPage(),
				),
			),
		);

		final tile = find.text('Open-source licenses');
		await tester.ensureVisible(tile);
		await tester.pumpAndSettle();
		final privacy = find.text('Privacy & terms');
		expect(tester.getTopLeft(tile).dy, greaterThan(tester.getTopLeft(privacy).dy));
		await tester.tap(tile);
		await tester.pumpAndSettle();
		expect(find.byType(LicensesPage), findsNothing);
		await tester.tap(find.byTooltip('Open-source licenses'));
		await tester.pumpAndSettle();
		expect(find.byType(LicensesPage), findsOneWidget);
		expect(find.byIcon(AppIcons.openSourceLicenses), findsOneWidget);

		final search = find.byType(TextField);
		expect(find.text('Search packages'), findsNothing);
		expect(find.bySemanticsLabel('Search packages'), findsOneWidget);
		final searchField = tester.widget<TextField>(search);
		final onSurface = AppTheme.dark.colorScheme.onSurface;
		expect(searchField.decoration?.focusedBorder?.borderSide.color, onSurface);
		expect(searchField.cursorColor, onSurface);
		final searchPosition = tester.getTopLeft(search);
		final list = find.byType(ListView);
		await tester.drag(list, const Offset(0, -350));
		await tester.pumpAndSettle();
		final scrollable = find.descendant(of: list, matching: find.byType(Scrollable));
		expect(tester.state<ScrollableState>(scrollable).position.pixels, greaterThan(0));
		expect(tester.getTopLeft(search), searchPosition);

		await tester.enterText(search, 'no match');
		await tester.pumpAndSettle();
		expect(find.text('No matching packages.'), findsOneWidget);
		await tester.enterText(search, 'AUDIO SERVICE');
		await tester.pumpAndSettle();
		final row = find.text(package.name);
		expect(row, findsOneWidget);
		final packageTile = find.ancestor(of: row, matching: find.byType(InkWell));
		expect(
			find.descendant(of: packageTile, matching: find.text(package.version!)),
			findsOneWidget,
		);
		expect(
			find.descendant(of: packageTile, matching: find.text('MIT License')),
			findsOneWidget,
		);
		await tester.tap(row);
		await tester.pumpAndSettle();
		final notice = tester.widget<SelectableText>(find.byType(SelectableText));
		expect(notice.data, package.license);

		await tester.tap(find.byIcon(AppIcons.back));
		await tester.pumpAndSettle();
		expect(find.text('AUDIO SERVICE'), findsOneWidget);

		final engineComponent = oss.allDependencies.firstWhere(
			(package) => package.name.startsWith('sky_engine/') && package.license != null,
		);
		await tester.enterText(search, engineComponent.name);
		await tester.pumpAndSettle();
		expect(
			find.descendant(of: list, matching: find.text(engineComponent.name)),
			findsOneWidget,
		);

		await tester.enterText(search, 'INTER');
		await tester.pumpAndSettle();
		final inter = find.text('Inter');
		final interTile = find.ancestor(of: inter, matching: find.byType(InkWell));
		expect(find.descendant(of: interTile, matching: find.text('4.001')), findsOneWidget);
		expect(
			find.descendant(of: interTile, matching: find.text('SIL Open Font License 1.1')),
			findsOneWidget,
		);
		final interLicense = await tester.runAsync(() async {
			await tester.tap(inter);
			await tester.pump();
			return rootBundle.loadString('assets/fonts/Inter-OFL.txt');
		});
		expect(interLicense, contains('The Inter Project Authors'));
		await tester.pumpAndSettle();
		expect(tester.widget<SelectableText>(find.byType(SelectableText)).data, interLicense);
	});
}
