import android.hardware.camera2.*
import android.media.ImageReader
import android.os.Handler
import android.util.Size
import java.util.concurrent.TimeUnit

class NativeCameraView(private val context: android.content.Context, private val textureView: android.view.TextureView) {
    private lateinit var cameraDevice: CameraDevice
    private lateinit var captureRequestBuilder: CaptureRequest.Builder
    private lateinit var imageReader: ImageReader
    private lateinit var cameraId: String
    private var captureCallback: CaptureCallback? = null
    private val handler = Handler(mainLooper)

    fun openCamera(width: Int, height: Int) {
        cameraId = cameraId(width, height)
        imageReader = ImageReader.newInstance(1920, 1080, ImageFormat.JPEG, 2)
        imageReader.setOnImageAvailableListener({ reader ->
            try {
                val image = reader.acquireLatestImage()
                val buffer = image.planes[0].buffer
                val bytes = ByteArray(buffer.remaining)
                buffer.get(bytes)
                image.close()
                // Handle the bytes array here
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }, handler)

        val manager = context.getSystemService(CAMERA_SERVICE) as CameraManager
        val characteristics = manager.getCameraCharacteristics(cameraId)
        val configs = characteristics.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP)
        val fps = characteristics.get(CameraCharacteristics.CONTROL_AE_AVAILABLE_TARGET_FPS_RANGES)
        if (fps != null && fps.size > 0) {
            captureRequestBuilder.set(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE, fps[0])
        }
        captureRequestBuilder.set(CaptureRequest.JPEG_QUALITY, 85)
        
        manager.openCamera(cameraId, object : CameraDevice.StateCallback() {
            override fun onOpened(camera: CameraDevice) {
                cameraDevice = camera
                createCaptureSession()
            }

            override fun onDisconnected(camera: CameraDevice) {
                camera.close()
            }

            override fun onError(camera: CameraDevice, error: Int) {
                camera.close()
            }
        }, handler)
    }

    private fun createCaptureSession() {
        cameraDevice.createCaptureSession(listOf(imageReader.surface), object : CameraCaptureSession.StateCallback() {
            override fun onConfigured(session: CameraCaptureSession) {
                try {
                    session.capture(captureRequestBuilder.build(), captureCallback, handler)
                } catch (e: CameraAccessException) {
                    e.printStackTrace()
                }
            }
        }, handler)
    }

    private fun cameraId(width: Int, height: Int): String {
        val manager = context.getSystemService(CAMERA_SERVICE) as CameraManager
        for (cameraId in manager.cameraIdList) {
            val characteristics = manager.getCameraCharacteristics(cameraId)
            val facing = characteristics.get(CameraCharacteristics.LENS_FACING)
            if (facing != null && facing == CameraCharacteristics.LENS_FACING_BACK) {
                val map = characteristics.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP)
                val sizes = map?.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP_ENTRY_OUTPUT_SIZES)
                if (sizes != null && sizes.contains(Size(width, height))) {
                    return cameraId
                }
            }
        }
        return manager.cameraIdList[0]
    }

    fun close() {
        if (::cameraDevice.isInitialized) {
            cameraDevice.close()
        }
        if (::imageReader.isInitialized) {
            imageReader.close()
        }
    }
}