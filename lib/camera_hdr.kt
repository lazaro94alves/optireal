package com.lazaro.optireal

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.widget.Button
import android.widget.FrameLayout
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.Preview
import androidx.camera.core.resolutionselector.AspectRatioStrategy
import androidx.camera.core.resolutionselector.ResolutionSelector
import androidx.camera.core.resolutionselector.ResolutionStrategy
import androidx.camera.extensions.ExtensionMode
import androidx.camera.extensions.ExtensionsManager
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.lazaro.optireal/hdr"
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            if (call.method == "captureHardwareHdr") {
                val useFront = call.argument<Boolean>("front") ?: false
                pendingResult = result
                val i = Intent(this, HdrCameraActivity::class.java)
                i.putExtra("front", useFront)
                startActivityForResult(i, 9091)
            } else {
                result.notImplemented()
            }
        }
    }

    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?
    ) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == 9091) {
            val p = if (resultCode == Activity.RESULT_OK) {
                data?.getStringExtra("photo_path")
            } else null
            pendingResult?.success(p)
            pendingResult = null
        }
    }
}

class HdrCameraActivity : androidx.activity.ComponentActivity() {
    private var imageCapture: ImageCapture? = null
    private lateinit var previewView: PreviewView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val root = FrameLayout(this)
        root.setBackgroundColor(Color.BLACK)
        previewView = PreviewView(this)
        previewView.layoutParams =
            FrameLayout.LayoutParams(MATCH_PARENT, MATCH_PARENT)
        root.addView(previewView)

        val btn = Button(this)
        btn.text = "●"
        btn.textSize = 34f
        btn.setBackgroundColor(Color.TRANSPARENT)
        btn.setTextColor(Color.WHITE)
        val params = FrameLayout.LayoutParams(220, 220)
        params.gravity = Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL
        params.bottomMargin = 70
        root.addView(btn, params)
        setContentView(root)

        btn.setOnClickListener {
            val f = File(cacheDir, "hdr_${System.currentTimeMillis()}.jpg")
            val opts = ImageCapture.OutputFileOptions.Builder(f).build()
            val exec = ContextCompat.getMainExecutor(this)
            imageCapture?.takePicture(
                opts,
                exec,
                object : ImageCapture.OnImageSavedCallback {
                    override fun onImageSaved(
                        res: ImageCapture.OutputFileResults
                    ) {
                        val out = Intent().putExtra("photo_path", f.absolutePath)
                        setResult(Activity.RESULT_OK, out)
                        finish()
                    }
                    override fun onError(exc: ImageCaptureException) {
                        finish()
                    }
                }
            )
        }

        val granted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.CAMERA
        ) == PackageManager.PERMISSION_GRANTED
        if (granted) {
            startCamera()
        } else {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.CAMERA),
                101
            )
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 101 &&
            grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        ) {
            startCamera()
        } else {
            finish()
        }
    }

    private fun startCamera() {
        val useFront = intent.getBooleanExtra("front", false)
        val base = if (useFront) {
            CameraSelector.DEFAULT_FRONT_CAMERA
        } else {
            CameraSelector.DEFAULT_BACK_CAMERA
        }
        val highRes = ResolutionSelector.Builder()
            .setAspectRatioStrategy(
                AspectRatioStrategy.RATIO_4_3_FALLBACK_AUTO_STRATEGY
            )
            .setResolutionStrategy(
                ResolutionStrategy.HIGHEST_AVAILABLE_STRATEGY
            )
            .build()

        val exec = ContextCompat.getMainExecutor(this)
        val future = ProcessCameraProvider.getInstance(this)
        future.addListener({
            val provider = future.get()
            val extFuture = ExtensionsManager.getInstanceAsync(this, provider)
            extFuture.addListener({
                val ext = extFuture.get()
                val selector = when {
                    ext.isExtensionAvailable(base, ExtensionMode.HDR) ->
                        ext.getExtensionEnabledCameraSelector(
                            base,
                            ExtensionMode.HDR
                        )
                    ext.isExtensionAvailable(base, ExtensionMode.NIGHT) ->
                        ext.getExtensionEnabledCameraSelector(
                            base,
                            ExtensionMode.NIGHT
                        )
                    else -> base
                }
                val preview = Preview.Builder().build()
                preview.setSurfaceProvider(previewView.surfaceProvider)
                imageCapture = ImageCapture.Builder()
                    .setCaptureMode(
                        ImageCapture.CAPTURE_MODE_MAXIMIZE_QUALITY
                    )
                    .setResolutionSelector(highRes)
                    .build()
                provider.unbindAll()
                provider.bindToLifecycle(this, selector, preview, imageCapture)
            }, exec)
        }, exec)
    }
}
