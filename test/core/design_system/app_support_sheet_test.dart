import 'package:diva_driver/core/constants/app_constants.dart';
import 'package:diva_driver/core/design_system/app_theme.dart';
import 'package:diva_driver/core/design_system/organisms/app_support_sheet.dart';
import 'package:diva_driver/core/design_system/responsive.dart';
import 'package:diva_driver/features/auth/presentation/widgets/login_footer.dart';
import 'package:diva_driver/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in ['ar', 'en']) {
    testWidgets('support sheet and privacy link ($language)', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var privacyTaps = 0;
      final strings = lookupAppLocalizations(Locale(language));

      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          builder: (context, child) => ResponsiveScope(child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              bottomNavigationBar: LoginFooter(
                label: 'open',
                isLoading: false,
                onPressed: () => showAppSupportSheet(context),
                onPrivacyPolicy: () => privacyTaps++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.textContaining(strings.privacyPolicy, findRichText: true),
      );
      expect(privacyTaps, 1);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.textContaining(AppConstants.supportPhone), findsOneWidget);
      expect(find.textContaining(AppConstants.supportEmail), findsOneWidget);

      await tester.tap(find.text(strings.cancel));
      await tester.pumpAndSettle();
      expect(find.byType(AppSupportSheet), findsNothing);
    });
  }
}
