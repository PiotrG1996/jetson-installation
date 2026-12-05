#!/bin/bash
set -e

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

# Check if running on macOS
if [[ "$(uname -s)" != "Darwin" ]]; then
    log_error "This script is for macOS only. Use flash-jetson-image.sh on Linux."
    exit 1
fi

# Check arguments
if [ "$#" -ne 2 ]; then
    echo "Usage: flash-jetson-image-macos.sh </path/to/jetson.img> </dev/diskX>"
    echo "example: flash-jetson-image-macos.sh /tmp/jetson.img /dev/disk2"
    echo ""
    log_warn "To list available disks, run: diskutil list"
    exit 1
fi

IMAGE_PATH="$1"
DEVICE_PATH="$2"

# Validate device path format for macOS
if [[ ! "$DEVICE_PATH" =~ ^/dev/disk[0-9]+$ ]]; then
    log_error "Invalid macOS device path: $DEVICE_PATH"
    log_error "Expected format: /dev/diskX (e.g., /dev/disk2)"
    log_warn "Run: diskutil list"
    exit 1
fi

# Check that device exists
if [ ! -b "$DEVICE_PATH" ]; then
    log_error "$DEVICE_PATH does not exist or is not a block device"
    log_warn "Run: diskutil list"
    exit 1
fi

# Check image file
if [ ! -e "$IMAGE_PATH" ] || [ ! -s "$IMAGE_PATH" ]; then
    log_error "$IMAGE_PATH does not exist or has 0 B in size"
    exit 1
fi

# Get image size
IMAGE_SIZE=$(stat -f%z "$IMAGE_PATH" 2>/dev/null || echo 0)

# Check if disk is mounted and unmount
log_info "Checking mounted partitions on $DEVICE_PATH..."
MOUNTED_VOLUMES=$(diskutil list "$DEVICE_PATH" 2>/dev/null | grep -E "^[[:space:]]*[0-9]+:" || true)

if [ -n "$MOUNTED_VOLUMES" ]; then
    log_warn "Disk $DEVICE_PATH has mounted partitions. Unmounting..."
    diskutil unmountDisk "$DEVICE_PATH" >/dev/null 2>&1 || log_warn "Could not unmount all partitions"
    log_info "Disk unmounted"
fi

# Size check
DISK_SIZE=$(diskutil info "$DEVICE_PATH" 2>/dev/null | grep -i "Disk Size" | awk '{print $NF}' || echo 0)
if [ -n "$IMAGE_SIZE" ] && [ "$IMAGE_SIZE" -gt 0 ]; then
    log_info "Image size: $((IMAGE_SIZE / 1024 / 1024)) MB"
    log_info "Disk size: $DISK_SIZE"
fi

# Confirm before flashing (destructive operation)
log_warn "THIS WILL ERASE ALL DATA ON $DEVICE_PATH"
log_warn "Image: $IMAGE_PATH"
log_warn "Target: $DEVICE_PATH"
read -p "Continue anyway? (y/N): " -r
if [[ ! "$REPLY" =~ ^[Yy]$ ]]; then
    log_info "Flash cancelled"
    exit 0
fi

# Flash image using dd
log_info "Flashing image to $DEVICE_PATH..."
log_info "This may take several minutes depending on image size and disk speed..."
printf "Flash progress: "

dd if="$IMAGE_PATH" of="$DEVICE_PATH" bs=1m conv=fsync status=progress

printf "\n"

# Eject the disk after flashing
log_info "Ejecting disk $DEVICE_PATH..."
diskutil eject "$DEVICE_PATH" >/dev/null 2>&1 || log_warn "Could not eject disk (may still be in use)"

log_info "${GREEN}Device ready!${NC}"
printf "\nFlash completed successfully.\n"
printf "To verify on Jetson:\n"
printf "  cat /etc/nv_tegra_release\n"
printf "  lsb_release -a\n"
