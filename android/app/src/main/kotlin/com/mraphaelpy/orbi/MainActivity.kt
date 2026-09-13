package com.mraphaelpy.orbi

import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import android.os.storage.StorageManager
import android.provider.MediaStore
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val worker = Executors.newFixedThreadPool(2)
    private val main = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "orbi/native")
            .setMethodCallHandler { call, result -> handle(call, result) }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "hasAllFilesAccess" -> result.success(hasAllFilesAccess())
            "requestAllFilesAccess" -> {
                requestAllFilesAccess()
                result.success(null)
            }
            "storageVolumes" -> background(result) { storageVolumes() }
            "mediaSearch" -> background(result) { mediaSearch(call) }
            "scanPaths" -> {
                val paths = call.argument<List<String>>("paths") ?: emptyList()
                if (paths.isNotEmpty()) {
                    MediaScannerConnection.scanFile(applicationContext, paths.toTypedArray(), null, null)
                }
                result.success(null)
            }
            "listApps" -> background(result) { listApps(call.argument<Boolean>("system") ?: false) }
            "appIcon" -> background(result) { appIcon(call.argument<String>("package")!!) }
            "launchApp" -> {
                val intent = packageManager.getLaunchIntentForPackage(call.argument<String>("package")!!)
                if (intent != null) startActivity(intent)
                result.success(intent != null)
            }
            "appDetails" -> {
                startActivity(
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                        .setData(Uri.parse("package:" + call.argument<String>("package")))
                )
                result.success(null)
            }
            "uninstallApp" -> {
                @Suppress("DEPRECATION")
                startActivity(
                    Intent(Intent.ACTION_UNINSTALL_PACKAGE)
                        .setData(Uri.parse("package:" + call.argument<String>("package")))
                )
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun background(result: MethodChannel.Result, block: () -> Any?) {
        worker.execute {
            try {
                val value = block()
                main.post { result.success(value) }
            } catch (e: Exception) {
                main.post { result.error("native_error", e.message, null) }
            }
        }
    }

    private fun hasAllFilesAccess(): Boolean =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Environment.isExternalStorageManager()
        } else {
            checkSelfPermission(android.Manifest.permission.READ_EXTERNAL_STORAGE) ==
                PackageManager.PERMISSION_GRANTED
        }

    private fun requestAllFilesAccess() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                startActivity(
                    Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION)
                        .setData(Uri.parse("package:$packageName"))
                )
            } catch (e: Exception) {
                startActivity(Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION))
            }
        } else {
            requestPermissions(
                arrayOf(
                    android.Manifest.permission.READ_EXTERNAL_STORAGE,
                    android.Manifest.permission.WRITE_EXTERNAL_STORAGE,
                ),
                1,
            )
        }
    }

    private fun storageVolumes(): List<Map<String, Any?>> {
        val volumes = mutableListOf<Map<String, Any?>>()
        val seen = mutableSetOf<String>()
        val sm = getSystemService(STORAGE_SERVICE) as StorageManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            for (v in sm.storageVolumes) {
                val dir = v.directory ?: continue
                if (seen.add(dir.absolutePath)) {
                    volumes.add(volumeInfo(dir, v.getDescription(this), v.isRemovable, v.isPrimary))
                }
            }
        }
        if (volumes.isEmpty()) {
            getExternalFilesDirs(null).filterNotNull().forEachIndexed { i, f ->
                val root = f.absolutePath.substringBefore("/Android/data/")
                if (seen.add(root)) {
                    volumes.add(volumeInfo(File(root), getString(if (i == 0) R.string.internal_storage else R.string.sd_card), i > 0, i == 0))
                }
            }
        }
        return volumes
    }

    private fun volumeInfo(dir: File, label: String, removable: Boolean, primary: Boolean): Map<String, Any?> {
        val stat = try { StatFs(dir.absolutePath) } catch (e: Exception) { null }
        return mapOf(
            "path" to dir.absolutePath,
            "label" to label,
            "total" to (stat?.totalBytes ?: 0L),
            "free" to (stat?.availableBytes ?: 0L),
            "removable" to removable,
            "primary" to primary,
        )
    }

    private fun mediaSearch(call: MethodCall): List<Map<String, Any?>> {
        val root = (call.argument<String>("root") ?: "/").trimEnd('/') + "/"
        val keywords = call.argument<List<String>>("keywords") ?: emptyList()
        val category = call.argument<String>("category")
        val extensions = call.argument<List<String>>("extensions") ?: emptyList()
        val minSize = (call.argument<Number>("minSize") ?: -1).toLong()
        val maxSize = (call.argument<Number>("maxSize") ?: -1).toLong()
        val minDate = (call.argument<Number>("minDate") ?: -1).toLong()
        val maxDate = (call.argument<Number>("maxDate") ?: -1).toLong()
        val showHidden = call.argument<Boolean>("showHidden") ?: false
        val limit = (call.argument<Number>("limit") ?: 5000).toInt()

        val where = StringBuilder("${MediaStore.MediaColumns.DATA} LIKE ? ESCAPE '\\'")
        val args = mutableListOf(escapeLike(root) + "%")

        when (category) {
            "image" -> where.append(" AND ${MediaStore.Files.FileColumns.MEDIA_TYPE}=${MediaStore.Files.FileColumns.MEDIA_TYPE_IMAGE}")
            "music" -> where.append(" AND ${MediaStore.Files.FileColumns.MEDIA_TYPE}=${MediaStore.Files.FileColumns.MEDIA_TYPE_AUDIO}")
            "video" -> where.append(" AND ${MediaStore.Files.FileColumns.MEDIA_TYPE}=${MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO}")
        }
        if (extensions.isNotEmpty()) {
            where.append(" AND (")
            extensions.forEachIndexed { i, ext ->
                if (i > 0) where.append(" OR ")
                where.append("${MediaStore.MediaColumns.DATA} LIKE ? ESCAPE '\\'")
                args.add("%." + escapeLike(ext))
            }
            where.append(")")
        }
        if (keywords.isNotEmpty()) {
            where.append(" AND (")
            keywords.forEachIndexed { i, kw ->
                if (i > 0) where.append(" OR ")
                where.append("${MediaStore.MediaColumns.DISPLAY_NAME} LIKE ? ESCAPE '\\'")
                args.add("%" + escapeLike(kw) + "%")
            }
            where.append(")")
        }
        if (minSize >= 0) { where.append(" AND ${MediaStore.MediaColumns.SIZE}>=?"); args.add(minSize.toString()) }
        if (maxSize >= 0) { where.append(" AND ${MediaStore.MediaColumns.SIZE}<=?"); args.add(maxSize.toString()) }
        if (minDate >= 0) { where.append(" AND ${MediaStore.MediaColumns.DATE_MODIFIED}>=?"); args.add((minDate / 1000).toString()) }
        if (maxDate >= 0) { where.append(" AND ${MediaStore.MediaColumns.DATE_MODIFIED}<=?"); args.add((maxDate / 1000).toString()) }
        if (!showHidden) where.append(" AND ${MediaStore.MediaColumns.DATA} NOT LIKE '%/.%'")

        val projection = arrayOf(
            MediaStore.MediaColumns.DATA,
            MediaStore.MediaColumns.SIZE,
            MediaStore.MediaColumns.DATE_MODIFIED,
        )
        val out = mutableListOf<Map<String, Any?>>()
        contentResolver.query(
            MediaStore.Files.getContentUri("external"),
            projection,
            where.toString(),
            args.toTypedArray(),
            "${MediaStore.MediaColumns.DATE_MODIFIED} DESC",
        )?.use { c ->
            while (c.moveToNext() && out.size < limit) {
                val path = c.getString(0) ?: continue
                val file = File(path)
                if (!file.isFile) continue
                out.add(mapOf("path" to path, "size" to c.getLong(1), "modified" to c.getLong(2) * 1000))
            }
        }
        return out
    }

    private fun escapeLike(s: String) = s.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")

    private fun listApps(includeSystem: Boolean): List<Map<String, Any?>> {
        val pm = packageManager
        @Suppress("DEPRECATION")
        val packages = pm.getInstalledPackages(0)
        return packages.mapNotNull { p ->
            val ai = p.applicationInfo ?: return@mapNotNull null
            val system = (ai.flags and ApplicationInfo.FLAG_SYSTEM) != 0
            if (system && !includeSystem) return@mapNotNull null
            val apk = File(ai.sourceDir)
            mapOf(
                "package" to p.packageName,
                "label" to ai.loadLabel(pm).toString(),
                "version" to (p.versionName ?: ""),
                "apkPath" to ai.sourceDir,
                "size" to apk.length(),
                "system" to system,
                "installed" to p.firstInstallTime,
                "updated" to p.lastUpdateTime,
            )
        }.sortedBy { (it["label"] as String).lowercase() }
    }

    private fun appIcon(pkg: String): ByteArray {
        val drawable = packageManager.getApplicationIcon(pkg)
        val size = 96
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, size, size)
        drawable.draw(canvas)
        val out = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
        return out.toByteArray()
    }
}
