# Android build fix

The setup-android action was configured to install the legacy SDK package `tools`, which no longer exists in the current SDK repository. The workflow now requests only `platform-tools`; the dedicated sdkmanager step installs the supported toolchain.