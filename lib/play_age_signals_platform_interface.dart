import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'play_age_signals_method_channel.dart';
import 'src/models.dart';

abstract class PlayAgeSignalsPlatform extends PlatformInterface {
  /// Constructs a PlayAgeSignalsPlatform.
  PlayAgeSignalsPlatform() : super(token: _token);

  static final Object _token = Object();

  static PlayAgeSignalsPlatform _instance = MethodChannelPlayAgeSignals();

  /// The default instance of [PlayAgeSignalsPlatform] to use.
  ///
  /// Defaults to [MethodChannelPlayAgeSignals].
  static PlayAgeSignalsPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [PlayAgeSignalsPlatform] when
  /// they register themselves.
  static set instance(PlayAgeSignalsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }



  Future<AgeSignalsResult> checkAgeSignals({AgeSignalsRequest? request}) {
    throw UnimplementedError('checkAgeSignals() has not been implemented.');
  }

  Future<void> setTestMode(bool enabled) {
    throw UnimplementedError('setTestMode() has not been implemented.');
  }

  Future<void> setMockResult(AgeSignalsResult result) {
    throw UnimplementedError('setMockResult() has not been implemented.');
  }
}
