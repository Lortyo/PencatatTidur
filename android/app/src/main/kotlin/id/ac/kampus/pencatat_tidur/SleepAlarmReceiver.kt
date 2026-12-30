package id.ac.kampus.pencatat_tidur

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.PowerManager

class SleepAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val wakeLock = pm.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            "pencatat_tidur:alarm_receiver",
        )
        wakeLock.acquire(10_000L)
        try {
            SleepAlarmManager.scheduleNextDayIfEnabled(context)
            SleepAlarmService.start(context)
        } finally {
            if (wakeLock.isHeld) {
                wakeLock.release()
            }
        }
    }
}
