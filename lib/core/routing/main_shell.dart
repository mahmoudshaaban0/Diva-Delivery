import 'dart:async';

import 'package:diva_driver/core/config/di/injectable.dart';
import 'package:diva_driver/core/constants/assets.dart';
import 'package:diva_driver/core/design_system/atoms/app_svg_icon.dart';
import 'package:diva_driver/core/design_system/organisms/app_bottom_nav.dart';
import 'package:diva_driver/core/notifications/notification_service.dart';
import 'package:diva_driver/core/utility/extensions.dart';
import 'package:diva_driver/features/notifications/presentation/bloc/notifications_cubit.dart';
import 'package:diva_driver/features/notifications/presentation/widgets/notifications_push_listener.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

/// The Home · Orders · Profile tab shell (`persistent_bottom_nav_bar_v2`
/// with go_router). Built by the `StatefulShellRoute.indexedStack` in
/// `AppRouter`; each tab is a `StatefulShellBranch`, so every tab keeps its
/// own navigation stack and state while switching.
///
/// The tab order here must match the branch order in `AppRouter`.
class MainShell extends StatefulWidget {
  const MainShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    // Asked once the courier is signed in and past onboarding. The system
    // dialog shows only the first time; later calls return the saved answer.
    unawaited(NotificationService().requestPermission());
  }

  @override
  Widget build(BuildContext context) {
    // One NotificationsCubit for the signed-in app: the home bell's dot,
    // the notifications screen and the in-app banner share it.
    return BlocProvider.value(
      value: getIt<NotificationsCubit>(),
      child: NotificationsPushListener(
        child: PersistentTabView.router(
          navigationShell: widget.navigationShell,
          backgroundColor: context.colors.surfaceBg,
          navBarBuilder: (navBarConfig) =>
              AppBottomNav(navBarConfig: navBarConfig),
          tabs: [
            PersistentRouterTabConfig(
              item: AppBottomNav.item(
                context,
                title: context.localizations.navHome,
                icon: const AppSvgIcon(Assets.vectorsIcHomeSolid24, size: 24),
              ),
            ),
            PersistentRouterTabConfig(
              item: AppBottomNav.item(
                context,
                title: context.localizations.navOrders,
                icon: const AppSvgIcon(
                  Assets.vectorsIcPackageSolid24,
                  size: 24,
                ),
                inactiveIcon: const AppSvgIcon(
                  Assets.vectorsIcPackage24,
                  size: 24,
                ),
              ),
            ),
            PersistentRouterTabConfig(
              item: AppBottomNav.item(
                context,
                title: context.localizations.navProfile,
                icon: const AppSvgIcon(Assets.vectorsIcUserSolid24, size: 24),
                inactiveIcon: const AppSvgIcon(
                  Assets.vectorsIcUser24,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
