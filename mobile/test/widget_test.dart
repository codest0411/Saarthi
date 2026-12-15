import 'package:core_data/core_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saarthi_app/src/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Splash advances to Consent and completes into Home cockpit', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const SaarthiApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('SAARTHI'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pumpAndSettle();
    expect(find.text('Privacy & Offline First'), findsOneWidget);

    await tester.tap(find.text('Save & Open Saarthi'));
    await tester.pumpAndSettle();

    expect(find.text('SHIFT COCKPIT'), findsOneWidget);
    expect(find.text('Next Recommended Action'), findsOneWidget);
    expect(find.text('Vehicle Health (EchoGuard)'), findsOneWidget);

    await tester.tap(find.text('Khata'));
    await tester.pumpAndSettle();
    expect(find.text('Parse'), findsOneWidget);
    expect(find.text('Udhaar / Dues Tracker'), findsOneWidget);
  });
}
