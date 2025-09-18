package com.example.sipintar

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.util.Log
import android.os.Bundle
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.sipintar/error_handler"
    private val PERMISSION_REQUEST_CODE = 123
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Tambahkan konfigurasi untuk kompatibilitas dengan Android lama
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            window.statusBarColor = android.graphics.Color.TRANSPARENT
        }
    }
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Tambahkan error handling channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "logError" -> {
                    val error = call.argument<String>("error")
                    Log.e("Sipintar", "Flutter error: $error")
                    result.success(null)
                }
                "getAndroidVersion" -> {
                    val version = Build.VERSION.SDK_INT
                    val versionName = Build.VERSION.RELEASE
                    result.success(mapOf(
                        "sdkInt" to version,
                        "versionName" to versionName,
                        "isLegacy" to (version < Build.VERSION_CODES.M)
                    ))
                }
                "checkPermission" -> {
                    val permission = call.argument<String>("permission")
                    if (permission != null) {
                        val granted = ContextCompat.checkSelfPermission(this, permission) == PackageManager.PERMISSION_GRANTED
                        result.success(granted)
                    } else {
                        result.error("INVALID_PERMISSION", "Permission parameter is null", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
    
    override fun onResume() {
        super.onResume()
        // Log untuk debugging
        Log.d("Sipintar", "MainActivity resumed")
    }
    
    override fun onPause() {
        super.onPause()
        // Log untuk debugging
        Log.d("Sipintar", "MainActivity paused")
    }
    
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        
        when (requestCode) {
            PERMISSION_REQUEST_CODE -> {
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                    Log.d("Sipintar", "Permission granted")
                } else {
                    Log.d("Sipintar", "Permission denied")
                }
            }
        }
    }
}
