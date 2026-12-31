#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	dbus              \
	libx11            \
	libxcursor        \
	libxi             \
	libxkbcommon      \
	libxkbcommon-x11  \
	libxrandr         \
	pkgconf           \
	rust              \
	wayland           \
	wayland-protocols

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

# Comment this out if you need an AUR package
#make-aur-package PACKAGENAME

# If the application needs to be manually built that has to be done down here

echo "Building QuantumLauncher..."
echo "---------------------------------------------------------------"
REPO=https://github.com/Mrmayman/quantumlauncher
TAG=$(git ls-remote --tags --refs --sort=-v:refname "$REPO" |
	awk -F/ '{print $NF}' | grep -E '^v?[0-9]+(\.[0-9]+)*$' | head -n 1)
git clone --branch "$TAG" --single-branch --depth 1 "$REPO" ./quantumlauncher && (
	cd ./quantumlauncher

	echo "${TAG#v}" > ~/version

	cargo build --locked --release

	cp -v ./target/release/quantum_launcher /usr/bin/quantum-launcher
	chmod +x /usr/bin/quantum-launcher
	cp -v ./assets/freedesktop/quantum-launcher.desktop /usr/share/applications
	icon_dir=/usr/share/icons/hicolor/256x256/apps
	mkdir -p "$icon_dir"
	cp -v ./assets/icon/256x256/ql_logo.png \
		"$icon_dir"/io.github.Mrmayman.QuantumLauncher.png
)

# if you also have to make nightly releases check for DEVEL_RELEASE = 1
#
# if [ "${DEVEL_RELEASE-}" = 1 ]; then
# 	nightly build steps
# else
# 	regular build steps
# fi
