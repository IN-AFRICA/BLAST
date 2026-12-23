package tech.inafrica.blast

import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    /** Le fond cobalt de l’ouverture ne doit pas reparaître derrière l’application. */
    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        window.decorView.postDelayed({
            if (!isFinishing && !isDestroyed) {
                window.setBackgroundDrawable(ColorDrawable(Color.WHITE))
            }
        }, 2000)
    }
}
