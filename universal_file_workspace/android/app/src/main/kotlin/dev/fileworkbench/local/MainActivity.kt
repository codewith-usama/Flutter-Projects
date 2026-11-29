package dev.fileworkbench.local

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import dev.fileworkbench.local.documents.DocumentGateway

class MainActivity : FlutterActivity() {
    private var documentGateway: DocumentGateway? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        documentGateway = DocumentGateway(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    @Deprecated("The Android document picker still reports through activity results")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (documentGateway?.onActivityResult(requestCode, resultCode, data) == true) return
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        documentGateway?.dispose()
        documentGateway = null
        super.onDestroy()
    }
}
