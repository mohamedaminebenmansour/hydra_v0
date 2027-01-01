package com.hydra.hydra_v0

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

/** A fragment activity: the lock of the phone (« Mon argent ») opens over it. */
class MainActivity : FlutterFragmentActivity() {

    private var share: ShareReceiver? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        PhoneFacts(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        // Taken once: Android gives the same intent again when the activity is made again.
        share = ShareReceiver(applicationContext, flutterEngine.dartExecutor.binaryMessenger, { intent }, { intent = Intent(this, MainActivity::class.java) })
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        share?.arrived(intent)
    }
}
