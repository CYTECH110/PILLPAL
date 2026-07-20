package com.example.medicine_re

import android.app.Activity
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

class AlarmActivity : Activity() {

    private var medicationId: Int = -1

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        showOverLockScreen()

        medicationId = intent.getIntExtra("medication_id", -1)
        val name = intent.getStringExtra("medication_name") ?: "your medication"
        val dosage = intent.getStringExtra("medication_dosage") ?: ""

        buildUi(name, dosage)
    }

    private fun showOverLockScreen() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD
            )
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }

    private fun buildUi(name: String, dosage: String) {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#0F8A73"))
            setPadding(64, 64, 64, 64)
        }

        val title = TextView(this).apply {
            text = "Time to take your medicine"
            textSize = 24f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
        }
        val nameView = TextView(this).apply {
            text = name
            textSize = 34f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(0, 32, 0, 8)
        }
        val dosageView = TextView(this).apply {
            text = dosage
            textSize = 20f
            setTextColor(Color.parseColor("#E0FFF7"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 64)
        }
        val takenButton = Button(this).apply {
            text = "TAKEN — Stop Alarm"
            textSize = 20f
            setPadding(32, 32, 32, 32)
            setOnClickListener { onTakenPressed() }
        }
        val snoozeButton = Button(this).apply {
            text = "Snooze 5 minutes"
            textSize = 18f
            setPadding(32, 24, 32, 24)
            setOnClickListener { onSnoozePressed() }
        }

        root.addView(title)
        root.addView(nameView)
        root.addView(dosageView)
        root.addView(takenButton)
        root.addView(
            snoozeButton,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = 32 }
        )

        setContentView(root)
    }

    private fun onTakenPressed() {
        stopAlarmService()
        val openApp = Intent(this, MainActivity::class.java).apply {
            putExtra("medication_id", medicationId)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        startActivity(openApp)
        finish()
    }

    private fun onSnoozePressed() {
        stopAlarmService()

        val hour = intent.getIntExtra("hour", -1)
        val minute = intent.getIntExtra("minute", -1)
        val name = intent.getStringExtra("medication_name") ?: ""
        val dosage = intent.getStringExtra("medication_dosage") ?: ""

        val alarmManager = getSystemService(ALARM_SERVICE) as AlarmManager
        val snoozeIntent = Intent(this, AlarmReceiver::class.java).apply {
            putExtra("medication_id", medicationId)
            putExtra("medication_name", name)
            putExtra("medication_dosage", dosage)
            putExtra("hour", hour)
            putExtra("minute", minute)
        }
        val pendingIntent = PendingIntent.getBroadcast(
            this, medicationId + 500000, snoozeIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val triggerAt = System.currentTimeMillis() + 5 * 60 * 1000
        alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pendingIntent)

        finish()
    }

    private fun stopAlarmService() {
        val stopIntent = Intent(this, AlarmForegroundService::class.java).apply {
            action = AlarmForegroundService.ACTION_STOP
        }
        startService(stopIntent)
    }
}