
import 'play_age_signals_platform_interface.dart';

import 'play_age_signals_platform_interface.dart';
import 'src/models.dart';

export 'src/models.dart';

class PlayAgeSignals {
  Future<AgeSignalsResult> checkAgeSignals({AgeSignalsRequest? request}) {
    return PlayAgeSignalsPlatform.instance.checkAgeSignals(request: request);
  }
  
  /// Enables or disables test mode.
  /// 
  /// In test mode, the plugin uses a fake manager (on Android) or mock implementation (on iOS).
  Future<void> setTestMode(bool enabled) {
    return PlayAgeSignalsPlatform.instance.setTestMode(enabled);
  }

  /// Sets the result to be returned by [checkAgeSignals] when in test mode.
  Future<void> setMockResult(AgeSignalsResult result) {
    return PlayAgeSignalsPlatform.instance.setMockResult(result);
  }
}
