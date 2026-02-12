private val cameraExecutor = Executors.newFixedThreadPool(4)
private val imageBuffer = ByteBuffer.allocate(1920 * 1080 * 4) // 4바이트당 픽셀 (ARGB8888)