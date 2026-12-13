package com.rcc.scamlens

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Parcelable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.UUID

/**
 * Handles Android share-sheet intents (ACTION_SEND, ACTION_SEND_MULTIPLE)
 * for plain text and image payloads without requesting storage permissions.
 */
class ShareIntakePlugin(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL)
    private val eventChannel = EventChannel(messenger, EVENT_CHANNEL)

    private var eventSink: EventChannel.EventSink? = null
    private var initialPayload: Map<String, Any?>? = null

    init {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    fun handleIntent(intent: Intent?, isInitial: Boolean = false) {
        if (intent == null) return
        val payload = extractPayload(intent) ?: return
        if (isInitial) {
            initialPayload = payload
        } else {
            val sink = eventSink
            if (sink != null) {
                sink.success(payload)
            } else {
                initialPayload = payload
            }
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getInitialShare" -> {
                val payload = initialPayload
                initialPayload = null
                result.success(payload)
            }
            "clearShareCache" -> {
                clearCacheDir()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    fun dispose() {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
    }

    private fun extractPayload(intent: Intent): Map<String, Any?>? {
        val action = intent.action ?: return null
        val type = intent.type ?: ""

        if (action == Intent.ACTION_SEND) {
            val text = intent.getStringExtra(Intent.EXTRA_TEXT)?.trim()
            val subject = intent.getStringExtra(Intent.EXTRA_SUBJECT)?.trim()
            val combinedText = listOfNotNull(
                subject?.takeIf { it.isNotEmpty() },
                text?.takeIf { it.isNotEmpty() },
            ).joinToString("\n").takeIf { it.isNotEmpty() }

            if (type.startsWith("image/")) {
                val uri = getParcelableExtraCompat(intent, Intent.EXTRA_STREAM, Uri::class.java)
                val cachedPath = uri?.let { copyUriToCache(it) }
                if (cachedPath != null || combinedText != null) {
                    return mapOf(
                        "type" to if (cachedPath != null) "image" else "text",
                        "text" to (combinedText ?: ""),
                        "imagePaths" to listOfNotNull(cachedPath),
                        "source" to "share_sheet",
                    )
                }
            } else if (type == "text/plain" || combinedText != null) {
                if (combinedText != null) {
                    return mapOf(
                        "type" to "text",
                        "text" to combinedText,
                        "imagePaths" to emptyList<String>(),
                        "source" to "share_sheet",
                    )
                }
            }
        } else if (action == Intent.ACTION_SEND_MULTIPLE && type.startsWith("image/")) {
            val uris = getParcelableArrayListExtraCompat(intent, Intent.EXTRA_STREAM, Uri::class.java)
            val cachedPaths = uris?.mapNotNull { copyUriToCache(it) }.orEmpty()
            val text = intent.getStringExtra(Intent.EXTRA_TEXT)?.trim().orEmpty()
            if (cachedPaths.isNotEmpty() || text.isNotEmpty()) {
                return mapOf(
                    "type" to if (cachedPaths.isNotEmpty()) "image" else "text",
                    "text" to text,
                    "imagePaths" to cachedPaths,
                    "source" to "share_sheet_multiple",
                )
            }
        }

        return null
    }

    private fun copyUriToCache(uri: Uri): String? {
        return try {
            val cacheDir = File(context.cacheDir, CACHE_SUBDIR).apply { mkdirs() }
            val ext = context.contentResolver.getType(uri)?.substringAfter('/') ?: "jpg"
            val outFile = File(cacheDir, "${UUID.randomUUID()}.$ext")
            context.contentResolver.openInputStream(uri)?.use { input ->
                FileOutputStream(outFile).use { output ->
                    input.copyTo(output)
                }
            } ?: return null
            outFile.absolutePath
        } catch (_: Exception) {
            null
        }
    }

    private fun clearCacheDir() {
        val cacheDir = File(context.cacheDir, CACHE_SUBDIR)
        if (cacheDir.exists()) {
            cacheDir.deleteRecursively()
        }
    }

    @Suppress("DEPRECATION")
    private fun <T : Parcelable> getParcelableExtraCompat(
        intent: Intent,
        name: String,
        clazz: Class<T>,
    ): T? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(name, clazz)
        } else {
            clazz.cast(intent.getParcelableExtra(name))
        }
    }

    @Suppress("DEPRECATION")
    private fun <T : Parcelable> getParcelableArrayListExtraCompat(
        intent: Intent,
        name: String,
        clazz: Class<T>,
    ): ArrayList<T>? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableArrayListExtra(name, clazz)
        } else {
            intent.getParcelableArrayListExtra(name)
        }
    }

    companion object {
        const val METHOD_CHANNEL = "scamlens/share_methods"
        const val EVENT_CHANNEL = "scamlens/share"
        private const val CACHE_SUBDIR = "share_intake"
    }
}

