package com.example.sipintar

import android.app.Application
import android.content.Context
import androidx.multidex.MultiDex
import android.util.Log

class SipintarApplication : Application() {
    
    override fun attachBaseContext(base: Context) {
        super.attachBaseContext(base)
        // Enable multidex support
        MultiDex.install(this)
        Log.d("Sipintar", "Multidex installed")
    }
    
    override fun onCreate() {
        super.onCreate()
        Log.d("Sipintar", "SipintarApplication created")
        
        // Tambahkan konfigurasi untuk kompatibilitas
        try {
            // Set default uncaught exception handler
            Thread.setDefaultUncaughtExceptionHandler { thread, throwable ->
                Log.e("Sipintar", "Uncaught exception in thread ${thread.name}", throwable)
            }
        } catch (e: Exception) {
            Log.e("Sipintar", "Error setting exception handler", e)
        }
    }
}
