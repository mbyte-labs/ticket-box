import 'package:freezed_annotation/freezed_annotation.dart';

part 'end_of_maintenance_banner_state.freezed.dart';

@freezed
abstract class EndOfMaintenanceBannerState with _$EndOfMaintenanceBannerState {
  const factory EndOfMaintenanceBannerState({
    /// Whether the "no longer maintained" notice should be on screen. Starts hidden so the
    /// notice never flashes while [EndOfMaintenanceBannerBloc.refresh] reads the preference.
    @Default(false) bool visible,
  }) = _EndOfMaintenanceBannerState;
}
