package com.hydra.hydra_v0

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.StatFs
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** « État du téléphone » (T408): asks Android nothing that the person must answer, and reads nothing of the person. */
class PhoneFacts(private val context: Context, messenger: BinaryMessenger) {

    init {
        MethodChannel(messenger, "hydra/phone").setMethodCallHandler { call, result ->
            if (call.method == "facts") result.success(facts()) else result.notImplemented()
        }
    }

    private fun facts(): Map<String, Any?> = mapOf(
        "version" to version(),
        "model" to "${Build.MANUFACTURER} ${Build.MODEL}",
        "system" to "Android ${Build.VERSION.RELEASE}",
        "freeMb" to (StatFs(context.filesDir.path).availableBytes / (1024 * 1024)).toInt(),
        "camera" to allowed(Manifest.permission.CAMERA),
        "place" to (allowed(Manifest.permission.ACCESS_FINE_LOCATION) || allowed(Manifest.permission.ACCESS_COARSE_LOCATION)),
        "microphone" to allowed(Manifest.permission.RECORD_AUDIO),
    )

    @Suppress("DEPRECATION")
    private fun version(): String {
        val app = context.packageManager.getPackageInfo(context.packageName, 0)
        return "${app.versionName}+${if (Build.VERSION.SDK_INT >= 28) app.longVersionCode else app.versionCode}"
    }

    private fun allowed(right: String) = context.checkSelfPermission(right) == PackageManager.PERMISSION_GRANTED
}
