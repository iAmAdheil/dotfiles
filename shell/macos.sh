# shellcheck shell=sh
# macOS-only environment. Loaded at the end of env.sh. No aliases here (see aliases.sh).

export PKG_CONFIG_PATH="/opt/homebrew/opt/openssl@3/lib/pkgconfig"

# grep: macOS grep reads only GREP_COLOR (the match color). Bold yellow.
export GREP_COLOR="1;33"

# /bin/bash (3.2) prints "The default interactive shell is now zsh" at start. Stop that.
export BASH_SILENCE_DEPRECATION_WARNING=1

# Android SDK lives on the external SSD. The folders join PATH only while it is mounted.
# ~/.android/avd is a symlink to "/Volumes/Extreme SSD/.android/avd".
export ANDROID_SDK_ROOT="/Volumes/Extreme SSD/android-studio"
export ANDROID_HOME="$ANDROID_SDK_ROOT"
path_append "$ANDROID_SDK_ROOT/emulator"
path_append "$ANDROID_SDK_ROOT/platform-tools"

path_append /usr/local/mysql/bin
path_append /opt/local/mysql/bin
