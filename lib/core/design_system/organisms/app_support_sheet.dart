import 'package:diva_driver/core/config/di/injectable.dart';
import 'package:diva_driver/core/constants/app_constants.dart';
import 'package:diva_driver/core/constants/assets.dart';
import 'package:diva_driver/core/design_system/molecules/app_menu_group.dart';
import 'package:diva_driver/core/design_system/molecules/app_menu_row.dart';
import 'package:diva_driver/core/design_system/organisms/app_bottom_sheet.dart';
import 'package:diva_driver/core/design_system/organisms/app_status_sheet.dart';
import 'package:diva_driver/core/design_system/organisms/app_toast.dart';
import 'package:diva_driver/core/formatters/ltr_formatter.dart';
import 'package:diva_driver/core/services/call_service.dart';
import 'package:diva_driver/core/services/link_service.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:flutter/material.dart';

/// What the courier chose in [AppSupportSheet].
enum AppSupportAction { call, email }

/// "التواصل مع الدعم": shows [AppSupportSheet], then opens the dialer or the
/// mail app. Every "contact support" button in the app uses it.
Future<void> showAppSupportSheet(BuildContext context) async {
  final action = await showAppBottomSheet<AppSupportAction>(
    context: context,
    size: AppSheetSize.wrap,
    child: const AppSupportSheet(),
  );
  switch (action) {
    case AppSupportAction.call:
      final opened = await getIt<CallService>().call(AppConstants.supportPhone);
      if (!opened && context.mounted) {
        context.showToast(message: context.localizations.callFailed);
      }
    case AppSupportAction.email:
      final opened = await getIt<LinkService>().composeEmail(
        AppConstants.supportEmail,
      );
      if (!opened && context.mounted) {
        context.showToast(message: context.localizations.emailFailed);
      }
    case null:
      break;
  }
}

/// The support phone number and email. Pops with the chosen
/// [AppSupportAction], or null on cancel. Open it with
/// [showAppSupportSheet].
class AppSupportSheet extends StatelessWidget {
  const AppSupportSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return AppStatusSheet(
      title: context.localizations.contactSupport,
      subtitle: context.localizations.supportSheetSubtitle,
      content: AppMenuGroup(
        children: [
          AppMenuRow(
            iconAsset: Assets.vectorsIcSmartPhone20,
            title: context.localizations.supportCall,
            value: LtrFormatter.isolate(AppConstants.supportPhone),
            onTap: () => Navigator.of(context).pop(AppSupportAction.call),
          ),
          AppMenuRow(
            iconAsset: Assets.vectorsIcMail20,
            title: context.localizations.supportEmail,
            value: LtrFormatter.isolate(AppConstants.supportEmail),
            onTap: () => Navigator.of(context).pop(AppSupportAction.email),
          ),
        ],
      ),
      secondaryLabel: context.localizations.cancel,
      onSecondary: () => Navigator.of(context).pop(),
    );
  }
}
