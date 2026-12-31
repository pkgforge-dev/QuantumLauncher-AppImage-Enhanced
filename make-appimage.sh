#!/bin/sh

set -eu

ARCH=$(uname -m)
export ARCH
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/256x256/apps/io.github.Mrmayman.QuantumLauncher.png
export DESKTOP=/usr/share/applications/quantum-launcher.desktop
export DEPLOY_OPENGL=1
export DEPLOY_VULKAN=1
export DEPLOY_PULSE=1
export APPNAME=QuantumLauncher

# This Minecraft launcher downloads a dynamic Java runtime to the user's HOME,
# which is not guaranteed to work on every distro. Intercept execve calls so
# the runtime goes through sharun with the bundled loader and libraries instead.
export ANYLINUX_INTERCEPT_EXECVE_PATHS='${XDG_DATA_HOME:-$HOME/.local/share}'

# Deploy dependencies
quick-sharun /usr/bin/quantum-launcher /usr/lib/libSDL3.so*

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
quick-sharun --test ./dist/*.AppImage
