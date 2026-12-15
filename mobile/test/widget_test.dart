import 'package:core_data/core_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saarthi_app/src/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Consent screen completes onboarding and opens Home cockpit', (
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

    await tester.pumpAndSettle();
    expect(find.text('Privacy & Offline First'), findsOneWidget);

    await tester.tap(find.text('Save & Open Saarthi'));
    await tester.pumpAndSettle();

    expect(find.text('Next Recommended Action'), findsOneWidget);
    expect(find.text('Vehicle Health (EchoGuard)'), findsOneWidget);
    expect(find.text('Road Wear Score (RoadSense)'), findsOneWidget);
  });
}
