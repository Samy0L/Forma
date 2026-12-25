package ro.samipinte.forma

import android.content.ActivityNotFoundException
import android.content.Intent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// local_auth (Face ID / amprentă pentru pozele private) cere un FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Pozele private: fără capturi de ecran și fără imagine în lista aplicațiilor recente
        // (FLAG_SECURE), doar cât e deschis Comparatorul sau captura pozelor (secure_screen.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "forma/secure_screen")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enable" -> {
                        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        result.success(null)
                    }
                    "disable" -> {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        // ConfirmaEmail: „Deschide aplicația de email” deschide inboxul, nu un email nou
        // (email_app.dart). `false` dacă telefonul n-are o aplicație de email.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "forma/email_app")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "open" -> {
                        val intent = Intent.makeMainSelectorActivity(Intent.ACTION_MAIN, Intent.CATEGORY_APP_EMAIL)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        try {
                            startActivity(intent)
                            result.success(true)
                        } catch (e: ActivityNotFoundException) {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
