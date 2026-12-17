package de.sandsteinbuch.app

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val iconIds = listOf("wald", "elbe", "sand", "abend", "moos", "nacht", "beere", "granit")

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "de.sandsteinbuch.app/app_icon")
            .setMethodCallHandler { call, result ->
                if (call.method != "setIcon") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val id = call.arguments as? String
                if (id == null || id !in iconIds) {
                    result.error("bad_id", "Unknown icon id", null)
                    return@setMethodCallHandler
                }
                // Enable the new alias before disabling the others, so the launcher never sees zero entries.
                val order = listOf(id) + iconIds.filter { it != id }
                for (other in order) {
                    val alias = "de.sandsteinbuch.app.Icon" + other.replaceFirstChar { it.uppercase() }
                    packageManager.setComponentEnabledSetting(
                        ComponentName(this, alias),
                        if (other == id) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                        else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                        PackageManager.DONT_KILL_APP
                    )
                }
                result.success(null)
            }
    }
}
