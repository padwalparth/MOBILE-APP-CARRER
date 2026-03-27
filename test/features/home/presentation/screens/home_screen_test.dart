import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_career_guide/features/home/presentation/screens/home_screen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  testWidgets('HomeScreen displays greeting and quick actions', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: [Locale('en')],
          home: HomeScreen(),
        ),
      ),
    );

    // Verify that the greeting is present
    expect(find.textContaining('Good Morning'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);

    // Verify Quick Action Buttons
    expect(find.text('Directory'), findsOneWidget);
    expect(find.text('Roadmap'), findsOneWidget);
    expect(find.text('AI Bot'), findsOneWidget);
  });
}
