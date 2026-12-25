package com.hydra.hydra_v0

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Parcelable
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID
import kotlin.concurrent.thread

/**
 * The sounds that another app shares (rule C1: sounds only, for « Dire »). They are copied at once: the other app
 * may take the right to read them back. « take » gives them one time.
 */
class ShareReceiver(private val context: Context, messenger: BinaryMessenger, private val intent: () -> Intent, private val done: () -> Unit) {

    private val channel = MethodChannel(messenger, "hydra/share")

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method != "take") return@setMethodCallHandler result.notImplemented()
            val sounds = sounds(intent())
            done()
            thread {
                val copies = sounds.mapNotNull(::copy)
                Handler(Looper.getMainLooper()).post { result.success(copies) }
            }
        }
    }

    fun arrived(intent: Intent) {
        if (sounds(intent).isNotEmpty()) channel.invokeMethod("arrived", null)
    }

    private fun sounds(intent: Intent): List<Uri> = when {
        intent.type?.startsWith("audio/") != true -> emptyList()
        intent.action == Intent.ACTION_SEND -> listOfNotNull(one(intent))
        intent.action == Intent.ACTION_SEND_MULTIPLE -> many(intent)
        else -> emptyList()
    }.filter { it.scheme == "content" }.take(MOST_FILES)

    @Suppress("DEPRECATION")
    private fun one(intent: Intent): Uri? =
        if (Build.VERSION.SDK_INT >= 33) intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        else intent.getParcelableExtra<Parcelable>(Intent.EXTRA_STREAM) as? Uri

    @Suppress("DEPRECATION")
    private fun many(intent: Intent): List<Uri> =
        (if (Build.VERSION.SDK_INT >= 33) intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)
        else intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM)) ?: emptyList()

    /** Null when the other app gives nothing. One byte more than the limit is enough to say « too long ». */
    private fun copy(uri: Uri): Map<String, Any?>? = try {
        val file = File(context.cacheDir, "shared-${UUID.randomUUID()}")
        context.contentResolver.openInputStream(uri)?.use { from ->
            file.outputStream().use { to ->
                val buffer = ByteArray(64 * 1024)
                var total = 0L
                while (total <= MOST_BYTES) {
                    val read = from.read(buffer)
                    if (read < 0) break
                    to.write(buffer, 0, read)
                    total += read
                }
            }
            mapOf("path" to file.path, "name" to name(uri), "size" to file.length())
        }
    } catch (e: Exception) {
        android.util.Log.w("ShareReceiver", "Not read", e)
        null
    }

    private fun name(uri: Uri): String? =
        context.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) else null
        }

    private companion object {
        // One more than HYDRA takes: the app then says that there were too many.
        const val MOST_FILES = 7
        const val MOST_BYTES = 2L * 1024 * 1024
    }
}
