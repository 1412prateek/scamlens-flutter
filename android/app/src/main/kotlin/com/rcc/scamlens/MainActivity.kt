package com.rcc.scamlens

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var shareIntakePlugin: ShareIntakePlugin? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val plugin = ShareIntakePlugin(
            context = applicationContext,
            messenger = flutterEngine.dartExecutor.binaryMessenger,
        )
        plugin.handleIntent(intent, isInitial = true)
        shareIntakePlugin = plugin
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        shareIntakePlugin?.handleIntent(intent, isInitial = false)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        shareIntakePlugin?.dispose()
        shareIntakePlugin = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
