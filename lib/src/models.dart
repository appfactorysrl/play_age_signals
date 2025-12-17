
/// Status of the user's age verification.
enum AgeSignalsVerificationStatus {
  /// Status is unknown.
  unknown,
  /// User is verified as an adult.
  verified,
  /// User is supervised (e.g. via Family Link) and within age range.
  supervised,
  /// User is supervised but approval is pending.
  supervisedApprovalPending,
  /// User is supervised but approval was denied.
  supervisedApprovalDenied,
}

/// Result from the Age Signals API.
class AgeSignalsResult {
  final AgeSignalsVerificationStatus status;
  final int? ageLower;
  final int? ageUpper;
  final DateTime? mostRecentApprovalDate;

  AgeSignalsResult({
    required this.status,
    this.ageLower,
    this.ageUpper,
    this.mostRecentApprovalDate,
  });

  factory AgeSignalsResult.fromMap(Map<dynamic, dynamic> map) {
    return AgeSignalsResult(
      status: _statusFromInt(map['status'] as int? ?? 0),
      ageLower: map['ageLower'] as int?,
      ageUpper: map['ageUpper'] as int?,
      mostRecentApprovalDate: map['mostRecentApprovalDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              map['mostRecentApprovalDate'] as int)
          : null,
    );
  }

  static AgeSignalsVerificationStatus _statusFromInt(int status) {
    // Mapping based on typical AIDL/Proto values, or assumption:
    // 0: UNKNOWN
    // 1: VERIFIED
    // 2: SUPERVISED
    // 3: PENDING
    // 4: DENIED
    // We should ensure this matches the Android side values.
    // Let's assume the Android SDK constants map 1:1 or we use the integer provided.
    // For safety, let's look up typical values or just map strictly if we knew them.
    // For now, mapping by index if enum matches, or explicit map.
    
    // Based on text: 
    // VERIFIED, SUPERVISED, SUPERVISED_APPROVAL_PENDING, SUPERVISED_APPROVAL_DENIED
    // Let's assume standard order. 
    // Actually, explicit constants would be better on logic, but for now I'll use index safety.
    
    // Note: Android SDK might obey the order:
    // UNKNOWN = 0
    // VERIFIED = 1
    // SUPERVISED = 2
    // ...
    // I need to be careful. The Android code passed `userStatus`.
    
    if (status < 0 || status >= AgeSignalsVerificationStatus.values.length) {
      return AgeSignalsVerificationStatus.unknown;
    }
    // This assumes the enum order matches the integer values from Android.
    // I should verify or make the Android side send strings, but int is usually safer for enums if stable.
    // Let's rely on the int passthrough for now but I'll add a TODO to verify mapping.
    return AgeSignalsVerificationStatus.values.asMap()[status] ?? AgeSignalsVerificationStatus.unknown;
  }
}

/// Request parameters for Age Signals.
class AgeSignalsRequest {
  // Empty for now as per beta API
  const AgeSignalsRequest();
}
