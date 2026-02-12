import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageFormat
import android.hardware.camera2.*
import android.media.ImageReader
import android.os.Handler
import android.os.HandlerThread
import android.util.Size
import android.view.Surface
import io.flutter.embedding.android.FlutterView
import io.flutter.plugin.common.MethodChannel

class NativeCameraView(private val flutterView: FlutterView) {
  private lateinit var cameraDevice: CameraDevice
  private lateinit var imageReader: ImageReader
  private lateinit var handlerThread: HandlerThread
  private lateinit var handler: Handler

  fun startCamera() {
    handlerThread = HandlerThread("CameraThread")
    handlerThread.start()
    handler = Handler(handlerThread.looper)

    imageReader = ImageReader.newInstance(
      1920, 1080,
      ImageFormat.JPEG, 2
    )

    imageReader.setOnImageAvailableListener({ reader ->
      try {
        val image = reader.acquireLatestImage()
        val bitmap = BitmapFactory.decodeByteArray(
          image.planes[0].buffer.array(),
          0,
          image.planes[0].buffer.array().size
        )
        val bytes = bitmap.toByteArray(85)
        flutterView.methodChannel.invokeMethod("imageCaptured", bytes)
      } finally {
        image?.close()
      }
    }, handler)

    cameraDevice.createCaptureSession(
      listOf(Surface(imageReader.surface)),
      object : CameraCaptureSession.StateCallback() {
        override fun onConfigured(session: CameraCaptureSession) {
          session.setRepeatingRequest(
            CaptureRequest.Builder(
              cameraDevice.id,
              CaptureRequest.CONTROL_MODE_AUTO
            ).build(),
            handler,
            null
          )
        }
      },
      null
    )
  }

  fun stopCamera() {
    handlerThread.quitSafely()
    imageReader.close()
    cameraDevice.close()
  }
}

private fun Bitmap.toByteArray(quality: Int): ByteArray {
  val stream = ByteArrayOutputStream()
  compress(Bitmap.CompressFormat.JPEG, quality, stream)
  return stream.toByteArray()
}