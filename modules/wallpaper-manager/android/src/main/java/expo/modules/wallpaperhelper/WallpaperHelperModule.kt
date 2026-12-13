package expo.modules.wallpaperhelper

import android.app.WallpaperManager
import android.net.Uri
import android.os.Build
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

      fun openImage() = context.contentResolver.openInputStream(uri)
        ?: throw IllegalArgumentException("فایل تصویر باز نشد: $uri")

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
