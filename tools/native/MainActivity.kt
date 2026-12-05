package com.israr.memzy

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelId = "memzy_updates"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "memzy/native").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "shareWhatsApp" -> result.success(
                        shareWhatsApp(call.argument<String>("path") ?: "", call.argument<String>("mime") ?: "*/*", call.argument<String>("text") ?: "")
                    )
                    "stickerDir" -> {
                        val d = File(filesDir, "stickers")
                        d.mkdirs()
                        result.success(d.absolutePath)
                    }
                    "addStickerPack" -> result.success(addStickerPack(call.argument<String>("id") ?: "", call.argument<String>("name") ?: ""))
                    "notify" -> {
                        notifyUser(call.argument<Int>("id") ?: 1, call.argument<String>("title") ?: "Memzy", call.argument<String>("body") ?: "")
                        result.success(true)
                    }
                    "askNotify" -> {
                        if (Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission("android.permission.POST_NOTIFICATIONS") != PackageManager.PERMISSION_GRANTED) {
                            requestPermissions(arrayOf("android.permission.POST_NOTIFICATIONS"), 77)
                        }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("memzy", e.message, null)
            }
        }
    }

    private fun installed(pkg: String): Boolean = try {
        packageManager.getPackageInfo(pkg, 0)
        true
    } catch (e: Exception) {
        false
    }

    private fun whatsappPackage(): String? = when {
        installed("com.whatsapp") -> "com.whatsapp"
        installed("com.whatsapp.w4b") -> "com.whatsapp.w4b"
        else -> null
    }

    private fun shareWhatsApp(path: String, mime: String, text: String): Boolean {
        val pkg = whatsappPackage() ?: return false
        val uri: Uri = FileProvider.getUriForFile(this, "$packageName.memzy.files", File(path))
        val i = Intent(Intent.ACTION_SEND).apply {
            type = mime
            putExtra(Intent.EXTRA_STREAM, uri)
            if (text.isNotEmpty()) putExtra(Intent.EXTRA_TEXT, text)
            setPackage(pkg)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        startActivity(i)
        return true
    }

    /** 0 = WhatsApp opened, 1 = WhatsApp not installed */
    private fun addStickerPack(id: String, name: String): Int {
        val pkg = whatsappPackage() ?: return 1
        val i = Intent().apply {
            action = "com.whatsapp.intent.action.ENABLE_STICKER_PACK"
            putExtra("sticker_pack_id", id)
            putExtra("sticker_pack_authority", "$packageName.stickercontentprovider")
            putExtra("sticker_pack_name", name)
            setPackage(pkg)
        }
        startActivityForResult(i, 200)
        return 0
    }

    private fun notifyUser(id: Int, title: String, body: String) {
        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(channelId) == null) {
            nm.createNotificationChannel(NotificationChannel(channelId, "Memzy updates", NotificationManager.IMPORTANCE_HIGH))
        }
        val open = Intent(this, MainActivity::class.java).apply { flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP }
        val pi = PendingIntent.getActivity(this, id, open, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        @Suppress("DEPRECATION")
        val b = if (Build.VERSION.SDK_INT >= 26) android.app.Notification.Builder(this, channelId) else android.app.Notification.Builder(this)
        b.setSmallIcon(android.R.drawable.stat_notify_chat)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(android.app.Notification.BigTextStyle().bigText(body))
            .setAutoCancel(true)
            .setContentIntent(pi)
        nm.notify(id, b.build())
    }
}
