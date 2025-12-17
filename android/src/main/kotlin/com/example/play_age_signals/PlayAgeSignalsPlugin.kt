package com.example.play_age_signals

import android.content.Context
import com.google.android.gms.tasks.Task
import com.google.android.play.agesignals.AgeSignalsManager
import com.google.android.play.agesignals.AgeSignalsManagerFactory
import com.google.android.play.agesignals.AgeSignalsRequest
import com.google.android.play.agesignals.AgeSignalsResult
// import com.google.android.play.agesignals.AgeSignalsVerificationStatus // VerificationStatus might be inside Result or different package?
// Let's assume it is accessible or we use int values if unresolved.
// Search suggests it might be `com.google.android.play.agesignals.core.AgeSignalsVerificationStatus` or similar.
// But for now, let's fix the factory and method calls.
import com.google.android.play.agesignals.testing.FakeAgeSignalsManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.time.ZoneId
import java.time.format.DateTimeFormatter

/** PlayAgeSignalsPlugin */
class PlayAgeSignalsPlugin :
    FlutterPlugin,
    MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private lateinit var ageSignalsManager: AgeSignalsManager
    private var isTestMode = false
    private var fakeManager: FakeAgeSignalsManager? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "play_age_signals")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
        // Fix: Use Factory
        ageSignalsManager = AgeSignalsManagerFactory.create(context)
    }

    override fun onMethodCall(
        call: MethodCall,
        result: Result
    ) {
        when (call.method) {
            "checkAgeSignals" -> handleCheckAgeSignals(result)
            "setTestMode" -> handleSetTestMode(call, result)
            "setMockResult" -> handleSetMockResult(call, result)
            else -> result.notImplemented()
        }
    }

    private fun handleCheckAgeSignals(result: Result) {
        // Fix: FakeAgeSignalsManager constructor might need context or be different?
        // Documentation says new FakeAgeSignalsManager(context) or just new FakeAgeSignalsManager().
        // Previous error didn't complain about FakeAgeSignalsManager constructor, only imports?
        // Wait, error said `Unresolved reference 'FakeAgeSignalsManager'`.
        // If it's unresolved, checking constructor is secondary.
        // Assuming import `com.google.android.play.agesignals.testing.FakeAgeSignalsManager` is correct.
        
        val manager = if (isTestMode) fakeManager ?: FakeAgeSignalsManager() else ageSignalsManager
        if (isTestMode && fakeManager == null) {
            fakeManager = manager as FakeAgeSignalsManager
        }

        val request = AgeSignalsRequest.builder().build()
        val task: Task<AgeSignalsResult> = manager.checkAgeSignals(request)

        task.addOnSuccessListener { ageSignalsResult ->
            result.success(ageSignalsResultToMap(ageSignalsResult))
        }.addOnFailureListener { exception ->
            result.error("AGE_SIGNALS_ERROR", exception.message, null)
        }
    }

    private fun handleSetTestMode(call: MethodCall, result: Result) {
        isTestMode = call.argument<Boolean>("enabled") ?: false
        if (isTestMode) {
             // Fix: Constructor arg or factory?
            fakeManager = FakeAgeSignalsManager()
        } else {
            fakeManager = null
        }
        result.success(null)
    }

    private fun handleSetMockResult(call: MethodCall, result: Result) {
        if (!isTestMode || fakeManager == null) {
            result.error("TEST_MODE_ERROR", "Test mode is not enabled", null)
            return
        }

        // Fix: Unresolved AgeSignalsVerificationStatus.
        // If it's unresolved, use int directly or find correct import.
        // Warning: using 0 for UNKNOWN fallback.
        val statusInt = call.argument<Int>("status") ?: 0 
        val ageLower = call.argument<Int>("ageLower")
        val ageUpper = call.argument<Int>("ageUpper")
        
        val builder = AgeSignalsResult.builder()
            .setUserStatus(statusInt)
        
        if (ageLower != null) builder.setAgeLower(ageLower)
        if (ageUpper != null) builder.setAgeUpper(ageUpper)
        
        fakeManager!!.setNextAgeSignalsResult(builder.build())
        result.success(null)
    }

    private fun ageSignalsResultToMap(result: AgeSignalsResult): Map<String, Any?> {
        val map = mutableMapOf<String, Any?>()
        // Fix: call as methods
        map["status"] = result.userStatus()
        map["ageLower"] = result.ageLower()
        map["ageUpper"] = result.ageUpper()
        
        result.mostRecentApprovalDate()?.let { date ->
            map["mostRecentApprovalDate"] = date.time
        }
        
        return map
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
