package com.example.medicine_re

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.content.ContextCompat
import java.util.Calendar

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra("medication_id", -1)
        val name = intent.getStringExtra("medication_name") ?: ""
        val dosage = intent.getStringExtra("medication_dosage") ?: ""
        val hour = intent.getIntExtra("hour", 0)
        val minute = intent.getIntExtra("minute", 0)

        if (id == -1) return

        val serviceIntent = Intent(context, AlarmForegroundService::class.java).apply {
            putExtra("medication_id", id)
            putExtra("medication_name", name)
            putExtra("medication_dosage", dosage)
            putExtra("hour", hour)
            putExtra("minute", minute)
        }
        ContextCompat.startForegroundService(context, serviceIntent)

        rescheduleForTomorrow(context, id, name, dosage, hour, minute)
    }

    private fun rescheduleForTomorrow(
        context: Context, id: Int, name: String, dosage: String, hour: Int, minute: Int
    ) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            putExtra("medication_id", id)
            putExtra("medication_name", name)
            putExtra("medication_dosage", dosage)
            putExtra("hour", hour)
            putExtra("minute", minute)
        }
        val pendingIntent = PendingIntent.getBroadcast(
            context, id, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val trigger = Calendar.getInstance()
        trigger.set(Calendar.HOUR_OF_DAY, hour)
        trigger.set(Calendar.MINUTE, minute)
        trigger.set(Calendar.SECOND, 0)
        trigger.set(Calendar.MILLISECOND, 0)
        trigger.add(Calendar.DAY_OF_MONTH, 1)

        alarmManager.setExactAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP, trigger.timeInMillis, pendingIntent
        )
    }
}