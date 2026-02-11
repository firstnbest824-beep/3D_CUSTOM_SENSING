import android.graphics.ImageFormat
import android.media.Image
import android.media.ImageReader
import android.os.Handler
import android.os.HandlerThread
import android.util.Size
import io.flutter.embedding.android.FlutterView
import io.flutter.plugin.common.MethodChannel
import java.nio.ByteBuffer

class NativeCameraView(private val flutterView: FlutterView) {
    private lateinit var imageReader: ImageReader
    private lateinit var handlerThread: HandlerThread
    private lateinit var handler: Handler
    private val methodChannel = MethodChannel(flutterView, "camera_channel")

    fun initializeCamera() {
        handlerThread = HandlerThread("CameraThread")
        handlerThread.start()
        handler = Handler(handlerThread.looper)

        imageReader = ImageReader.newInstance(
            1920, 1080,
            ImageFormat.JPEG, 2
        ).apply {
            setOnImageAvailableListener({ image ->
                try {
                    val buffer = image.planes[0].buffer
                    val bytes = ByteArray(buffer.remaining)
                    buffer.get(bytes)
                    methodChannel.invokeMethod("sendImage", bytes)
                } catch (e: Exception) {
                    e.printStackTrace()
                } finally {
                    image.close()
                }
            }, handler)
        }
    }

    fun capture() {
        try {
            val captureRequest = cameraDevice.createCaptureRequest(CameraDevice.TEMPLATE_STILL_CAPTURE)
            captureRequest.set(CaptureRequest.JPEG_QUALITY, 85)

            val readerSurface = imageReader.surface
            captureRequest.addTarget(readerSurface)

            cameraDevice.createCaptureSession(
                listOf(readerSurface),
                object : CameraCaptureSession.StateCallback() {
                    override fun onConfigured(session: CameraCaptureSession) {
                        session.capture(captureRequest.build(), null, handler)
                    }
                },
                null
            )
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    fun onDestroy() {
        cameraDevice?.close()
        imageReader?.close()
        handlerThread?.quitSafely()
    }
}