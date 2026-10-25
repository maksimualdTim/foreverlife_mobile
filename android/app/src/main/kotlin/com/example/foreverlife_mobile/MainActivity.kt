package com.example.foreverlife_mobile

import android.content.Intent
import android.net.Uri
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "foreverlife/links").setMethodCallHandler { call, result ->
            if (call.method == "openFile") {
                // A downloaded MITI material, shared with the chosen viewer through the FileProvider.
                try {
                    val file = java.io.File(call.arguments as? String ?: error("Invalid path"))
                    require(file.exists() && file.canonicalPath.startsWith(cacheDir.canonicalPath))
                    val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
                    val type = MimeTypeMap.getSingleton().getMimeTypeFromExtension(file.extension.lowercase()) ?: "*/*"
                    val view = Intent(Intent.ACTION_VIEW).setDataAndType(uri, type).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    startActivity(Intent.createChooser(view, null))
                    result.success(null)
                } catch (exception: Exception) { result.error("OPEN_FAILED", "Could not open the file.", null) }
                return@setMethodCallHandler
            }
            try {
                val uri = Uri.parse(call.arguments as? String ?: error("Invalid URL"))
                require(call.method == "open" && uri.scheme in listOf("https", "http"))
                startActivity(Intent(Intent.ACTION_VIEW, uri))
                result.success(null)
            } catch (exception: Exception) { result.error("OPEN_FAILED", "Could not open the link.", null) }
        }
    }
}
