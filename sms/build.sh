#!/usr/bin/env bash
# Builds scrcpy from source on the mini and downloads nothing:
#   - the server with the bare Android SDK tools (aidl, javac, d8), through upstream's
#     server/build_without_gradle.sh, so no Gradle and nothing from Maven;
#   - the client with meson against Homebrew's ffmpeg, sdl3 and libusb, using that server.
# Output: build-sms/app/scrcpy and build-sms/server/scrcpy-server. Run it with sms/tv.sh.
# Needs: Homebrew meson, ninja, pkg-config, openjdk@17, android-commandlinetools with the
# platform the server compiles against (ANDROID_PLATFORM, upstream's default 37.2).
set -euo pipefail
cd "$(dirname "$0")/.."

export ANDROID_HOME="${ANDROID_HOME:-/opt/homebrew/share/android-commandlinetools}"
export JAVA_HOME="${JAVA_HOME:-/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home}"
export PATH="$JAVA_HOME/bin:/opt/homebrew/bin:$PATH"
# Upstream's script defaults to build-tools 37.0.0; 34.0.0 is the one sms-tv already uses.
export ANDROID_PLATFORM="${ANDROID_PLATFORM:-37.2}"
export ANDROID_BUILD_TOOLS="${ANDROID_BUILD_TOOLS:-34.0.0}"

BUILD_DIR=build-server bash server/build_without_gradle.sh

rm -rf build-sms
meson setup build-sms --buildtype=release --strip -Db_lto=true \
    -Dcompile_server=false -Dprebuilt_server=build-server/scrcpy-server
ninja -C build-sms
echo "built build-sms/app/scrcpy $(build-sms/app/scrcpy --version | head -1)"
