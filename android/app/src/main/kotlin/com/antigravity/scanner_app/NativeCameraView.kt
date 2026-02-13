package com.antigravity.scanner_app

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.ImageFormat
import android.graphics.SurfaceTexture
import android.hardware.camera2.*
import android.media.Image
import android.media.ImageReader
import android.os.Handler
import android.os.HandlerThread
import android.util.Log
import android.view.Surface
import android.view.TextureView
import android.view.View
import androidx.core.app.ActivityCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.nio.ByteBuffer
import java.util.Arrays
import java.util.Collections

class NativeCameraView(
    private val context: Context, 
    id: Int, 
    creationParams: Map<String?, Any?>?, 
    messenger: BinaryMessenger
) : PlatformView, MethodChannel.MethodCallHandler {

    private val textureView: TextureView = TextureView(context)
    private val methodChannel: MethodChannel = MethodChannel(messenger, "native_camera_view_$id")
    
    private var cameraDevice: CameraDevice? = null
    private var captureSession: CameraCaptureSession? = null
    private var previewRequestBuilder: CaptureRequest.Builder? = null
    private var imageReader: ImageReader? = null
    
    private var backgroundThread: HandlerThread? = null
    private var backgroundHandler: Handler? = null
    
    private var isAELocked = false
    private var captureResult: MethodChannel.Result? = null

    init {
        methodChannel.setMethodCallHandler(this)
        startBackgroundThread()
        
        textureView.surfaceTextureListener = object : TextureView.SurfaceTextureListener {
            override fun onSurfaceTextureAvailable(surface: SurfaceTexture, width: Int, height: Int) {
                openCamera()
            }
            override fun onSurfaceTextureSizeChanged(surface: SurfaceTexture, width: Int, height: Int) {}
            override fun onSurfaceTextureDestroyed(surface: SurfaceTexture): Boolean = true
            override fun onSurfaceTextureUpdated(surface: SurfaceTexture) {}
        }
    }

    override fun getView(): View {
        return textureView
    }

    override fun dispose() {
        closeCamera()
        stopBackgroundThread()
        methodChannel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "lockExposure" -> {
                lockExposure()
                result.success(null)
            }
            "unlockExposure" -> {
                unlockExposure()
                result.success(null)
            }
            "lockFocus" -> {
                lockFocus()
                result.success(null)
            }
            "unlockFocus" -> {
                unlockFocus()
                result.success(null)
            }
            "takePicture" -> {
                takePicture(result)
            }
            else -> result.notImplemented()
        }
    }

    @SuppressLint("MissingPermission")
    private fun openCamera() {
        val manager = context.getSystemService(Context.CAMERA_SERVICE) as CameraManager
        if (ActivityCompat.checkSelfPermission(context, Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            Log.e("NativeCameraView", "Camera permission not granted")
            textureView.postDelayed({ openCamera() }, 1000)
            return
        }
        try {
            val cameraId = manager.cameraIdList[0] // Back camera
            Log.i("NativeCameraView", "Opening camera id=$cameraId")
            
            // Setup ImageReader for JPEG capture
            imageReader = ImageReader.newInstance(1920, 1080, ImageFormat.JPEG, 2)
            imageReader!!.setOnImageAvailableListener(onImageAvailableListener, backgroundHandler)

            manager.openCamera(cameraId, object : CameraDevice.StateCallback() {
                override fun onOpened(camera: CameraDevice) {
                    cameraDevice = camera
                    Log.i("NativeCameraView", "Camera opened")
                    createCameraPreviewSession()
                }
                override fun onDisconnected(camera: CameraDevice) {
                    Log.w("NativeCameraView", "Camera disconnected")
                    camera.close()
                    cameraDevice = null
                }
                override fun onError(camera: CameraDevice, error: Int) {
                    Log.e("NativeCameraView", "Camera error code=$error")
                    camera.close()
                    cameraDevice = null
                }
            }, backgroundHandler)
        } catch (e: CameraAccessException) {
            Log.e("NativeCameraView", "Camera Access Exception", e)
        } catch (e: SecurityException) {
            Log.e("NativeCameraView", "Security Exception while opening camera", e)
        }
    }

    private fun createCameraPreviewSession() {
        try {
            val texture = textureView.surfaceTexture!!
            val surface = Surface(texture)
            val readerSurface = imageReader!!.surface
            
            previewRequestBuilder = cameraDevice!!.createCaptureRequest(CameraDevice.TEMPLATE_PREVIEW)
            previewRequestBuilder!!.addTarget(surface)

            cameraDevice!!.createCaptureSession(Arrays.asList(surface, readerSurface), object : CameraCaptureSession.StateCallback() {
                override fun onConfigured(session: CameraCaptureSession) {
                    if (cameraDevice == null) return
                    captureSession = session
                    Log.i("NativeCameraView", "Preview session configured")
                    updatePreview()
                }
                override fun onConfigureFailed(session: CameraCaptureSession) {
                    Log.e("NativeCameraView", "Configuration Failed")
                }
            }, backgroundHandler)
        } catch (e: CameraAccessException) {
            Log.e("NativeCameraView", "Camera Access Exception", e)
        }
    }

    private fun updatePreview() {
        if (cameraDevice == null) return
        try {
            previewRequestBuilder!!.set(CaptureRequest.CONTROL_AE_MODE, CaptureRequest.CONTROL_AE_MODE_ON)
            previewRequestBuilder!!.set(CaptureRequest.CONTROL_AF_MODE, CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE)
            
            // Restore locks if needed (though usually we unlock on session restart, but good practice)
            previewRequestBuilder!!.set(CaptureRequest.CONTROL_AE_LOCK, isAELocked)
            
            captureSession!!.setRepeatingRequest(previewRequestBuilder!!.build(), null, backgroundHandler)
        } catch (e: CameraAccessException) {
            Log.e("NativeCameraView", "Camera Access Exception", e)
        }
    }
    
    private fun lockExposure() {
        if (captureSession == null || previewRequestBuilder == null) return
        try {
             isAELocked = true
             previewRequestBuilder!!.set(CaptureRequest.CONTROL_AE_LOCK, true)
             captureSession!!.setRepeatingRequest(previewRequestBuilder!!.build(), null, backgroundHandler)
        } catch (e: Exception) {
            Log.e("NativeCameraView", "Lock AE Exception", e)
        }
    }
    
    private fun unlockExposure() {
        if (captureSession == null || previewRequestBuilder == null) return
        try {
             isAELocked = false
             previewRequestBuilder!!.set(CaptureRequest.CONTROL_AE_LOCK, false)
             captureSession!!.setRepeatingRequest(previewRequestBuilder!!.build(), null, backgroundHandler)
        } catch (e: Exception) {
            Log.e("NativeCameraView", "Unlock AE Exception", e)
        }
    }

    private fun lockFocus() {
        if (captureSession == null || previewRequestBuilder == null) return
        try {
            // Trigger AF to lock focus
            previewRequestBuilder!!.set(CaptureRequest.CONTROL_AF_TRIGGER, CameraMetadata.CONTROL_AF_TRIGGER_START)
            // We need to capture this single request, then revert trigger to IDLE for repeating
            captureSession!!.capture(previewRequestBuilder!!.build(), null, backgroundHandler)
            
            previewRequestBuilder!!.set(CaptureRequest.CONTROL_AF_TRIGGER, CameraMetadata.CONTROL_AF_TRIGGER_IDLE)
            // Just keep repeating the preview (now with focus locked by the trigger presumably, or we switch to AUTO?)
            // Actually, trigger START on CONTINUOUS_PICTURE usually locks it.
        } catch (e: Exception) {
            Log.e("NativeCameraView", "Lock Focus Exception", e)
        }
    }

    private fun unlockFocus() {
        if (captureSession == null || previewRequestBuilder == null) return
        try {
            previewRequestBuilder!!.set(CaptureRequest.CONTROL_AF_TRIGGER, CameraMetadata.CONTROL_AF_TRIGGER_CANCEL)
            captureSession!!.capture(previewRequestBuilder!!.build(), null, backgroundHandler)
            
            previewRequestBuilder!!.set(CaptureRequest.CONTROL_AF_TRIGGER, CameraMetadata.CONTROL_AF_TRIGGER_IDLE)
            captureSession!!.setRepeatingRequest(previewRequestBuilder!!.build(), null, backgroundHandler)
        } catch (e: Exception) {
            Log.e("NativeCameraView", "Unlock Focus Exception", e)
        }
    }

    private fun takePicture(result: MethodChannel.Result) {
        if (cameraDevice == null) {
            result.error("CAMERA_ERROR", "Camera not initialized", null)
            return
        }
        if (captureResult != null) {
             result.error("BUSY", "Capture in progress", null)
             return
        }
        
        captureResult = result
        try {
            // Create a still capture request
            val captureBuilder = cameraDevice!!.createCaptureRequest(CameraDevice.TEMPLATE_STILL_CAPTURE)
            captureBuilder.addTarget(imageReader!!.surface)
            
            // Use the same AE mode
            captureBuilder.set(CaptureRequest.CONTROL_AE_MODE, CaptureRequest.CONTROL_AE_MODE_ON)
            captureBuilder.set(CaptureRequest.CONTROL_AF_MODE, CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE)
            
            // Apply AE Lock state
            captureBuilder.set(CaptureRequest.CONTROL_AE_LOCK, isAELocked)
            
            // Rotation - assume simple for now
            captureBuilder.set(CaptureRequest.JPEG_ORIENTATION, 90)

            captureSession!!.capture(captureBuilder.build(), object : CameraCaptureSession.CaptureCallback() {
                 override fun onCaptureCompleted(session: CameraCaptureSession, request: CaptureRequest, result: TotalCaptureResult) {
                     super.onCaptureCompleted(session, request, result)
                 }
            }, backgroundHandler)
            
            // If we are locked, we might need to restore the repeating request to ensure preview stays locked?
            // (The capture session usually handles this, but good to be safe if we changed logic)
            // Our logic didn't stop repeating, so it should be fine.
            
        } catch (e: CameraAccessException) {
             captureResult = null
             result.error("CAMERA_ACCESS", e.message, null)
        }
    }

    private val onImageAvailableListener = ImageReader.OnImageAvailableListener { reader ->
        backgroundHandler?.post {
            val image = reader.acquireNextImage()
            val buffer = image.planes[0].buffer
            val bytes = ByteArray(buffer.remaining())
            buffer.get(bytes)
            image.close()
            
            saveImage(bytes)
        }
    }

    private fun saveImage(bytes: ByteArray) {
        val file = File(context.getExternalFilesDir(null), "capture_${System.currentTimeMillis()}.jpg")
        try {
            val output = FileOutputStream(file)
            output.write(bytes)
            output.close()
            
            // Return result on Main Thread
            Handler(context.mainLooper).post {
                captureResult?.success(file.absolutePath)
                captureResult = null
            }
        } catch (e: IOException) {
            Log.e("NativeCameraView", "File Save Error", e)
            Handler(context.mainLooper).post {
                captureResult?.error("IO_ERROR", "Failed to save image", null)
                captureResult = null
            }
        }
    }

    private fun startBackgroundThread() {
        backgroundThread = HandlerThread("CameraBackground")
        backgroundThread!!.start()
        backgroundHandler = Handler(backgroundThread!!.looper)
    }

    private fun stopBackgroundThread() {
        backgroundThread?.quitSafely()
        try {
            backgroundThread?.join()
            backgroundThread = null
            backgroundHandler = null
        } catch (e: InterruptedException) {
            Log.e("NativeCameraView", "Interrupted", e)
        }
    }
    
    private fun closeCamera() {
        captureSession?.close()
        captureSession = null
        cameraDevice?.close()
        cameraDevice = null
        imageReader?.close()
        imageReader = null
    }
}
