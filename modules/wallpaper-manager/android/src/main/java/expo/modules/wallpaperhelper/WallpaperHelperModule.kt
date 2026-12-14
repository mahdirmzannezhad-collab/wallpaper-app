package expo.modules.wallpaperhelper

import android.app.WallpaperManager
import android.net.Uri
import android.os.Build
import java.io.FileNotFoundException
import java.io.InputStream
import expo.modules.kotlin.modules.Module
import expo.modules.kotlin.modules.ModuleDefinition

class WallpaperHelperModule : Module() {
  override fun definition() = ModuleDefinition {
    Name("WallpaperHelper")

    AsyncFunction("setWallpaper") { imageUri: String, target: String ->
      val context = appContext.reactContext?.applicationContext
        ?: throw IllegalStateException("برنامه در دسترس نیست.")
      val uri = Uri.parse(imageUri)
      val manager = WallpaperManager.getInstance(context)

      if (!manager.isWallpaperSupported) {
        throw IllegalStateException("این دستگاه تنظیم والپیپر از طریق برنامه را پشتیبانی نمی‌کند.")
      }
      if (!manager.isSetWallpaperAllowed) {
        throw SecurityException("سیستم اجازهٔ تغییر والپیپر را نمی‌دهد.")
      }

      // Expo bundled assets can arrive as an Android drawable resource name
      // (for example: assets_wallpapers_<hash>) rather than a file/content URI.
      fun openImage(): InputStream {
        val scheme = uri.scheme
        if (scheme == "content" || scheme == "file" || scheme == "android.resource") {
          return context.contentResolver.openInputStream(uri)
            ?: throw FileNotFoundException("فایل تصویر از مسیر انتخاب‌شده باز نشد: $imageUri")
        }

        val resourceName = uri.lastPathSegment ?: imageUri
        val drawableId = context.resources.getIdentifier(resourceName, "drawable", context.packageName)
        if (drawableId != 0) return context.resources.openRawResource(drawableId)

        val rawId = context.resources.getIdentifier(resourceName, "raw", context.packageName)
        if (rawId != 0) return context.resources.openRawResource(rawId)

        val candidates = listOf(resourceName, "wallpapers/$resourceName")
        for (candidate in candidates) {
          try {
            return context.assets.open(candidate)
          } catch (_: Exception) {
            // Try the next bundled-asset location.
          }
        }
        throw FileNotFoundException("تصویر در فایل‌های داخلی برنامه پیدا نشد. مسیر دریافتی: $imageUri")
      }

      fun apply(which: Int) {
        openImage().use { stream ->
          if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            manager.setStream(stream, null, true, which)
          } else {
            if (which != WallpaperManager.FLAG_SYSTEM) {
              throw UnsupportedOperationException("تنظیم صفحهٔ قفل در این نسخهٔ اندروید پشتیبانی نمی‌شود.")
            }
            manager.setStream(stream)
          }
        }
      }

      when (target) {
        "home" -> apply(WallpaperManager.FLAG_SYSTEM)
        "lock" -> apply(WallpaperManager.FLAG_LOCK)
        "both" -> {
          apply(WallpaperManager.FLAG_SYSTEM)
          apply(WallpaperManager.FLAG_LOCK)
        }
        else -> throw IllegalArgumentException("محل تنظیم والپیپر نامعتبر است.")
      }
      true
    }
  }
}
