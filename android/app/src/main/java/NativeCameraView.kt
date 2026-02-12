// NativeCameraView.kt
import android.content.Context
import android.graphics.Bitmap
import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterView
import io.flutter.plugin.common.MethodChannel

class NativeCameraView {
    private lateinit var context: Context
    private lateinit var flutterView: FlutterView
    private val methodChannel = MethodChannel(flutterView, "gpu_memory_channel")

    fun initialize(context: Context, flutterView: FlutterView) {
        this.context = context
        this.flutterView = flutterView
    }

    fun getGpuMemoryInfo(): HashMap<String, Long> {
        val memoryInfo = ActivityManager.MemoryInfo()
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        activityManager.getMemoryInfo(memoryInfo)

        val gpuMemoryUsed = memoryInfo.gpuMemoryUsed
        val gpuTotalMemory = memoryInfo.gpuTotalMemory

        val memoryUsage = HashMap<String, Long>()
        memoryUsage["gpuMemoryUsed"] = gpuMemoryUsed
        memoryUsage["gpuTotalMemory"] = gpuTotalMemory

        methodChannel.invokeMethod("updateGpuMemory", memoryUsage)
        
        return memoryUsage
    }
}