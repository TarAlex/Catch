package com.droptoknowledge.app

import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity

/**
 * Main Android activity.
 *
 * Responsibilities:
 *  1. Enable edge-to-edge rendering so Flutter's dark scaffold (#0F0F1A)
 *     bleeds under the status and navigation bars.
 *  2. Make both bars transparent so there is no contrasting strip.
 *
 * All share-intent handling is done in Dart via `receive_sharing_intent` —
 * no additional Kotlin code is needed here for that feature.
 */
class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        // Edge-to-edge: delegate inset handling to Flutter.
        WindowCompat.setDecorFitsSystemWindows(window, false)
        super.onCreate(savedInstanceState)
        applyTransparentBars()
    }

    private fun applyTransparentBars() {
        window.statusBarColor = android.graphics.Color.TRANSPARENT

        // Navigation bar transparency requires API 27+.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            window.navigationBarColor = android.graphics.Color.TRANSPARENT
        }

        // Allow drawing behind the navigation bar on API 30+.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.setDecorFitsSystemWindows(false)
        }
    }
}
