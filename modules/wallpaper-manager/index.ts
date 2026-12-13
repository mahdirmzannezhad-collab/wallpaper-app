import { requireNativeModule } from "expo-modules-core";

export type WallpaperTarget = "home" | "lock" | "both";

type WallpaperManagerModule = {
  setWallpaper(imageUri: string, target: WallpaperTarget): Promise<boolean>;
};

export default requireNativeModule<WallpaperManagerModule>("WallpaperHelper");
