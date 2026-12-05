#!/bin/bash
# ============================================================
# Jetson First-Boot Setup Script
# Runs on first boot to configure SSH, WiFi, and other
# essential services for headless operation.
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

# ============================================================
# First-Boot Configuration
# ============================================================

echo ""
echo "============================================================"
echo "  Jetson First-Boot Setup"
echo "============================================================"
echo ""

# --- 1. Enable SSH ---
log_info "Enabling SSH server..."
if systemctl enable ssh 2>/dev/null; then
    log_pass "SSH service enabled"
else
    log_warn "Could not enable SSH service (systemd may not be running)"
fi

if systemctl start ssh 2>/dev/null; then
    log_pass "SSH service started"
else
    log_warn "Could not start SSH service"
fi

# Check if SSH config allows password authentication
SSH_CONFIG="/etc/ssh/sshd_config"
if [ -f "$SSH_CONFIG" ]; then
    if grep -q "^PasswordAuthentication yes" "$SSH_CONFIG" 2>/dev/null; then
        log_pass "SSH password authentication enabled"
    else
        log_warn "SSH password authentication may be disabled - check $SSH_CONFIG"
    fi
    
    if grep -q "^PermitRootLogin" "$SSH_CONFIG" 2>/dev/null; then
        log_info "SSH root login setting found"
    else
        log_info "SSH root login not explicitly configured (default: prohibit-password)"
    fi
fi

# --- 2. Configure WiFi (if netplan exists) ---
NETPLAN_CONFIG="/etc/netplan/netcfg.yaml"
if [ -f "$NETPLAN_CONFIG" ]; then
    log_info "Netplan configuration found at $NETPLAN_CONFIG"
    
    # Check if WiFi is configured
    if grep -q "wifis:" "$NETPLAN_CONFIG" 2>/dev/null; then
        log_info "WiFi configuration detected in netplan"
        log_warn "You may need to edit $NETPLAN_CONFIG with your WiFi credentials"
        log_info "Then run: sudo netplan apply"
    else
        log_info "No WiFi configuration found - Ethernet only"
    fi
    
    # Apply netplan
    if netplan apply 2>/dev/null; then
        log_pass "Netplan applied successfully"
    else
        log_warn "Could not apply netplan (may need manual configuration)"
    fi
else
    log_warn "No netplan configuration found"
fi

# --- 3. Set hostname ---
HOSTNAME_FILE="/etc/hostname"
if [ -f "$HOSTNAME_FILE" ]; then
    CURRENT_HOSTNAME=$(cat "$HOSTNAME_FILE")
    log_info "Current hostname: $CURRENT_HOSTNAME"
else
    log_info "Setting hostname to 'jetson'"
    echo "jetson" > /etc/hostname
    hostname jetson
fi

# --- 4. Update package sources ---
log_info "Updating package sources..."
if apt-get update 2>/dev/null; then
    log_pass "Package sources updated"
else
    log_warn "Could not update package sources (may need network)"
fi

# --- 5. Resize rootfs if needed ---
log_info "Checking rootfs resize..."
if systemctl is-enabled resizerootfs.service 2>/dev/null | grep -q enabled; then
    log_info "Rootfs resize service is enabled - will run on next boot"
else
    log_info "Rootfs resize service not enabled"
fi

# --- 6. Create first-boot completion marker ---
MARKER_FILE="/var/lib/first-boot-complete"
if [ ! -f "$MARKER_FILE" ]; then
    mkdir -p /var/lib
    touch "$MARKER_FILE"
    log_info "First-boot setup complete marker created"
fi

# --- 7. Summary ---
echo ""
echo "============================================================"
log_pass "First-boot setup complete!"
echo ""
log_info "Next steps:"
log_info "  1. Find Jetson IP address: ip addr show"
log_info "  2. SSH into Jetson: ssh jetson@<IP_ADDRESS>"
log_info "     Password: jetson"
log_info "  3. Configure WiFi (if needed): sudo nano /etc/netplan/netcfg.yaml"
log_info "     Then: sudo netplan apply"
echo "============================================================"
echo ""

# Disable first-boot service so it doesn't run again
if systemctl disable first-boot.service 2>/dev/null; then
    log_info "First-boot service disabled (won't run on next boot)"
fi

exit 0
