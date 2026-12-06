import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:limitless_code_template/core/config/di/injectable.dart';
import 'package:limitless_code_template/core/cubit/base_state.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_load_error_view.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_page_header.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_toast.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/deli/presentation/bloc/deli_cubit.dart';
import 'package:limitless_code_template/features/deli/presentation/bloc/deli_state.dart';
import 'package:limitless_code_template/features/deli/presentation/widgets/deli_skeleton.dart';

/// Deli.
///
/// Rules: no helper methods or private widgets here. Every piece of UI is a
/// public `Deli…` widget in `presentation/widgets/`. Read
/// `context.colors` / `context.typography` / `context.localizations`
/// inline. Inner full-screen screens pass `onBack: () => context.pop()`.
class DeliScreen extends StatefulWidget {
  const DeliScreen({super.key});

  @override
  State<DeliScreen> createState() => _DeliScreenState();
}

class _DeliScreenState extends State<DeliScreen> {
  final DeliCubit _cubit = getIt<DeliCubit>();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.getDeli());
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<DeliCubit, DeliState>(
        builder: (context, state) {
          final data = state.deli;

          return Scaffold(
            backgroundColor: context.colors.surfaceBg,
            body: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // NOTE: add the title to the .arb files and use
                  // context.localizations here.
                  const AppPageHeader(title: 'Deli'),
                  Expanded(
                    child: data == null
                        ? state.status == AppStatus.failure
                              ? AppLoadErrorView(
                                  isOffline: state.isOffline,
                                  onRetry: () => unawaited(_cubit.getDeli()),
                                  onContactSupport: () => context.showToast(
                                    message: context.localizations.comingSoon,
                                  ),
                                )
                              : const DeliSkeleton()
                        // NOTE: compose the content widgets here.
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
