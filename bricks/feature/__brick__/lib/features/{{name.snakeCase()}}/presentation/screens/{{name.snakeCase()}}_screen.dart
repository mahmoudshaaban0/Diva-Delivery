import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:limitless_code_template/core/config/di/injectable.dart';
import 'package:limitless_code_template/core/cubit/base_state.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_load_error_view.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_page_header.dart';
import 'package:limitless_code_template/core/design_system/organisms/app_toast.dart';
import 'package:limitless_code_template/core/utility/extensions.dart';
import 'package:limitless_code_template/features/{{name.snakeCase()}}/presentation/bloc/{{name.snakeCase()}}_cubit.dart';
import 'package:limitless_code_template/features/{{name.snakeCase()}}/presentation/bloc/{{name.snakeCase()}}_state.dart';
import 'package:limitless_code_template/features/{{name.snakeCase()}}/presentation/widgets/{{name.snakeCase()}}_skeleton.dart';

/// {{name.titleCase()}}.
///
/// Rules: no helper methods or private widgets here. Every piece of UI is a
/// public `{{name.pascalCase()}}…` widget in `presentation/widgets/`. Read
/// `context.colors` / `context.typography` / `context.localizations`
/// inline. Inner full-screen screens pass `onBack: () => context.pop()`.
class {{name.pascalCase()}}Screen extends StatefulWidget {
  const {{name.pascalCase()}}Screen({super.key});

  @override
  State<{{name.pascalCase()}}Screen> createState() =>
      _{{name.pascalCase()}}ScreenState();
}

class _{{name.pascalCase()}}ScreenState extends State<{{name.pascalCase()}}Screen> {
  final {{name.pascalCase()}}Cubit _cubit = getIt<{{name.pascalCase()}}Cubit>();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.get{{name.pascalCase()}}());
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
      child: BlocBuilder<{{name.pascalCase()}}Cubit, {{name.pascalCase()}}State>(
        builder: (context, state) {
          final data = state.{{name.camelCase()}};

          return Scaffold(
            backgroundColor: context.colors.surfaceBg,
            body: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // NOTE: add the title to the .arb files and use
                  // context.localizations here.
                  const AppPageHeader(title: '{{name.titleCase()}}'),
                  Expanded(
                    child: data == null
                        ? state.status == AppStatus.failure
                              ? AppLoadErrorView(
                                  isOffline: state.isOffline,
                                  onRetry: () =>
                                      unawaited(_cubit.get{{name.pascalCase()}}()),
                                  onContactSupport: () => context.showToast(
                                    message: context.localizations.comingSoon,
                                  ),
                                )
                              : const {{name.pascalCase()}}Skeleton()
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
