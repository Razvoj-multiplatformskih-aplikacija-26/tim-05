package rs.raf.erasmus.podsetnik_za_rok

import android.app.Activity
import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry

class PodsetnikZaRokPlugin : FlutterPlugin, ActivityAware, PodsetnikApi, PluginRegistry.RequestPermissionsResultListener {
    private lateinit var context: Context
    private var activity: Activity? = null
    private var aktivnost: ActivityPluginBinding? = null

    private var cekaDozvolu: ((Boolean) -> Unit)? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        PodsetnikApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        PodsetnikApi.setUp(binding.binaryMessenger, null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        aktivnost = binding
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onDetachedFromActivity() {
        aktivnost?.removeRequestPermissionsResultListener(this)
        aktivnost = null
        activity = null
    }

    override fun zakazi(poruka: PorukaPodsetnika, callback: (Result<OdgovorPlatforme>) -> Unit) {
        val trebaDozvola = Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(DOZVOLA) != PackageManager.PERMISSION_GRANTED
        if (!trebaDozvola) {
            callback(Result.success(zakaziSada(poruka)))
            return
        }
        val trenutna = activity
        if (trenutna == null || cekaDozvolu != null) {
            callback(Result.success(OdgovorPlatforme.DOZVOLA_ODBIJENA))
            return
        }
        cekaDozvolu = { dozvoljeno ->
            callback(Result.success(if (dozvoljeno) zakaziSada(poruka) else OdgovorPlatforme.DOZVOLA_ODBIJENA))
        }
        trenutna.requestPermissions(arrayOf(DOZVOLA), KOD_DOZVOLE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != KOD_DOZVOLE) return false
        val nastavak = cekaDozvolu ?: return true
        cekaDozvolu = null
        nastavak(grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED)
        return true
    }

    private fun zakaziSada(poruka: PorukaPodsetnika): OdgovorPlatforme {
        val obavestenja = context.getSystemService(NotificationManager::class.java)
            ?: return OdgovorPlatforme.NIJE_PODRZANO
        if (!obavestenja.areNotificationsEnabled()) return OdgovorPlatforme.DOZVOLA_ODBIJENA
        if (poruka.kadaMs <= System.currentTimeMillis()) {
            PodsetnikReceiver.prikazi(context, poruka.id, poruka.naslov, poruka.tekst)
            return OdgovorPlatforme.ZAKAZAN
        }
        val alarmi = context.getSystemService(AlarmManager::class.java) ?: return OdgovorPlatforme.NIJE_PODRZANO
        val namera = Intent(context, PodsetnikReceiver::class.java)
            .putExtra(PodsetnikReceiver.ID, poruka.id)
            .putExtra(PodsetnikReceiver.NASLOV, poruka.naslov)
            .putExtra(PodsetnikReceiver.TEKST, poruka.tekst)
        val naAlarm = PendingIntent.getBroadcast(
            context,
            poruka.id.hashCode(),
            namera,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        alarmi.set(AlarmManager.RTC_WAKEUP, poruka.kadaMs, naAlarm)
        return OdgovorPlatforme.ZAKAZAN
    }

    private companion object {
        const val DOZVOLA = "android.permission.POST_NOTIFICATIONS"
        const val KOD_DOZVOLE = 4207
    }
}
