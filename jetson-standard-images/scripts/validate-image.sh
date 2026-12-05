#!/bin/bash
# ============================================================
# Jetson Image Validation Script
# Verifies that a built Jetson image contains all required
# components to boot successfully on the target hardware.
# ============================================================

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

log_pass() {
    printf "${GREEN}[PASS]${NC} %s\n" "$1"
}

# ============================================================
# Validation Functions
# ============================================================

VALIDATION_FAILED=0

check_file() {
    local path="$1"
    local description="$2"
    if [ -e "$path" ]; then
        log_pass "$description found: $path"
        return 0
    else
        log_error "$description MISSING: $path"
        VALIDATION_FAILED=1
        return 1
    fi
}

check_dir() {
    local path="$1"
    local description="$2"
    if [ -d "$path" ]; then
        log_pass "$description directory exists: $path"
        return 0
    else
        log_error "$description directory MISSING: $path"
        VALIDATION_FAILED=1
        return 1
    fi
}

# ============================================================
# Main Validation
# ============================================================

echo ""
echo "============================================================"
echo "  Jetson Image Validation"
echo "============================================================"
echo ""

# Parse arguments
VALIDATE_ROOTFS_ONLY=false
IMAGE_PATH="jetson.img"

while [[ $# -gt 0 ]]; do
    case $1 in
        --rootfs-only)
            VALIDATE_ROOTFS_ONLY=true
            shift
            ;;
        *)
            IMAGE_PATH="$1"
            shift
            ;;
    esac
done

if [ "$VALIDATE_ROOTFS_ONLY" = true ]; then
    ROOTFS_DIR="${1:-rootfs}"
    if [ ! -d "$ROOTFS_DIR" ]; then
        log_error "Rootfs directory not found: $ROOTFS_DIR"
        exit 1
    fi
    log_info "Validating rootfs: $ROOTFS_DIR"
    IMAGE_PATH=""
else
    if [ ! -f "$IMAGE_PATH" ]; then
        log_error "Image file not found: $IMAGE_PATH"
        log_info "Usage: $0 <path-to-image.img>"
        log_info "       $0 --rootfs-only <rootfs-dir>"
        exit 1
    fi
    log_info "Validating image: $IMAGE_PATH"
fi

log_info "Validating image: $IMAGE_PATH"
echo ""

# Check image file size
IMAGE_SIZE=$(stat -c%s "$IMAGE_PATH" 2>/dev/null || echo 0)
if [ "$IMAGE_SIZE" -gt 100000000 ]; then
    log_pass "Image size: $((IMAGE_SIZE / 1024 / 1024)) MB (sufficient)"
else
    log_warn "Image size: $((IMAGE_SIZE / 1024 / 1024)) MB (may be too small)"
fi

# Check if we can inspect the image partitions
if command -v kpartx &>/dev/null || command -v losetup &>/dev/null; then
    log_info "Loop device tools available - can inspect image partitions"
else
    log_warn "Loop device tools not available - limited validation possible"
fi

# Check rootfs directory if it exists
if [ -d "rootfs" ]; then
    echo ""
    echo "--- Rootfs Validation ---"
    
    # Essential directories
    check_dir "rootfs/boot" "Boot directory"
    check_dir "rootfs/etc" "ETC directory"
    check_dir "rootfs/usr" "USR directory"
    check_dir "rootfs/bin" "BIN directory"
    check_dir "rootfs/sbin" "SBIN directory"
    check_dir "rootfs/lib" "LIB directory"
    
    # Essential files
    check_file "rootfs/etc/passwd" "User accounts"
    check_file "rootfs/etc/shadow" "Password hashes"
    check_file "rootfs/etc/hostname" "Hostname config"
    check_file "rootfs/etc/resolv.conf" "DNS config"
    
    # SSH server
    check_file "rootfs/usr/sbin/sshd" "SSH daemon"
    check_file "rootfs/etc/ssh/sshd_config" "SSH config"
    
    # Network
    check_file "rootfs/etc/netplan/netcfg.yaml" "Netplan config"
    
    # User jetson
    if grep -q "^jetson:" rootfs/etc/passwd 2>/dev/null; then
        log_pass "User 'jetson' exists in passwd"
    else
        log_error "User 'jetson' MISSING from passwd"
        VALIDATION_FAILED=1
    fi
    
    # Kernel modules (may be in /lib/modules)
    if [ -d "rootfs/lib/modules" ]; then
        MODULE_COUNT=$(ls rootfs/lib/modules/ 2>/dev/null | wc -l)
        if [ "$MODULE_COUNT" -gt 0 ]; then
            log_pass "Kernel modules found: $MODULE_COUNT version(s)"
        else
            log_warn "Kernel modules directory is empty"
        fi
    else
        log_warn "Kernel modules directory not found (may be provided by BSP)"
    fi
    
    # Check for first-boot scripts
    check_file "rootfs/usr/local/bin/first-boot.sh" "First-boot script (optional)"
    check_file "rootfs/etc/systemd/system/first-boot.service" "First-boot service (optional)"
fi

# Check if image can be mounted/inspected (skip for rootfs-only validation)
if [ -n "$IMAGE_PATH" ]; then
    echo ""
    echo "--- Image Inspection ---"

    if command -v file &>/dev/null; then
        FILE_TYPE=$(file "$IMAGE_PATH" 2>/dev/null || echo "unknown")
        log_info "Image type: $FILE_TYPE"
    fi

    if command -v fdisk &>/dev/null; then
        log_info "Partition table:"
        fdisk -l "$IMAGE_PATH" 2>/dev/null | grep -E "^/dev|Disk " || log_warn "Could not read partition table"
    fi
fi

# Summary
echo ""
echo "============================================================"
if [ "$VALIDATION_FAILED" -eq 0 ]; then
    log_pass "All critical validations passed!"
    log_info "Image should be bootable on target Jetson hardware"
else
    log_error "Some validations failed - image may not boot correctly"
    log_info "Review the errors above and fix before flashing"
fi
echo "============================================================"

exit $VALIDATION_FAILED
