# Build Pipeline

- Engine: Godot 4.8 stable.
- Language: GDScript only.
- CI runner: GitHub Actions ubuntu-22.04.
- Java: OpenJDK 17.
- Android SDK components: platform-tools, build-tools 36.1.0, platforms android-36, cmdline-tools latest, NDK 29.0.14206865, CMake 3.22.1.
- Export template: matching Godot 4.8 stable template.
- Export preset: Android; package id `com.ariomax.mehrshekan`.
- Artifact: `mehrshekan/build/mehrshekan-debug.apk`.
- Debug APK is for local review/testing, not store release.
- Workflow checks editor import, headless scene startup, then exports and uploads the APK artifact.

## Official Godot requirements
Godot 4.8 Android export docs specify OpenJDK 17 and the listed Android SDK/NDK/build-tools versions. The workflow follows that documented baseline.
