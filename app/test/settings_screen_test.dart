import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linggaling_app/controllers/settings_controller.dart';
import 'package:linggaling_app/data/settings_store.dart';
import 'package:linggaling_app/theme/app_theme.dart';
import 'package:linggaling_app/views/settings_screen.dart';

void main() {
  testWidgets('changes and persists appearance, text size and motion',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = InMemorySettingsStore();
    final controller = SettingsController(store);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.light),
        home: SettingsScreen(controller: controller),
      ),
    );

    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(controller.settings.themeMode, ThemeMode.dark);
    expect(store.settings.themeMode, ThemeMode.dark);

    await tester.tap(find.text('150%'));
    await tester.pump();
    expect(controller.settings.textScale, 1.5);
    expect(store.settings.textScale, 1.5);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(controller.settings.reduceMotion, isTrue);
    expect(store.settings.reduceMotion, isTrue);
  });
}
