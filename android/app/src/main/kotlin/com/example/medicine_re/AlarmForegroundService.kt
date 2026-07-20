package com.example.medicine_re

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.speech.tts.TextToSpeech
import androidx.core.app.NotificationCompat
import java.util.Locale

class AlarmForegroundService : Service() {

    private var vibrator: Vibrator? = null
    private var tts: TextToSpeech? = null
    private val handler = Handler(Looper.getMainLooper())
    private var speaking = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopEverything()
            stopSelf()
            return START_NOT_STICKY
        }

        val id = intent?.getIntExtra("medication_id", -1) ?: -1
        val name = intent?.getStringExtra("medication_name") ?: "your medication"
        val dosage = intent?.getStringExtra("medication_dosage") ?: ""
        val hour = intent?.getIntExtra("hour", -1) ?: -1
        val minute = intent?.getIntExtra("minute", -1) ?: -1

        startForeground(NOTIF_ID, buildNotification(id, name, dosage, hour, minute))
        startVibrating()
        startSpeaking(name)

        handler.postDelayed({ stopEverything(); stopSelf() }, 60_000)

        return START_STICKY
    }

    private fun buildNotification(
        id: Int, name: String, dosage: String, hour: Int, minute: Int
    ): android.app.Notification {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID, "Medication Alarms", NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Full-screen medication reminder alarms"
                enableVibration(false)
                setSound(null, null)
            }
            manager.createNotificationChannel(channel)
        }

        val fullScreenIntent = Intent(this, AlarmActivity::class.java).apply {
            putExtra("medication_id", id)
            putExtra("medication_name", name)
            putExtra("medication_dosage", dosage)
            putExtra("hour", hour)
            putExtra("minute", minute)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_EXCLUDE_FROM_RECENTS
        }
        val fullScreenPendingIntent = PendingIntent.getActivity(
            this, id, fullScreenIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("Time to take $name")
            .setContentText(dosage)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setFullScreenIntent(fullScreenPendingIntent, true)
            .setContentIntent(fullScreenPendingIntent)
            .setOngoing(true)
            .setAutoCancel(false)
            .build()
    }

    private fun startVibrating() {
        vibrator = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        val pattern = longArrayOf(0, 1000, 500)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator?.vibrate(VibrationEffect.createWaveform(pattern, 0))
        } else {
            @Suppress("DEPRECATION")
            vibrator?.vibrate(pattern, 0)
        }
    }

    private fun startSpeaking(name: String) {
        speaking = true
        tts = TextToSpeech(this) { status ->
            if (status == TextToSpeech.SUCCESS) {
                tts?.language = Locale.US
                speakLoop(name)
            }
        }
    }

    private fun speakLoop(name: String) {
        if (!speaking) return
        tts?.speak(
            "It's time to take your medicine, $name",
            TextToSpeech.QUEUE_FLUSH, null, "alarm_tts"
        )
        handler.postDelayed({ speakLoop(name) }, 4000)
    }

    private fun stopEverything() {
        speaking = false
        handler.removeCallbacksAndMessages(null)
        vibrator?.cancel()
        tts?.stop()
        tts?.shutdown()
        tts = null
    }

    override fun onDestroy() {
        stopEverything()
        super.onDestroy()
    }

    companion object {
        const val ACTION_STOP = "com.example.medicine_re.ACTION_STOP_ALARM"
        private const val CHANNEL_ID = "medication_alarm_channel"
        private const val NOTIF_ID = 9001
    }
}