import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:limitless_code_template/core/config/di/injectable.dart';
import 'package:limitless_code_template/core/constants/app_constants.dart';
import 'package:limitless_code_template/core/constants/assets.dart';
import 'package:limitless_code_template/core/cubit/base_state.dart';
import 'package:limitless_code_template/core/cubit/locale_cubit.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_filled_button.dart';
import 'package:limitless_code_template/core/design_system/atoms/app_text.dart';
import 'package:limitless_code_template/core/design_system/molecules/app_radio_row.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_footer_bar.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_page_header.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_toast.dart';
import 'package:limitless_code_template/core/design_system/responsive.dart';
import 'package:limitless_code_template/core/design_system/tokens/app_insets.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/profile/presentation/bloc/language_cubit.dart';
import 'package:limitless_code_template/features/profile/presentation/bloc/language_state.dart';

/// Figma: Flow 07 · "اللغة". "حفظ" stays disabled until a different
/// language is picked; saving stores it on the server (`LanguageCubit`),
/// then switches the app (`LocaleCubit`) and goes back.
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  /// The picked language code; null until the courier taps a row.
  String? _selected;

  Future<void> _onStateChanged(
    BuildContext context,
    LanguageState state,
  ) async {
    switch (state.status) {
      case AppStatus.success:
        final code = state.languageCode;
        if (code != null) {
          await context.read<LocaleCubit>().setLocale(Locale(code));
        }
        if (context.mounted) context.pop();
      case AppStatus.failure:
        context.showToast(
          message: state.isOffline
              ? context.localizations.noInternetConnection
              : context.localizations.languageSaveError,
          iconAsset: state.isOffline ? Assets.vectorsIcWifiOff20 : null,
          bottomMargin: AppToast.aboveFooterMargin,
        );
      case AppStatus.initial:
      case AppStatus.loading:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LanguageCubit>(),
      child: BlocConsumer<LanguageCubit, LanguageState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: (context, state) =>
            unawaited(_onStateChanged(context, state)),
        builder: (context, state) {
          final current = context.watch<LocaleCubit>().state.languageCode;
          final selected = _selected ?? current;
          final canSave = selected != current;
          final isSaving = state.status == AppStatus.loading;

          return Scaffold(
            backgroundColor: context.colors.surfaceBg,
            body: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPageHeader(
                    title: context.localizations.profileLanguage,
                    subtitle: context.localizations.languageSubtitle,
                    onBack: () => context.pop(),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: AppInsets.symmetric(
                        horizontal: 20,
                        vertical: 24,
                      ),
                      child: Column(
                        spacing: 8.h,
                        children: [
                          AppRadioRow(
                            label: context.localizations.languageArabic,
                            selected: selected == AppConstants.arabic,
                            onTap: () =>
                                setState(() => _selected = AppConstants.arabic),
                          ),
                          AppRadioRow(
                            label: context.localizations.languageEnglish,
                            selected: selected == AppConstants.english,
                            onTap: () => setState(
                              () => _selected = AppConstants.english,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: AppFooterBar(
              child: AppFilledButton(
                isLoading: isSaving,
                onPressed: canSave
                    ? () => unawaited(
                        context.read<LanguageCubit>().save(selected),
                      )
                    : null,
                child: AppText(
                  context.localizations.save,
                  style: context.typography.subtitleM.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  color: canSave
                      ? context.colors.buttonPrimary.label
                      : context.colors.buttonDisabledLabel,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
