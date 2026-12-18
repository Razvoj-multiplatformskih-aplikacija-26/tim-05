package rs.raf.erasmus.podsetnik_za_rok

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

class PodsetnikReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getStringExtra(ID) ?: return
        prikazi(context, id, intent.getStringExtra(NASLOV) ?: "", intent.getStringExtra(TEKST) ?: "")
    }

    companion object {
        const val ID = "id"
        const val NASLOV = "naslov"
        const val TEKST = "tekst"
        private const val KANAL = "rokovi_prijava"

        fun prikazi(context: Context, id: String, naslov: String, tekst: String) {
            val obavestenja = context.getSystemService(NotificationManager::class.java) ?: return
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                obavestenja.createNotificationChannel(
                    NotificationChannel(KANAL, "Rokovi prijava", NotificationManager.IMPORTANCE_DEFAULT),
                )
            }
            val otvori = context.packageManager.getLaunchIntentForPackage(context.packageName)?.let {
                PendingIntent.getActivity(context, id.hashCode(), it, PendingIntent.FLAG_IMMUTABLE)
            }
            val graditelj = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, KANAL)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context)
            }
            val obavestenje = graditelj
                .setSmallIcon(context.applicationInfo.icon)
                .setContentTitle(naslov)
                .setContentText(tekst)
                .setStyle(Notification.BigTextStyle().bigText(tekst))
                .setContentIntent(otvori)
                .setAutoCancel(true)
                .build()
            obavestenja.notify(id.hashCode(), obavestenje)
        }
    }
}
