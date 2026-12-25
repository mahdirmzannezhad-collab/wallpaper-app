# CI retry

This trigger follows two CI fixes: install only the available Android `platform-tools` package during setup, then install the documented Godot Android SDK components in the next step; disable pipefail only while piping `yes` to `sdkmanager --licenses` to avoid a harmless SIGPIPE being treated as the command failure.