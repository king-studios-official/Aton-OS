#!/usr/bin/env bash
set -e

echo "=========================================="
echo "  Aton-OS Automated Dependency Installer"
echo "=========================================="

# 1. Install system build tools & graphics libraries (SDL2, OpenGL ES, DRM/KMS)
if command -v apt-get >/dev/null 2>&1; then
    echo "[1/2] Detected Debian/Ubuntu-based system. Installing packages..."
    sudo apt-get update
    sudo apt-get install -y build-essential git cmake pkg-config \
        libsdl2-dev libgles2-mesa-dev libdrm-dev libgbm-dev
elif command -v pacman >/dev/null 2>&1; then
    echo "[1/2] Detected Arch-based system. Installing packages..."
    sudo pacman -Syu --noconfirm base-devel git cmake pkgconf \
        sdl2 mesa libdrm
elif command -v dnf >/dev/null 2>&1; then
    echo "[1/2] Detected Fedora/RHEL-based system. Installing packages..."
    sudo dnf install -y gcc gcc-c++ make git cmake pkg-config \
        SDL2-devel mesa-libGLES-devel libdrm-devel
else
    echo "Unsupported package manager. Please check requirements.md manually."
    exit 1
fi

# 2. Automatically vendor Dear ImGui (MIT License) into third_party/imgui
echo "[2/2] Fetching Dear ImGui into third_party/imgui..."
mkdir -p third_party
if [ ! -d "third_party/imgui" ]; then
    git clone --depth 1 https://github.com third_party/imgui
else
    echo "Dear ImGui already exists in third_party/imgui."
fi

echo "Done! All Aton-OS build requirements are installed."
