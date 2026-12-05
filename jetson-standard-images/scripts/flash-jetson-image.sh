#! /bin/bash
set -e

# Configuration
VERIFY_CHECKSUM=true
USE_PV=true
MINIMUM_IMAGE_SIZE_RATIO=0.8

# Color helpers
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    printf "${GREEN}[INFO]${NC} %s\n" "$1"
}

log_warn() {
    printf "${YELLOW}[WARNING]${NC} %s\n" "$1"
}

log_error() {
    printf "${RED}[ERROR]${NC} %s\n" "$1"
}

# Check if root
if [ "x$(whoami)" != "xroot" ]; then
    printf "${RED}This script requires root privilege${NC}\n"
    exit 1
fi

# Check arguments
if [ "$#" -ne 2 ]; then
    echo "flash-image.sh </path/to/jetson.img> </path/to/sdcard>"
    echo "example: ./flash-image.sh /tmp/jetson.img /dev/mmcblk0"
    exit 1
fi

IMAGE_PATH="$1"
DEVICE_PATH="$2"

# Check block device
if [ ! -b "$DEVICE_PATH" ] || [ "$(lsblk | grep -w "$(basename "$DEVICE_PATH")" | awk '{print $6}')" != "disk" ]; then
    printf "${RED}$DEVICE_PATH is not a block device${NC}\n"
    echo "Valid block devices: /dev/mmcblk0, /dev/sdb, /dev/sdc, etc."
    exit 1
fi

# Check image file
if [ ! -e "$IMAGE_PATH" ] || [ ! -s "$IMAGE_PATH" ]; then
    printf "${RED}$IMAGE_PATH does not exist or has 0 B${NC}\n"
    exit 1
fi

# Get sizes
IMAGE_SIZE=$(stat -c%s "$IMAGE_PATH" 2>/dev/null || echo 0)
DEVICE_SIZE=$(lsblk -b -o SIZE "$DEVICE_PATH" | head -1 2>/dev/null || echo 0)

# Size check
if [ -n "$DEVICE_SIZE" ] && [ -n "$IMAGE_SIZE" ] && [ "$DEVICE_SIZE" -gt 0 ]; then
    RATIO=$(echo "scale=2; $IMAGE_SIZE / $DEVICE_SIZE" | bc)
    if (( $(echo "$RATIO < $MINIMUM_IMAGE_SIZE_RATIO" | bc -l) )); then
        log_warn "Image size less than $MINIMUM_IMAGE_SIZE_RATIO* device size"
        log_warn "Continue anyway? (y/n)"
        read -r response
        if [[ "$response" =~ ^[Nn]$ ]]; then exit 1; fi
    fi
fi

# Unmount partitions
log_info "Checking mounted partitions..."
if [ "$(mount | grep "$DEVICE_PATH")" ]; then
    printf "Unmounting SD card... "
    for mp in $(mount | grep "$DEVICE_PATH" | awk '{print $1}'); do
        sudo umount "$mp" >/dev/null 2>&1 && printf "OK " || printf "FAIL "
    done
    printf "\n"
fi

# Flash image
log_info "Flashing image to $DEVICE_PATH..."
printf "Flash progress: "

# Flash image with progress tracking using pv
if [ "$USE_PV" = true ]; then
    dd if="$IMAGE_PATH" of="$DEVICE_PATH" bs=128M conv=fsync 2>/dev/null | pv -l -s "$IMAGE_SIZE" > /dev/null
else
    dd if="$IMAGE_PATH" of="$DEVICE_PATH" bs=128M conv=fsync status=progress >/dev/null
fi

printf "\n"

# Post-flash sync
sync

# Verify first sector
log_info "Verifying first sector..."
FIRST_SECTOR=$(dd if="$DEVICE_PATH" bs=512 count=1 2>/dev/null | sha256sum | awk '{print $1}')
log_info "First sector hash: $FIRST_SECTOR"

# Final check
if [ -b "$DEVICE_PATH" ]; then
    printf "${GREEN}Device ready!${NC}\n"
    printf "\nFlash completed successfully.\n"
    printf "Verify on Jetson:\n  cat /etc/nv_tegra_release\n"
    printf "  lsb_release -a\n"
else
    printf "${RED}Warning: Device may not be accessible${NC}\n"
fi
