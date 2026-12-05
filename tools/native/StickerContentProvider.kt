package com.israr.memzy

import android.content.ContentProvider
import android.content.ContentValues
import android.content.UriMatcher
import android.content.res.AssetFileDescriptor
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import android.os.ParcelFileDescriptor
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/**
 * Serves sticker packs (downloaded by the app into files/stickers) to WhatsApp.
 * Format follows WhatsApp's official sticker app sample.
 */
class StickerContentProvider : ContentProvider() {
    private lateinit var authority: String
    private val matcher = UriMatcher(UriMatcher.NO_MATCH)

    override fun onCreate(): Boolean {
        authority = context!!.packageName + ".stickercontentprovider"
        matcher.addURI(authority, "metadata", METADATA)
        matcher.addURI(authority, "metadata/*", METADATA_SINGLE)
        matcher.addURI(authority, "stickers/*", STICKERS)
        matcher.addURI(authority, "stickers_asset/*/*", STICKER_FILE)
        return true
    }

    private fun root() = File(context!!.filesDir, "stickers")

    private fun packs(): List<JSONObject> = try {
        val f = File(root(), "contents.json")
        if (!f.exists()) emptyList() else {
            val arr: JSONArray = JSONObject(f.readText()).optJSONArray("packs") ?: JSONArray()
            (0 until arr.length()).map { arr.getJSONObject(it) }
        }
    } catch (e: Exception) {
        emptyList()
    }

    override fun query(uri: Uri, projection: Array<String>?, selection: String?, selectionArgs: Array<String>?, sortOrder: String?): Cursor? {
        return when (matcher.match(uri)) {
            METADATA -> packCursor(packs())
            METADATA_SINGLE -> packCursor(packs().filter { it.optString("id") == uri.lastPathSegment })
            STICKERS -> stickerCursor(packs().firstOrNull { it.optString("id") == uri.lastPathSegment })
            else -> null
        }
    }

    private fun packCursor(list: List<JSONObject>): Cursor {
        val c = MatrixCursor(arrayOf(
            "sticker_pack_identifier", "sticker_pack_name", "sticker_pack_publisher", "sticker_pack_icon",
            "android_play_store_link", "ios_app_download_link", "sticker_pack_publisher_email",
            "sticker_pack_publisher_website", "sticker_pack_privacy_policy_website", "sticker_pack_license_agreement_website",
            "image_data_version", "whatsapp_will_not_cache_stickers", "animated_sticker_pack"
        ))
        for (p in list) {
            c.addRow(arrayOf<Any>(
                p.optString("id"), p.optString("name"), p.optString("publisher", "Memzy"), p.optString("tray", "tray.png"),
                "", "", "", "", "", "",
                p.optString("version", "1"), 0, 0
            ))
        }
        c.setNotificationUri(context!!.contentResolver, Uri.parse("content://$authority/metadata"))
        return c
    }

    private fun stickerCursor(p: JSONObject?): Cursor {
        val c = MatrixCursor(arrayOf("sticker_file_name", "sticker_emoji", "sticker_accessibility_text"))
        val arr = p?.optJSONArray("stickers") ?: JSONArray()
        for (i in 0 until arr.length()) {
            val s = arr.getJSONObject(i)
            c.addRow(arrayOf<Any>(s.optString("file"), s.optString("emoji", "😂"), ""))
        }
        return c
    }

    override fun openAssetFile(uri: Uri, mode: String): AssetFileDescriptor? {
        if (matcher.match(uri) != STICKER_FILE) return null
        val seg = uri.pathSegments
        if (seg.size != 3) return null
        val id = seg[1]
        val name = seg[2]
        if (id.contains("..") || name.contains("..") || name.contains("/")) return null
        val f = File(File(root(), id), name)
        if (!f.exists()) return null
        val pfd = ParcelFileDescriptor.open(f, ParcelFileDescriptor.MODE_READ_ONLY)
        return AssetFileDescriptor(pfd, 0, AssetFileDescriptor.UNKNOWN_LENGTH)
    }

    override fun getType(uri: Uri): String? = when (matcher.match(uri)) {
        METADATA -> "vnd.android.cursor.dir/vnd.$authority.metadata"
        METADATA_SINGLE -> "vnd.android.cursor.item/vnd.$authority.metadata"
        STICKERS -> "vnd.android.cursor.dir/vnd.$authority.stickers"
        STICKER_FILE -> if (uri.lastPathSegment?.endsWith(".png") == true) "image/png" else "image/webp"
        else -> null
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<String>?): Int = 0
    override fun update(uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<String>?): Int = 0

    companion object {
        private const val METADATA = 1
        private const val METADATA_SINGLE = 2
        private const val STICKERS = 3
        private const val STICKER_FILE = 4
    }
}
