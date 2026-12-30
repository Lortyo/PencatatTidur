package id.ac.kampus.pencatat_tidur

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "id.ac.kampus.pencatat_tidur/alarm"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "schedule" -> {
                        val hour = call.argument<Int>("hour") ?: 22
                        val minute = call.argument<Int>("minute") ?: 0
                        SleepAlarmManager.schedule(this, hour, minute)
                        result.success(true)
                    }
                    "cancel" -> {
                        SleepAlarmManager.cancel(this)
                        result.success(true)
                    }
                    "stopAlarm" -> {
                        SleepAlarmService.stop(this)
                        result.success(true)
                    }
                    "isRinging" -> {
                        result.success(SleepAlarmService.isRinging)
                    }
                    "testAlarm" -> {
                        SleepAlarmService.start(this)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
