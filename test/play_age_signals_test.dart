import 'package:flutter_test/flutter_test.dart';
import 'package:play_age_signals/play_age_signals.dart';
import 'package:play_age_signals/play_age_signals_platform_interface.dart';
import 'package:play_age_signals/play_age_signals_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockPlayAgeSignalsPlatform
    with MockPlatformInterfaceMixin
    implements PlayAgeSignalsPlatform {
  
  AgeSignalsResult? _mockResult;

  @override
  Future<AgeSignalsResult> checkAgeSignals({AgeSignalsRequest? request}) {
    return Future.value(_mockResult ?? AgeSignalsResult(status: AgeSignalsVerificationStatus.unknown));
  }

  @override
  Future<void> setTestMode(bool enabled) {
    return Future.value();
  }

  @override
  Future<void> setMockResult(AgeSignalsResult result) {
    _mockResult = result;
    return Future.value();
  }
}

void main() {
  final PlayAgeSignalsPlatform initialPlatform = PlayAgeSignalsPlatform.instance;

  test('$MethodChannelPlayAgeSignals is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelPlayAgeSignals>());
  });

  test('checkAgeSignals', () async {
    PlayAgeSignals playAgeSignalsPlugin = PlayAgeSignals();
    MockPlayAgeSignalsPlatform fakePlatform = MockPlayAgeSignalsPlatform();
    PlayAgeSignalsPlatform.instance = fakePlatform;
    
    // Set a mock result in the fake platform
    final expectedResult = AgeSignalsResult(status: AgeSignalsVerificationStatus.verified);
    await fakePlatform.setMockResult(expectedResult);

    final result = await playAgeSignalsPlugin.checkAgeSignals();
    expect(result.status, AgeSignalsVerificationStatus.verified);
  });
}
