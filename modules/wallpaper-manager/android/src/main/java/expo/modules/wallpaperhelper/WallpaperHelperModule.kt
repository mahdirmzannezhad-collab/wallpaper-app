package expo.modules.wallpaperhelper

import android.app.WallpaperManager
import android.net.Uri
import android.os.Build
import expo.modules.kotlin.modules.Module
import expo.modules.kotlin.modules.ModuleDefinition
import java.io.File

class WallpaperHelperModule : Module() {
  override fun definition() = ModuleDefinition {
    Name("WallpaperHelper")

    AsyncFunction("setWallpaper") { imageUri: String, target: String ->
      val context = appContext.reactContext
        ?: throw IllegalStateException("برنامه در دسترس نیست.")

      val parsedUri = Uri.parse(imageUri)
      val inputStream = when (parsedUri.scheme) {
        "file" -> {
          val path = parsedUri.path ?: throw IllegalArgumentException("مسیر تصویر نامعتبر است.")
          File(path).inputStream()
        }
        "content" -> {
          context.contentResolver.openInputStream(parsedUri)
            ?: throw IllegalArgumentException("فایل تصویر خوانده نشد.")
        }
        null, "" -> File(imageUri).inputStream()
        else -> throw IllegalArgumentException("نوع آدرس تصویر پشتیبانی نمی‌شود.")
      }

      val which = when (target) {
        "home" -> WallpaperManager.FLAG_SYSTEM
        "lock" -> WallpaperManager.FLAG_LOCK
        "both" -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
        else -> throw IllegalArgumentException("محل تنظیم والپیپر نامعتبر است.")
      }

      inputStream.use { stream ->
        val manager = WallpaperManager.getInstance(context)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
          manager.setStream(stream, null, true, which)
        } else {
          if (target != "home") {
            throw UnsupportedOperationException("تنظیم صفحه قفل در این نسخه اندروید پشتیبانی نمی‌شود.")
          }
          manager.setStream(stream)
        }
      }
      true
    }
  }
}
