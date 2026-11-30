import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketbox/service/screen_size_util.dart';
import 'package:ticketbox/ui/pages/up_next_to_watch/common/end_of_maintenance_banner/end_of_maintenance_banner_bloc.dart';
import 'package:ticketbox/ui/pages/up_next_to_watch/common/end_of_maintenance_banner/end_of_maintenance_banner_state.dart';
import 'package:ticketbox/ui/routes.dart';
import 'package:ticketbox/ui/theme/theme_colors.dart';

/// The "Ticket Box is no longer maintained" notice on the up-next dashboard.
///
/// Tapping opens the page that explains the move to Sofalog and hides the notice for a week
/// ([EndOfMaintenanceBannerBloc.hideForAWeek]); it has no close button and cannot be turned off
/// for good. Renders nothing while [EndOfMaintenanceBannerState.visible] is false.
class EndOfMaintenanceBanner extends StatelessWidget {
  const EndOfMaintenanceBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EndOfMaintenanceBannerBloc, EndOfMaintenanceBannerState>(
      buildWhen: (previous, current) => previous.visible != current.visible,
      builder: (context, state) => state.visible ? const _Notice() : const SizedBox.shrink(),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice();

  void _open(BuildContext context) {
    final bloc = context.read<EndOfMaintenanceBannerBloc>();
    unawaited(context.pushNamed(Routes.sofalog));
    unawaited(bloc.hideForAWeek());
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(ScreenSizeUtil.calculateSize(16));

    return Padding(
      padding: ScreenSizeUtil.fromLTRB(12, 12, 12, 0),
      child: Material(
        color: ThemeColors.warning.withValues(alpha: 0.08),
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => _open(context),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: ThemeColors.warning.withValues(alpha: 0.45)),
            ),
            child: Padding(
              padding: ScreenSizeUtil.fromLTRB(12, 10, 8, 10),
              child: Row(
                children: [
                  Icon(Icons.campaign_outlined, size: ScreenSizeUtil.calculateSize(20), color: ThemeColors.warning),
                  SizedBox(width: ScreenSizeUtil.calculateSize(10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'TICKET BOX IS NO LONGER MAINTAINED',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: ThemeColors.warning),
                        ),
                        SizedBox(height: ScreenSizeUtil.calculateSize(2)),
                        Text(
                          'It continues as Sofalog. Tap to see how to move.',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: colorScheme.onSurface),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, size: ScreenSizeUtil.calculateSize(22), color: colorScheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
