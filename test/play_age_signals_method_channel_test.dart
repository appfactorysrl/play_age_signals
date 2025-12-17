import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_age_signals/play_age_signals_method_channel.dart';
import 'package:play_age_signals/src/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelPlayAgeSignals platform = MethodChannelPlayAgeSignals();
  const MethodChannel channel = MethodChannel('play_age_signals');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        return {'status': 1}; // Verified
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('checkAgeSignals', () async {
    final result = await platform.checkAgeSignals();
    expect(result.status, AgeSignalsVerificationStatus.verified);
  });
}
