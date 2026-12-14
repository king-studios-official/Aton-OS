#!/bin/sh
# ==============================================================================
# AtonOS Core Init Script (PID 1) Also does stuff to bridge and things i think
# ==============================================================================

# 1. Mount essential virtual kernel filesystems
mount -t proc proc /proc
mount -t sysfs sysfs /sys
mount -t devtmpfs devtmpfs /dev

# Create device folders for terminals and shared memory
mkdir -p /dev/pts /dev/shm /run /tmp
mount -t devpts devpts /dev/pts
mount -t tmpfs tmpfs /run
mount -t tmpfs tmpfs /tmp

# 2. Silence noisy kernel logs on screen so boot looks clean
echo "1 4 1 7" > /proc/sys/kernel/printk
clear

# 3. Display AtonOS Boot Banner
ARCH=$(uname -m)
KERNEL=$(uname -r)
echo "========================================="
echo "  AtonOS Booting..."
echo "  Kernel: $KERNEL | Arch: $ARCH"
echo "========================================="

# 4. Mount the main system root partition as Read-Write
mount -o remount,rw /

# 5. Load hardware drivers & set hostname
hostname atonos
echo "[OK] Mounting system filesystems..."
mount -a 2>/dev/null

# Trigger udev / mdev to detect storage, GPU, Wi-Fi, and USB devices
if command -v mdev >/dev/null 2>&1; then
    echo /sbin/mdev > /proc/sys/kernel/hotplug
    mdev -s
fi
echo "[OK] Hardware devices initialized."

# 6. Bring up local networking (and DHCP if Ethernet/Wi-Fi is ready)
ip link set lo up
echo "[OK] Network loopback ready."

# 7. Launch AtonOS Desktop / Store Environment (or fallback shell)
echo "[OK] Starting AtonOS System Services..."
if [ -x /usr/bin/atonos-session ]; then
    # Launch your custom AtonOS UI / Display Manager
    exec /usr/bin/atonos-session
else
    # Fallback interactive shell while developing
    echo ""
    echo "Welcome to AtonOS Recovery/Dev Shell ($ARCH)"
    while true; do
        setsid cttyhack /bin/sh
    done
fi
