import android.hardware.camera2.*
import android.media.ImageReader
import android.os.Handler
import android.os.HandlerThread
import android.util.Size
import android.view.Surface
import io.flutter.embedding.android.FlutterView
import io.flutter.plugin.common.MessageCodec
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.TimeUnit

class NativeCameraView(private val flutterView: FlutterView) {
  private lateinit var cameraDevice: CameraDevice
  private lateinit var imageReader: ImageReader
  private lateinit var captureSession: CameraCaptureSession
  private val handlerThread = HandlerThread("CameraThread")
  private val handler = Handler(handlerThread.looper)

  fun initialize() {
    handlerThread.start()
    setupCamera()
  }

  private fun setupCamera() {
    val manager = flutterView.context.getSystemService(CAMERA_SERVICE) as CameraManager
    val cameraId = manager.cameraIdList[0]
    val characteristics = manager.getCameraCharacteristics(cameraId)
    val sensorSize = characteristics.get(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE) as Size

    imageReader = ImageReader.newInstance(
      sensorSize.width, sensorSize.height,
      PixelFormat.YUV_420_888, 2, null
    )

    imageReader.setOnImageAvailableListener({ reader ->
      handler.post {
        val image = reader.acquireLatestImage()
        // Convert image to frame and send to Dart
        image.close()
      }
    }, handler)

    manager.openCamera(cameraId, object : CameraDevice.StateCallback() {
      override fun onOpened(camera: CameraDevice) {
        cameraDevice = camera
        createCaptureSession()
      }
    }, handler)
  }

  private fun createCaptureSession() {
    val surfaces = mutableListOf<Surface>()
    surfaces.add(imageReader.surface)

    val builder = cameraDevice.createCaptureRequestBuilder(CameraDevice.TEMPLATE_PREVIEW)
    builder.addTarget(imageReader.surface)

    val request = builder.build()
    cameraDevice.createCaptureSession(surfaces, object : CameraCaptureSession.StateCallback() {
      override fun onConfigured(session: CameraCaptureSession) {
        captureSession = session
        session.setRepeatingRequest(request, null, handler)
      }
    }, handler)
  }
}