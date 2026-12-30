package id.ac.kampus.pencatat_tidur

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class SleepAlarmBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        SleepAlarmManager.rescheduleIfEnabled(context)
    }
}
