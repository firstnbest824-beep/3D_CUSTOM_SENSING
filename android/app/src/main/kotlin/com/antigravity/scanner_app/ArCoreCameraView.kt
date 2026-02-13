package com.antigravity.scanner_app

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.ContextWrapper
import android.content.pm.PackageManager
import android.opengl.GLES11Ext
import android.opengl.GLES20
import android.opengl.GLSurfaceView
import android.util.Log
import android.view.View
import androidx.core.content.ContextCompat
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner
import com.google.ar.core.ArCoreApk
import com.google.ar.core.Config
import com.google.ar.core.Frame
import com.google.ar.core.Session
import com.google.ar.core.exceptions.CameraNotAvailableException
import io.flutter.plugin.platform.PlatformView
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.FloatBuffer
import javax.microedition.khronos.egl.EGLConfig
import javax.microedition.khronos.opengles.GL10

class ArCoreCameraView(
    private val context: Context,
    @Suppress("UNUSED_PARAMETER") id: Int,
    @Suppress("UNUSED_PARAMETER") creationParams: Map<String?, Any?>?
) : PlatformView, DefaultLifecycleObserver {

    private val glSurfaceView = GLSurfaceView(context)
    private val renderer = ArBackgroundRenderer()

    private var session: Session? = null
    private var lifecycleOwner: LifecycleOwner? = null
    private var installRequested = false
    private var sessionResumed = false

    init {
        glSurfaceView.setEGLContextClientVersion(2)
        glSurfaceView.preserveEGLContextOnPause = true
        glSurfaceView.setRenderer(renderer)
        glSurfaceView.renderMode = GLSurfaceView.RENDERMODE_CONTINUOUSLY

        renderer.attachSessionProvider { session }

        val owner = (findActivity(context) as? LifecycleOwner)
        lifecycleOwner = owner
        owner?.lifecycle?.addObserver(this)

        // Try once at init for already resumed activity.
        resumeArCoreIfPossible()
    }

    override fun getView(): View = glSurfaceView

    override fun onResume(owner: LifecycleOwner) {
        resumeArCoreIfPossible()
    }

    override fun onPause(owner: LifecycleOwner) {
        pauseArCore()
    }

    override fun dispose() {
        lifecycleOwner?.lifecycle?.removeObserver(this)
        pauseArCore()
        session?.close()
        session = null
    }

    private fun resumeArCoreIfPossible() {
        val activity = findActivity(context)
        if (activity == null) {
            Log.w(TAG, "[ARCORE] Activity unavailable; cannot create session")
            return
        }
        if (ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            Log.w(TAG, "[ARCORE] CAMERA permission not granted")
            return
        }

        try {
            val availability = ArCoreApk.getInstance().checkAvailability(context)
            if (availability.isTransient) {
                Log.i(TAG, "[ARCORE] availability transient: $availability")
                return
            }
            val installStatus = ArCoreApk.getInstance().requestInstall(activity, !installRequested)
            if (installStatus == ArCoreApk.InstallStatus.INSTALL_REQUESTED) {
                installRequested = true
                Log.i(TAG, "[ARCORE] install requested")
                return
            }
            installRequested = false
        } catch (t: Throwable) {
            Log.e(TAG, "[ARCORE] install/support check failed", t)
            return
        }

        if (session == null) {
            try {
                session = Session(context)
                val config = Config(session)
                config.depthMode = if (session!!.isDepthModeSupported(Config.DepthMode.AUTOMATIC)) {
                    Config.DepthMode.AUTOMATIC
                } else {
                    Config.DepthMode.DISABLED
                }
                session!!.configure(config)
                Log.i(TAG, "[ARCORE] session created")
            } catch (t: Throwable) {
                Log.e(TAG, "[ARCORE] session creation failed", t)
                session = null
                return
            }
        }

        if (sessionResumed) {
            return
        }

        try {
            session?.resume()
            glSurfaceView.onResume()
            sessionResumed = true
            Log.i(TAG, "[ARCORE] session resumed")
        } catch (e: CameraNotAvailableException) {
            Log.e(TAG, "[ARCORE] camera not available", e)
            sessionResumed = false
        } catch (t: Throwable) {
            Log.e(TAG, "[ARCORE] resume failed", t)
            sessionResumed = false
        }
    }

    private fun pauseArCore() {
        if (!sessionResumed) {
            return
        }
        try {
            glSurfaceView.onPause()
            session?.pause()
            Log.i(TAG, "[ARCORE] session paused")
        } catch (t: Throwable) {
            Log.e(TAG, "[ARCORE] pause failed", t)
        } finally {
            sessionResumed = false
        }
    }

    private fun findActivity(context: Context): Activity? {
        var current = context
        while (current is ContextWrapper) {
            if (current is Activity) {
                return current
            }
            val base = current.baseContext
            if (base === current) {
                break
            }
            current = base
        }
        return null
    }

    private class ArBackgroundRenderer : GLSurfaceView.Renderer {
        private var sessionProvider: (() -> Session?)? = null
        private var cameraTextureId: Int = -1
        private var program: Int = 0
        private var positionAttrib: Int = 0
        private var texCoordAttrib: Int = 0
        private var textureUniform: Int = 0
        private var boundSession: Session? = null
        private var renderedLogged = false

        private val quadCoords = floatArrayOf(
            -1f, -1f,
            1f, -1f,
            -1f, 1f,
            1f, 1f,
        )
        private val quadTexCoords = floatArrayOf(
            0f, 1f,
            1f, 1f,
            0f, 0f,
            1f, 0f,
        )
        private val transformedTexCoords = FloatArray(8)

        private val quadBuffer: FloatBuffer = ByteBuffer
            .allocateDirect(quadCoords.size * 4)
            .order(ByteOrder.nativeOrder())
            .asFloatBuffer()
            .put(quadCoords)
            .apply { position(0) }

        private val texBuffer: FloatBuffer = ByteBuffer
            .allocateDirect(quadTexCoords.size * 4)
            .order(ByteOrder.nativeOrder())
            .asFloatBuffer()
            .put(quadTexCoords)
            .apply { position(0) }

        private val transformedTexBuffer: FloatBuffer = ByteBuffer
            .allocateDirect(transformedTexCoords.size * 4)
            .order(ByteOrder.nativeOrder())
            .asFloatBuffer()

        fun attachSessionProvider(provider: () -> Session?) {
            sessionProvider = provider
        }

        override fun onSurfaceCreated(gl: GL10?, config: EGLConfig?) {
            cameraTextureId = createExternalTexture()
            program = createProgram(VERTEX_SHADER, FRAGMENT_SHADER)
            positionAttrib = GLES20.glGetAttribLocation(program, "a_Position")
            texCoordAttrib = GLES20.glGetAttribLocation(program, "a_TexCoord")
            textureUniform = GLES20.glGetUniformLocation(program, "u_Texture")
            GLES20.glDisable(GLES20.GL_DEPTH_TEST)
            GLES20.glDisable(GLES20.GL_CULL_FACE)
            Log.i(TAG, "[ARCORE] renderer surface created")
        }

        override fun onSurfaceChanged(gl: GL10?, width: Int, height: Int) {
            GLES20.glViewport(0, 0, width, height)
        }

        override fun onDrawFrame(gl: GL10?) {
            GLES20.glClearColor(0f, 0f, 0f, 1f)
            GLES20.glClear(GLES20.GL_COLOR_BUFFER_BIT)

            val session = sessionProvider?.invoke() ?: return
            try {
                if (boundSession !== session) {
                    session.setCameraTextureName(cameraTextureId)
                    boundSession = session
                }

                val frame: Frame = session.update()
                frame.transformCoordinates2d(
                    com.google.ar.core.Coordinates2d.OPENGL_NORMALIZED_DEVICE_COORDINATES,
                    quadCoords,
                    com.google.ar.core.Coordinates2d.TEXTURE_NORMALIZED,
                    transformedTexCoords,
                )
                transformedTexBuffer.position(0)
                transformedTexBuffer.put(transformedTexCoords)
                transformedTexBuffer.position(0)

                drawCameraTexture(transformedTexBuffer)

                if (!renderedLogged) {
                    renderedLogged = true
                    Log.i(TAG, "[ARCORE] camera texture rendered")
                }
            } catch (_: CameraNotAvailableException) {
                // Wait for next frame.
            } catch (t: Throwable) {
                // Avoid crashing UI thread; keep trying next frame.
                if (!renderedLogged) {
                    Log.w(TAG, "[ARCORE] draw frame failed before first render: ${t.message}")
                }
            }
        }

        private fun drawCameraTexture(coords: FloatBuffer) {
            GLES20.glUseProgram(program)

            quadBuffer.position(0)
            GLES20.glVertexAttribPointer(positionAttrib, 2, GLES20.GL_FLOAT, false, 0, quadBuffer)
            GLES20.glEnableVertexAttribArray(positionAttrib)

            coords.position(0)
            GLES20.glVertexAttribPointer(texCoordAttrib, 2, GLES20.GL_FLOAT, false, 0, coords)
            GLES20.glEnableVertexAttribArray(texCoordAttrib)

            GLES20.glActiveTexture(GLES20.GL_TEXTURE0)
            GLES20.glBindTexture(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, cameraTextureId)
            GLES20.glUniform1i(textureUniform, 0)

            GLES20.glDrawArrays(GLES20.GL_TRIANGLE_STRIP, 0, 4)

            GLES20.glDisableVertexAttribArray(positionAttrib)
            GLES20.glDisableVertexAttribArray(texCoordAttrib)
            GLES20.glBindTexture(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, 0)
        }

        private fun createExternalTexture(): Int {
            val textures = IntArray(1)
            GLES20.glGenTextures(1, textures, 0)
            GLES20.glBindTexture(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, textures[0])
            GLES20.glTexParameteri(
                GLES11Ext.GL_TEXTURE_EXTERNAL_OES,
                GLES20.GL_TEXTURE_MIN_FILTER,
                GLES20.GL_LINEAR,
            )
            GLES20.glTexParameteri(
                GLES11Ext.GL_TEXTURE_EXTERNAL_OES,
                GLES20.GL_TEXTURE_MAG_FILTER,
                GLES20.GL_LINEAR,
            )
            GLES20.glTexParameteri(
                GLES11Ext.GL_TEXTURE_EXTERNAL_OES,
                GLES20.GL_TEXTURE_WRAP_S,
                GLES20.GL_CLAMP_TO_EDGE,
            )
            GLES20.glTexParameteri(
                GLES11Ext.GL_TEXTURE_EXTERNAL_OES,
                GLES20.GL_TEXTURE_WRAP_T,
                GLES20.GL_CLAMP_TO_EDGE,
            )
            GLES20.glBindTexture(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, 0)
            return textures[0]
        }

        private fun createProgram(vertexSource: String, fragmentSource: String): Int {
            val vertexShader = compileShader(GLES20.GL_VERTEX_SHADER, vertexSource)
            val fragmentShader = compileShader(GLES20.GL_FRAGMENT_SHADER, fragmentSource)
            val program = GLES20.glCreateProgram()
            GLES20.glAttachShader(program, vertexShader)
            GLES20.glAttachShader(program, fragmentShader)
            GLES20.glLinkProgram(program)
            val linkStatus = IntArray(1)
            GLES20.glGetProgramiv(program, GLES20.GL_LINK_STATUS, linkStatus, 0)
            if (linkStatus[0] == 0) {
                val info = GLES20.glGetProgramInfoLog(program)
                GLES20.glDeleteProgram(program)
                throw IllegalStateException("Program link failed: $info")
            }
            GLES20.glDeleteShader(vertexShader)
            GLES20.glDeleteShader(fragmentShader)
            return program
        }

        private fun compileShader(type: Int, source: String): Int {
            val shader = GLES20.glCreateShader(type)
            GLES20.glShaderSource(shader, source)
            GLES20.glCompileShader(shader)
            val compileStatus = IntArray(1)
            GLES20.glGetShaderiv(shader, GLES20.GL_COMPILE_STATUS, compileStatus, 0)
            if (compileStatus[0] == 0) {
                val info = GLES20.glGetShaderInfoLog(shader)
                GLES20.glDeleteShader(shader)
                throw IllegalStateException("Shader compile failed: $info")
            }
            return shader
        }

        companion object {
            private const val VERTEX_SHADER = """
                attribute vec4 a_Position;
                attribute vec2 a_TexCoord;
                varying vec2 v_TexCoord;
                void main() {
                    gl_Position = a_Position;
                    v_TexCoord = a_TexCoord;
                }
            """

            private const val FRAGMENT_SHADER = """
                #extension GL_OES_EGL_image_external : require
                precision mediump float;
                varying vec2 v_TexCoord;
                uniform samplerExternalOES u_Texture;
                void main() {
                    gl_FragColor = texture2D(u_Texture, v_TexCoord);
                }
            """
        }
    }

    companion object {
        private const val TAG = "ArCoreCameraView"
    }
}
