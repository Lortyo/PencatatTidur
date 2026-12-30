package id.ac.kampus.pencatat_tidur

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import java.util.Calendar

object SleepAlarmManager {
    private const val PREFS_NAME = "sleep_alarm_prefs"
    private const val KEY_ENABLED = "alarm_enabled"
    private const val KEY_HOUR = "alarm_hour"
    private const val KEY_MINUTE = "alarm_minute"
    private const val REQUEST_CODE = 1001
    private const val SNOOZE_REQUEST_CODE = 1002

    fun schedule(context: Context, hour: Int, minute: Int) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_ENABLED, true)
            .putInt(KEY_HOUR, hour)
            .putInt(KEY_MINUTE, minute)
            .apply()

        scheduleInternal(context, hour, minute, forceNextDay = false)
    }

    fun scheduleSnooze(context: Context, minutes: Int = 5) {
        val triggerAtMillis = System.currentTimeMillis() + minutes * 60_000L
        scheduleAt(context, triggerAtMillis, SNOOZE_REQUEST_CODE)
    }

    fun scheduleNextDayIfEnabled(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean(KEY_ENABLED, false)) return
        val hour = prefs.getInt(KEY_HOUR, 22)
        val minute = prefs.getInt(KEY_MINUTE, 0)
        scheduleInternal(context, hour, minute, forceNextDay = true)
    }

    fun rescheduleIfEnabled(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean(KEY_ENABLED, false)) return
        val hour = prefs.getInt(KEY_HOUR, 22)
        val minute = prefs.getInt(KEY_MINUTE, 0)
        scheduleInternal(context, hour, minute, forceNextDay = false)
    }

    fun cancel(context: Context) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_ENABLED, false)
            .apply()

        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarmManager.cancel(alarmPendingIntent(context, REQUEST_CODE))
        alarmManager.cancel(alarmPendingIntent(context, SNOOZE_REQUEST_CODE))
        SleepAlarmService.stop(context)
    }

    private fun scheduleInternal(
        context: Context,
        hour: Int,
        minute: Int,
        forceNextDay: Boolean,
    ) {
        val calendar = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, hour)
            set(Calendar.MINUTE, minute)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (forceNextDay || timeInMillis <= System.currentTimeMillis()) {
                add(Calendar.DAY_OF_YEAR, 1)
            }
        }
        scheduleAt(context, calendar.timeInMillis, REQUEST_CODE)
    }

    private fun scheduleAt(context: Context, triggerAtMillis: Long, requestCode: Int) {
        val showIntent = PendingIntent.getActivity(
            context,
            requestCode,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val info = AlarmManager.AlarmClockInfo(triggerAtMillis, showIntent)
        alarmManager.setAlarmClock(info, alarmPendingIntent(context, requestCode))
    }

    private fun alarmPendingIntent(context: Context, requestCode: Int): PendingIntent {
        val intent = Intent(context, SleepAlarmReceiver::class.java)
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
