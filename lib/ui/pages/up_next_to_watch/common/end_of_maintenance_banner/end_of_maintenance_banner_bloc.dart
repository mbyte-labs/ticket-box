import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ticketbox/database/key_value_store/key_value_store.dart';
import 'package:ticketbox/database/key_value_store/keys/up_next_to_watch_properties_key.dart';
import 'package:ticketbox/ui/pages/up_next_to_watch/common/end_of_maintenance_banner/end_of_maintenance_banner_state.dart';

/// Decides whether the up-next dashboard shows the "Ticket Box is no longer maintained" notice.
///
/// Tapping the notice hides it for [hiddenFor]; after that it comes back, and the next tap hides
/// it for another week. It can never be turned off for good.
class EndOfMaintenanceBannerBloc extends Cubit<EndOfMaintenanceBannerState> {
  static const hiddenFor = Duration(days: 7);

  final DateTime Function() _now;

  EndOfMaintenanceBannerBloc({DateTime Function()? now}) : _now = now ?? DateTime.now, super(const EndOfMaintenanceBannerState());

  /// (Re-)evaluates visibility. Called on page init, so the notice returns the first time
  /// Up Next opens once the week has passed.
  Future<void> refresh() async {
    final tappedAtMs = await KeyValueStore.instance().getInt(UpNextToWatchPropertiesKeys.endOfMaintenanceBannerTappedAtMs);
    if (tappedAtMs == null) {
      _emitVisible(true);
      return;
    }
    final sinceTap = _now().difference(DateTime.fromMillisecondsSinceEpoch(tappedAtMs));
    // A negative difference means the device clock was moved back past the tap; show the notice
    // rather than hide it for an unknown time.
    _emitVisible(sinceTap.isNegative || sinceTap >= hiddenFor);
  }

  /// Hides the notice from now until [hiddenFor] has passed.
  Future<void> hideForAWeek() async {
    _emitVisible(false);
    await KeyValueStore.instance().setInt(UpNextToWatchPropertiesKeys.endOfMaintenanceBannerTappedAtMs, _now().millisecondsSinceEpoch);
  }

  void _emitVisible(bool visible) {
    if (isClosed) {
      return;
    }
    emit(state.copyWith(visible: visible));
  }
}
