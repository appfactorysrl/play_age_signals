import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'play_age_signals_platform_interface.dart';
import 'src/models.dart';

/// An implementation of [PlayAgeSignalsPlatform] that uses method channels.
class MethodChannelPlayAgeSignals extends PlayAgeSignalsPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('play_age_signals');

  @override
  Future<AgeSignalsResult> checkAgeSignals({AgeSignalsRequest? request}) async {
    // request is currently unused/empty
    final Map<dynamic, dynamic>? result =
        await methodChannel.invokeMapMethod('checkAgeSignals');
    
    if (result == null) {
      throw PlatformException(code: 'NULL_RESULT', message: 'Received null result from platform');
    }
    
    return AgeSignalsResult.fromMap(result);
  }

  @override
  Future<void> setTestMode(bool enabled) async {
    await methodChannel.invokeMethod('setTestMode', {'enabled': enabled});
  }

  @override
  Future<void> setMockResult(AgeSignalsResult result) async {
    final Map<String, dynamic> args = {
      'status': result.status.index, // Assuming enum index matches android/ios logic
      'ageLower': result.ageLower,
      'ageUpper': result.ageUpper,
      'mostRecentApprovalDate': result.mostRecentApprovalDate?.millisecondsSinceEpoch,
    };
    await methodChannel.invokeMethod('setMockResult', args);
  }
}
