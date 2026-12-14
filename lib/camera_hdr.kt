package com.lazaro.optireal

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "captureHardwareHdr") {
                val useFront = call.argument<Boolean>("front") ?: false
                pendingResult = result
                val intent = Intent(this, HdrCameraActivity::class.java)
                intent.putExtra("front", useFront)
                startActivityForResult(intent, 9091)
            } else {
                result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == 9091) {
            val path = if (resultCode == Activity.RESULT_OK) data?.getStringExtra("photo_path") else null
            pendingResult?.success(path)
            pendingResult = null
        }
    }
}
class HdrCameraActivity : androidx.activity.ComponentActivity() {
    private var imageCapture: ImageCapture? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val root = FrameLayout(this).apply { setBackgroundColor(Color.BLACK) }
        val previewView = PreviewView(this)
        root.addView(previewView)

        val btn = Button(this).apply {
            text = "●"
            textSize = 32f
            setBackgroundColor(Color.TRANSPARENT)
            setTextColor(Color.WHITE)
        }
        val params = FrameLayout.LayoutParams(220, 220).apply {
            gravity = Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL
            bottomMargin = 70
        }
        root.addView(btn, params)
        setContentView(root)

        val useFront = intent.getBooleanExtra("front", false)
        val baseSelector = if (useFront) CameraSelector.DEFAULT_FRONT_CAMERA else CameraSelector.DEFAULT_BACK_CAMERA

        val highResSelector = ResolutionSelector.Builder()
            .setAspectRatioStrategy(AspectRatioStrategy.RATIO_4_3_FALLBACK_AUTO_STRATEGY)
            .setResolutionStrategy(ResolutionStrategy.HIGHEST_AVAILABLE_STRATEGY)
            .build()

        val cameraProviderFuture = ProcessCameraProvider.getInstance(this)
        cameraProviderFuture.addListener({
            val cameraProvider = cameraProviderFuture.get()
            val extensionsFuture = ExtensionsManager.getInstanceAsync(this, cameraProvider)
            extensionsFuture.addListener({
                val extManager = extensionsFuture.get()
                val selector = when {
                    extManager.isExtensionAvailable(baseSelector, ExtensionMode.HDR) ->
                        extManager.getExtensionEnabledCameraSelector(baseSelector, ExtensionMode.HDR)
                    extManager.isExtensionAvailable(baseSelector, ExtensionMode.NIGHT) ->
                        extManager.getExtensionEnabledCameraSelector(baseSelector, ExtensionMode.NIGHT)
                    else -> baseSelector
                }
                val preview = Preview.Builder().build().also { it.setSurfaceProvider(previewView.surfaceProvider) }
                imageCapture = ImageCapture.Builder()
                    .setCaptureMode(ImageCapture.CAPTURE_MODE_MAXIMIZE_QUALITY)
                    .setResolutionSelector(highResSelector)
                    .build()
                cameraProvider.unbindAll()
                cameraProvider.bindToLifecycle(this, selector, preview, imageCapture)
            }, ContextCompat.getMainExecutor(this))
        }, ContextCompat.getMainExecutor(this))

        btn.setOnClickListener {
            val outFile = File(cacheDir, "hdr_${System.currentTimeMillis()}.jpg")
            val opts = ImageCapture.OutputFileOptions.Builder(outFile).build()
            imageCapture?.takePicture(opts, ContextCompat.getMainExecutor(this), object : ImageCapture.OnImageSavedCallback {
                override fun onImageSaved(res: ImageCapture.OutputFileResults) {
                    setResult(Activity.RESULT_OK, Intent().putExtra("photo_path", outFile.absolutePath))
                    finish()
                }
                override fun onError(exc: ImageCaptureException) { finish() }
            })
        }
    }
}
