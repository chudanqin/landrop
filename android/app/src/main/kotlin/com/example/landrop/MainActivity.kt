package com.example.landrop

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Handle intent when app is opened via "Open with"
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        val action = intent?.action
        val type = intent?.type
        if (Intent.ACTION_VIEW == action && type != null) {
            val uri = intent.data  // content:// or file:// URI
            uri?.let {
                // Send to Flutter via MethodChannel
                // or use a plugin like receive_sharing_intent
            }
        }
    }

}
