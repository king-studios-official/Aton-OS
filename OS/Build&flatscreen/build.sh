#!/usr/bin/env bash
set -e

SUB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS_DIR="$(dirname "$SUB_DIR")"
cd "$SUB_DIR"

echo "=========================================="
echo "  Aton-OS 1-Click Builder & Test Launcher"
echo "=========================================="

# 1. Auto-install dependencies if Dear ImGui isn't present
if [ ! -d "$OS_DIR/imgui" ]; then
    chmod +x "$OS_DIR/requirementsdownloader.sh"
    (cd "$OS_DIR" && ./requirementsdownloader.sh)
fi

# 2. Stage clean rootfs
rm -rf "$SUB_DIR/build"
mkdir -p "$SUB_DIR/build/rootfs/sbin" "$SUB_DIR/build/rootfs/usr/bin" "$SUB_DIR/build/rootfs/etc/aton" \
         "$SUB_DIR/build/rootfs/proc" "$SUB_DIR/build/rootfs/sys" "$SUB_DIR/build/rootfs/dev"

# 3. Compile Recovery & Flatscreen UI from this subfolder
echo "[1/3] Compiling aton-recovery & aton-setup-ui..."
gcc -O2 -Wall "$SUB_DIR/aton_recovery.c" -I"$SUB_DIR" -o "$SUB_DIR/build/rootfs/sbin/aton-recovery"

g++ -O2 -Wall \
    "$SUB_DIR/aton_flatscreen_setup.cpp" \
    "$OS_DIR/imgui/imgui.cpp" \
    "$OS_DIR/imgui/imgui_draw.cpp" \
    "$OS_DIR/imgui/imgui_tables.cpp" \
    "$OS_DIR/imgui/imgui_widgets.cpp" \
    "$OS_DIR/imgui/backends/imgui_impl_sdl2.cpp" \
    "$OS_DIR/imgui/backends/imgui_impl_opengl3.cpp" \
    -I"$SUB_DIR" -I"$OS_DIR/imgui" -I"$OS_DIR/imgui/backends" \
    $(sdl2-config --cflags --libs) -lGLESv2 -ldl \
    -o "$SUB_DIR/build/rootfs/usr/bin/aton-setup-ui"

# 4. Install /init and set permissions
echo "[2/3] Installing /init with 10s boot timer..."
cp "$OS_DIR/init" "$SUB_DIR/build/rootfs/init"
chmod +x "$SUB_DIR/build/rootfs/init" \
         "$SUB_DIR/build/rootfs/sbin/aton-recovery" \
         "$SUB_DIR/build/rootfs/usr/bin/aton-setup-ui"

# 5. Pack standalone .IMG
echo "[3/3] Packing aton-os.img..."
dd if=/dev/zero of="$SUB_DIR/build/aton-os.img" bs=1M count=256 status=none
mkfs.ext4 -F -q -d "$SUB_DIR/build/rootfs" "$SUB_DIR/build/aton-os.img"

echo ""
echo "Build complete! Output: $SUB_DIR/build/aton-os.img"
echo "------------------------------------------"
echo "Select an action in CMD:"
echo "  [1] Test Boot Environment Now (10s timer -> Flatscreen / Stereo)"
echo "  [2] Launch Flatscreen Setup UI Directly"
echo "  [3] Launch Recovery Menu Directly"
echo "  [4] Exit"
read -rp "Enter choice [1-4]: " CHOICE

case "$CHOICE" in
    1)
        echo ""
        echo "Press ANY KEY within 10 seconds for Normal Stereo XR, or wait for Flatscreen..."
        if read -t 10 -n 1 key; then
            echo -e "\n[Key Pressed] Normal Stereo XR selected! (Compositor placeholder)"
        else
            echo -e "\n[10s Timeout] Loading Flatscreen Setup Environment..."
            "$SUB_DIR/build/rootfs/usr/bin/aton-setup-ui"
        fi
        ;;
    2)
        "$SUB_DIR/build/rootfs/usr/bin/aton-setup-ui"
        ;;
    3)
        "$SUB_DIR/build/rootfs/sbin/aton-recovery"
        ;;
    *)
        echo "Exiting."
        ;;
esac
