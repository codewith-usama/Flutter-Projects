package dev.fileworkbench.local.documents

import android.app.Activity
import android.content.Intent
import android.database.Cursor
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.IOException
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

internal class DocumentGateway(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, CHANNEL)
    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val cancellations = ConcurrentHashMap<String, AtomicBoolean>()
    private var pending: PendingRequest? = null

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "pickDocuments" -> pickDocuments(call, result)
                "createDocument" -> createDocument(call, result)
                "queryMetadata" -> result.success(metadata(requireUri(call)))
                "readHeader" -> readHeader(call, result)
                "persistPermission" -> persistPermission(call, result)
                "verifyAccess" -> verifyAccess(call, result)
                "releasePermission" -> releasePermission(call, result)
                "copyUriToTemp" -> copyUriToTemp(call, result)
                "copyTempToUri" -> copyTempToUri(call, result)
                "cancelCopy" -> cancelCopy(call, result)
                "availableCacheBytes" -> result.success(activity.cacheDir.usableSpace)
                else -> result.notImplemented()
            }
        } catch (error: IllegalArgumentException) {
            result.error("invalid_argument", error.message, null)
        } catch (error: SecurityException) {
            result.error("permission_revoked", "File access is no longer available.", null)
        } catch (error: Exception) {
            result.error("platform_failure", "Android could not complete the file request.", null)
        }
    }

    private fun pickDocuments(call: MethodCall, result: MethodChannel.Result) {
        ensureNoPending(result) ?: return
        val allowMultiple = call.argument<Boolean>("allowMultiple") ?: false
        val mimeTypes = call.argument<List<String>>("mimeTypes")
            ?.filter { it.isNotBlank() }
            ?.take(16)
            ?: listOf("*/*")
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = if (mimeTypes.size == 1) mimeTypes.first() else "*/*"
            if (mimeTypes.size > 1) putExtra(Intent.EXTRA_MIME_TYPES, mimeTypes.toTypedArray())
            putExtra(Intent.EXTRA_ALLOW_MULTIPLE, allowMultiple)
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION,
            )
        }
        pending = PendingRequest(PICK_DOCUMENTS, result)
        activity.startActivityForResult(intent, PICK_DOCUMENTS)
    }

    private fun createDocument(call: MethodCall, result: MethodChannel.Result) {
        ensureNoPending(result) ?: return
        val name = requireString(call, "suggestedName").take(120)
        val mime = requireString(call, "mimeType").take(100)
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = mime
            putExtra(Intent.EXTRA_TITLE, name)
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION,
            )
        }
        pending = PendingRequest(CREATE_DOCUMENT, result)
        activity.startActivityForResult(intent, CREATE_DOCUMENT)
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PICK_DOCUMENTS && requestCode != CREATE_DOCUMENT) return false
        val request = pending
        pending = null
        if (request == null) return true
        if (resultCode != Activity.RESULT_OK || data == null) {
            request.result.success(if (requestCode == PICK_DOCUMENTS) emptyList<Any>() else null)
            return true
        }
        try {
            if (requestCode == PICK_DOCUMENTS) {
                val uris = linkedSetOf<Uri>()
                data.data?.let(uris::add)
                data.clipData?.let { clip ->
                    for (index in 0 until clip.itemCount) uris.add(clip.getItemAt(index).uri)
                }
                val flags = data.flags and (
                    Intent.FLAG_GRANT_READ_URI_PERMISSION or
                        Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                    )
                val mapped = uris.map { uri ->
                    takePersistable(uri, flags and Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    metadata(uri)
                }
                request.result.success(mapped)
            } else {
                val uri = data.data
                if (uri == null) {
                    request.result.success(null)
                } else {
                    val flags = data.flags and (
                        Intent.FLAG_GRANT_READ_URI_PERMISSION or
                            Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                        )
                    takePersistable(uri, flags)
                    request.result.success(metadata(uri))
                }
            }
        } catch (_: SecurityException) {
            request.result.error("permission_revoked", "File access is no longer available.", null)
        } catch (_: Exception) {
            request.result.error("platform_failure", "The selected document could not be opened.", null)
        }
        return true
    }

    private fun readHeader(call: MethodCall, result: MethodChannel.Result) {
        val uri = requireUri(call)
        val maxBytes = (call.argument<Int>("maxBytes") ?: 65536).coerceIn(1, 65536)
        executor.execute {
            try {
                val bytes = activity.contentResolver.openInputStream(uri).use { stream ->
                    if (stream == null) throw IOException("Missing input stream")
                    val buffer = ByteArray(maxBytes)
                    val read = stream.read(buffer)
                    if (read <= 0) ByteArray(0) else buffer.copyOf(read)
                }
                complete(result) { result.success(bytes) }
            } catch (_: SecurityException) {
                complete(result) { result.error("permission_revoked", "File access is no longer available.", null) }
            } catch (_: Exception) {
                complete(result) { result.error("file_not_found", "The selected file could not be read.", null) }
            }
        }
    }

    private fun persistPermission(call: MethodCall, result: MethodChannel.Result) {
        val uri = requireUri(call)
        val write = call.argument<Boolean>("write") ?: false
        val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or
            if (write) Intent.FLAG_GRANT_WRITE_URI_PERMISSION else 0
        try {
            takePersistable(uri, flags)
            result.success(true)
        } catch (_: SecurityException) {
            result.success(false)
        }
    }

    private fun verifyAccess(call: MethodCall, result: MethodChannel.Result) {
        val uri = requireUri(call)
        val write = call.argument<Boolean>("write") ?: false
        try {
            activity.contentResolver.openFileDescriptor(uri, if (write) "rw" else "r").use {
                result.success(it != null)
            }
        } catch (_: Exception) {
            result.success(false)
        }
    }

    private fun releasePermission(call: MethodCall, result: MethodChannel.Result) {
        val uri = requireUri(call)
        try {
            activity.contentResolver.releasePersistableUriPermission(
                uri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION,
            )
        } catch (_: SecurityException) {
            try {
                activity.contentResolver.releasePersistableUriPermission(
                    uri,
                    Intent.FLAG_GRANT_READ_URI_PERMISSION,
                )
            } catch (_: SecurityException) {
                // Already revoked or provider did not persist it.
            }
        }
        result.success(null)
    }

    private fun copyUriToTemp(call: MethodCall, result: MethodChannel.Result) {
        val uri = requireUri(call)
        val target = validatedCacheFile(requireString(call, "targetPath"))
        val operationId = requireString(call, "operationId")
        runCopy(operationId, result, "read") { cancelled ->
            target.parentFile?.mkdirs()
            activity.contentResolver.openInputStream(uri).use { input ->
                if (input == null) throw IOException("Missing input stream")
                FileOutputStream(target).use { output -> copy(input, output, cancelled, operationId) }
            }
        }
    }

    private fun copyTempToUri(call: MethodCall, result: MethodChannel.Result) {
        val source = validatedCacheFile(requireString(call, "sourcePath"))
        if (!source.isFile) {
            result.error("file_not_found", "The generated result is no longer available.", null)
            return
        }
        val destination = requireContentUri(call, "destinationUri")
        val operationId = requireString(call, "operationId")
        runCopy(operationId, result, "write") { cancelled ->
            FileInputStream(source).use { input ->
                activity.contentResolver.openOutputStream(destination, "rwt").use { output ->
                    if (output == null) throw IOException("Missing output stream")
                    copy(input, output, cancelled, operationId)
                    output.flush()
                }
            }
        }
    }

    private fun runCopy(
        operationId: String,
        result: MethodChannel.Result,
        failureMode: String,
        action: (AtomicBoolean) -> Unit,
    ) {
        val cancelled = AtomicBoolean(false)
        cancellations[operationId] = cancelled
        executor.execute {
            try {
                action(cancelled)
                if (cancelled.get()) {
                    complete(result) { result.error("cancelled", "The copy was cancelled.", null) }
                } else {
                    complete(result) { result.success(null) }
                }
            } catch (_: SecurityException) {
                complete(result) { result.error("permission_revoked", "File access is no longer available.", null) }
            } catch (_: CopyCancelledException) {
                complete(result) { result.error("cancelled", "The copy was cancelled.", null) }
            } catch (_: Exception) {
                val code = if (failureMode == "write") "destination_write" else "file_not_found"
                complete(result) { result.error(code, "The file copy could not be completed.", null) }
            } finally {
                cancellations.remove(operationId)
            }
        }
    }

    private fun copy(
        input: java.io.InputStream,
        output: java.io.OutputStream,
        cancelled: AtomicBoolean,
        operationId: String,
    ) {
        val buffer = ByteArray(64 * 1024)
        var copied = 0L
        var lastProgress = 0L
        while (true) {
            if (cancelled.get()) throw CopyCancelledException()
            val read = input.read(buffer)
            if (read < 0) break
            output.write(buffer, 0, read)
            copied += read
            if (copied - lastProgress >= 1024 * 1024) {
                lastProgress = copied
                mainHandler.post {
                    channel.invokeMethod(
                        "copyProgress",
                        mapOf("operationId" to operationId, "bytesCopied" to copied),
                    )
                }
            }
        }
        mainHandler.post {
            channel.invokeMethod(
                "copyProgress",
                mapOf("operationId" to operationId, "bytesCopied" to copied),
            )
        }
    }

    private fun cancelCopy(call: MethodCall, result: MethodChannel.Result) {
        val operationId = requireString(call, "operationId")
        cancellations[operationId]?.set(true)
        result.success(null)
    }

    private fun metadata(uri: Uri): Map<String, Any?> {
        var name: String? = null
        var size: Long? = null
        var modified: Long? = null
        activity.contentResolver.query(
            uri,
            arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE, DocumentsContract.Document.COLUMN_LAST_MODIFIED),
            null,
            null,
            null,
        ).use { cursor: Cursor? ->
            if (cursor?.moveToFirst() == true) {
                name = cursor.stringOrNull(OpenableColumns.DISPLAY_NAME)
                size = cursor.longOrNull(OpenableColumns.SIZE)
                modified = cursor.longOrNull(DocumentsContract.Document.COLUMN_LAST_MODIFIED)
            }
        }
        val persisted = activity.contentResolver.persistedUriPermissions.firstOrNull { it.uri == uri }
        val authority = uri.authority
        val providerLabel = authority?.let { value ->
            activity.packageManager.resolveContentProvider(value, 0)
                ?.loadLabel(activity.packageManager)
                ?.toString()
        }
        return mapOf(
            "uri" to uri.toString(),
            "displayName" to (name ?: "document"),
            "mimeType" to activity.contentResolver.getType(uri),
            "sizeBytes" to size,
            "modifiedAtMillis" to modified,
            "persistedRead" to (persisted?.isReadPermission == true),
            "persistedWrite" to (persisted?.isWritePermission == true),
            "canRead" to canOpen(uri, "r"),
            "canWrite" to canOpen(uri, "rw"),
            "providerLabel" to providerLabel,
        )
    }

    private fun canOpen(uri: Uri, mode: String): Boolean = try {
        activity.contentResolver.openFileDescriptor(uri, mode).use { it != null }
    } catch (_: Exception) {
        false
    }

    private fun takePersistable(uri: Uri, flags: Int) {
        if (flags == 0) return
        activity.contentResolver.takePersistableUriPermission(uri, flags)
    }

    private fun validatedCacheFile(rawPath: String): File {
        val file = File(rawPath).canonicalFile
        val cache = activity.cacheDir.canonicalFile
        if (!file.path.startsWith(cache.path + File.separator)) {
            throw IllegalArgumentException("Path is outside the app cache")
        }
        return file
    }

    private fun requireUri(call: MethodCall): Uri = Uri.parse(requireString(call, "uri")).also {
        if (it.scheme != "content") throw IllegalArgumentException("Only content URIs are accepted")
    }

    private fun requireContentUri(call: MethodCall, key: String): Uri =
        Uri.parse(requireString(call, key)).also {
            if (it.scheme != "content") throw IllegalArgumentException("Only content URIs are accepted")
        }

    private fun requireString(call: MethodCall, key: String): String {
        val value = call.argument<String>(key)?.trim()
        if (value.isNullOrEmpty()) throw IllegalArgumentException("Missing $key")
        return value
    }

    private fun ensureNoPending(result: MethodChannel.Result): Unit? {
        if (pending != null) {
            result.error("busy", "A document picker is already open.", null)
            return null
        }
        return Unit
    }

    private fun complete(result: MethodChannel.Result, action: () -> Unit) {
        mainHandler.post(action)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        executor.shutdownNow()
        pending?.result?.error("cancelled", "The activity was closed.", null)
        pending = null
    }

    private fun Cursor.stringOrNull(column: String): String? {
        val index = getColumnIndex(column)
        return if (index >= 0 && !isNull(index)) getString(index) else null
    }

    private fun Cursor.longOrNull(column: String): Long? {
        val index = getColumnIndex(column)
        return if (index >= 0 && !isNull(index)) getLong(index) else null
    }

    private data class PendingRequest(val requestCode: Int, val result: MethodChannel.Result)
    private class CopyCancelledException : IOException()

    private companion object {
        const val CHANNEL = "dev.fileworkbench.local/documents"
        const val PICK_DOCUMENTS = 4701
        const val CREATE_DOCUMENT = 4702
    }
}
