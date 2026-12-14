package expo.modules.wallpaperhelper

import android.app.WallpaperManager
import android.net.Uri
import android.os.Build
import expo.modules.kotlin.modules.Module
import expo.modules.kotlin.modules.ModuleDefinition
import java.io.File
import java.io.FileInputStream
import java.io.InputStream

class WallpaperHelperModule : Module() {
  override fun definition() = ModuleDefinition {
    Name("WallpaperHelper")

    AsyncFunction("setWallpaper") { imageUri: String, target: String ->
      val context = appContext.reactContext?.applicationContext
        ?: throw IllegalStateException("برنامه در دسترس نیست.")
      val manager = WallpaperManager.getInstance(context)

      if (!manager.isWallpaperSupported) {
        throw IllegalStateException("این دستگاه تنظیم والپیپر از طریق برنامه را پشتیبانی نمی‌کند.")
      }
      if (!manager.isSetWallpaperAllowed) {
        throw SecurityException("سیستم اجازهٔ تغییر والپیپر را نمی‌دهد.")
      }

      fun openImage(): InputStream {
        val uri = Uri.parse(imageUri)
        if (uri.scheme == "content" || uri.scheme == "file") {
          return context.contentResolver.openInputStream(uri)
            ?: throw IllegalArgumentException("فایل تصویر باز نشد: $imageUri")
        }

        // Expo may pass the generated Android drawable resource name for a bundled image
        // (for example: assets_wallpapers_<asset-id>) instead of a file/content URI.
        val resourceName = imageUri.substringAfterLast('/').substringBefore('?')
          .replace(Regex("[^A-Za-z0-9_]"), "_")
        val drawableId = context.resources.getIdentifier(resourceName, "drawable", context.packageName)
        if (drawableId != 0) return context.resources.openRawResource(drawableId)

        val mipmapId = context.resources.getIdentifier(resourceName, "mipmap", context.packageName)
        if (mipmapId != 0) return context.resources.openRawResource(mipmapId)

        val file = File(imageUri)
        if (file.isFile) return FileInputStream(file)

        throw IllegalArgumentException("تصویر بسته‌بندی‌شده در برنامه پیدا نشد: $imageUri")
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
