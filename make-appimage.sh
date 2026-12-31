#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q quantumlauncher-bin | awk '{print $2; exit}') # example command to get version of application here
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/256x256/apps/quantumlauncher.png
export DESKTOP=/usr/share/applications/quantumlauncher.desktop
export DEPLOY_OPENGL=1
export DEPLOY_VULKAN=1
export DEPLOY_PULSE=1
export APPNAME=QuantumLauncher
export ANYLINUX_INTERCEPT_EXECVE_PATHS='${XDG_DATA_HOME:-$HOME/.local/share}'

# Deploy dependencies
quick-sharun /usr/bin/quantumlauncher /usr/lib/libSDL3.so* /usr/bin/env

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
quick-sharun --test ./dist/*.AppImage
