import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:run_baza/data/runner_profile.dart';
import 'package:run_baza/models/profile_model.dart';
import 'package:run_baza/widgets/account_sheet.dart';

import 'support/fake_repositories.dart';
import 'navigation_forms_test.dart' show launch, tapVisible;

void main() {
  testWidgets(
    'Swipe follows the finger and switches branches in both directions',
    (tester) async {
      final router = await launch(tester, '/home');
      final pager = find.byKey(const Key('branch-pager'));
      final gesture = await tester.startGesture(tester.getCenter(pager));
      await gesture.moveBy(const Offset(-24, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-180, 0));
      await tester.pump();
      final controller = tester.widget<PageView>(pager).controller!;
      expect(controller.page, greaterThan(0));
      expect(controller.page, lessThan(1));
      await gesture.moveBy(const Offset(-150, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/races');
      await tester.drag(pager, const Offset(370, 0));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/home');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Tab taps animate and a rapid second selection wins', (
    tester,
  ) async {
    final router = await launch(tester, '/home');
    final pager = find.byKey(const Key('branch-pager'));
    await tester.tap(find.text('Профиль').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
    final controller = tester.widget<PageView>(pager).controller!;
    expect(controller.page, greaterThan(0));
    expect(controller.page, lessThan(4));
    await tester.tap(find.text('Забеги').last);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/races');
    expect(controller.page, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Nested forms retain data and do not swipe to another branch', (
    tester,
  ) async {
    final router = await launch(tester, '/profile/edit');
    final name = find.byKey(const Key('profile-name'));
    await tester.ensureVisible(name);
    await tester.enterText(name, 'Oleg Motion');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final pager = find.byKey(const Key('branch-pager'));
    expect(
      tester.widget<PageView>(pager).physics,
      isA<NeverScrollableScrollPhysics>(),
    );
    await tester.drag(pager, const Offset(-350, 0));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/profile/edit');
    expect(tester.widget<TextFormField>(name).controller!.text, 'Oleg Motion');
  });

  testWidgets(
    'Account sheet saves appearance, survives errors and opens profile',
    (tester) async {
      final router = await launch(tester, '/home');
      final context = tester.element(find.byType(AccountButton));
      final profile = context.read<ProfileModel>();
      final failure = context.read<MockRaceRepository>();
      await tester.tap(find.byKey(const Key('account-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sheet-theme-dark')));
      await tester.pumpAndSettle();
      expect(profile.profile!.appearance, AppAppearance.dark);
      expect(
        Theme.of(tester.element(find.byKey(const Key('account-sheet'))))
            .brightness,
        Brightness.dark,
      );
      failure.simulateError = true;
      await tester.tap(find.byKey(const Key('sheet-theme-light')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('theme-error')), findsOneWidget);
      expect(profile.profile!.appearance, AppAppearance.dark);
      failure.simulateError = false;
      await tester.tap(find.byKey(const Key('sheet-theme-light')));
      await tester.pumpAndSettle();
      expect(profile.profile!.appearance, AppAppearance.light);
      await tester.tap(find.byKey(const Key('sheet-profile')));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/profile');
      expect(find.byKey(const Key('account-sheet')), findsNothing);
    },
  );

  testWidgets('Account sheet closes, cancels logout and confirms logout', (
    tester,
  ) async {
    final router = await launch(tester, '/home');
    await tester.tap(find.byKey(const Key('account-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('close-account-sheet')));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/home');
    for (final confirm in [false, true]) {
      await tester.tap(find.byKey(const Key('account-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sheet-logout')));
      await tester.pumpAndSettle();
      await tester.tap(
        confirm
            ? find.byKey(const Key('confirm-logout'))
            : find.text('Остаться'),
      );
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        confirm ? '/login' : '/home',
      );
    }
  });

  testWidgets('Account sheet supports small screens and large text', (
    tester,
  ) async {
    await launch(tester, '/home');
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.7;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-menu')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('sheet-theme-dark')));
    await tapVisible(tester, find.byKey(const Key('sheet-logout')));
    expect(find.text('Выйти из профиля?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reduced motion changes tabs without a timed slide', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await launch(tester, '/home');
    await tester.tap(find.text('Профиль').last);
    await tester.pump();
    await tester.pump();
    expect(
      tester
          .widget<PageView>(find.byKey(const Key('branch-pager')))
          .controller!
          .page,
      4,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
