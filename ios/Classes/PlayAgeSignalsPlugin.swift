import Flutter
import UIKit
import FamilyControls

public class PlayAgeSignalsPlugin: NSObject, FlutterPlugin {
    private var isTestMode = false
    private var mockResult: [String: Any?]?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "play_age_signals", binaryMessenger: registrar.messenger())
        let instance = PlayAgeSignalsPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "checkAgeSignals":
            handleCheckAgeSignals(result: result)
        case "setTestMode":
            handleSetTestMode(call, result: result)
        case "setMockResult":
            handleSetMockResult(call, result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func handleCheckAgeSignals(result: @escaping FlutterResult) {
        if isTestMode {
            if let mock = mockResult {
                result(mock)
            } else {
                result([
                    "status": 0, // UNKNOWN
                    "ageLower": nil,
                    "ageUpper": nil
                ])
            }
            return
        }
        
        // Use AuthorizationCenter as a proxy for 'Supervised' status.
        // If authorized (approved), we assume the device is under supervision of some sort (Family Controls).
        if #available(iOS 15.0, *) {
            let status = AuthorizationCenter.shared.authorizationStatus
            switch status {
            case .approved:
                 result([
                    "status": 2, // SUPERVISED
                    "ageLower": nil,
                    "ageUpper": nil
                ])
            case .denied, .notDetermined:
                 // Request authorization if needed? API usually requires explicit interaction or is notDetermined initially.
                 // For now, if not approved, we return UNKNOWN or equivalent.
                 // We could return UNKNOWN (0) or maybe a specific not-verified status.
                 result([
                    "status": 0, // UNKNOWN
                    "ageLower": nil,
                    "ageUpper": nil
                ])
            @unknown default:
                 result([
                    "status": 0, // UNKNOWN
                    "ageLower": nil,
                    "ageUpper": nil
                ])
            }
        } else {
            // Fallback for older iOS versions
            result([
                "status": 0, // UNKNOWN
                "ageLower": nil,
                "ageUpper": nil
            ])
        }
    }

    private func handleSetTestMode(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if let args = call.arguments as? [String: Any], let enabled = args["enabled"] as? Bool {
            isTestMode = enabled
            if !enabled {
                mockResult = nil
            }
            result(nil)
        } else {
            result(FlutterError(code: "INVALID_ARGUMENT", message: "enabled argument missing", details: nil))
        }
    }

    private func handleSetMockResult(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if !isTestMode {
            result(FlutterError(code: "TEST_MODE_ERROR", message: "Test mode is not enabled", details: nil))
            return
        }

        if let args = call.arguments as? [String: Any] {
            var map: [String: Any?] = [:]
            
            map["status"] = args["status"] ?? 0
            map["ageLower"] = args["ageLower"]
            map["ageUpper"] = args["ageUpper"]
            
            mockResult = map
            result(nil)
        } else {
             result(FlutterError(code: "INVALID_ARGUMENT", message: "arguments missing", details: nil))
        }
    }
}
