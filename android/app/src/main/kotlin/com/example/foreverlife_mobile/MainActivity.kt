package com.example.foreverlife_mobile

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "foreverlife/links").setMethodCallHandler { call, result ->
            try {
                val uri = Uri.parse(call.arguments as? String ?: error("Invalid URL"))
                require(call.method == "open" && uri.scheme in listOf("https", "http"))
                startActivity(Intent(Intent.ACTION_VIEW, uri))
                result.success(null)
            } catch (exception: Exception) { result.error("OPEN_FAILED", "Could not open the link.", null) }
        }
    }
}
