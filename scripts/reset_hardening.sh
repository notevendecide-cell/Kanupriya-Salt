#!/usr/bin/env bash
set -euo pipefail

# Reset changes made by the hardening states (safe defaults):
# - Restore SSH config to vendor defaults (SUSE uses /usr/etc/ssh/sshd_config)
# - Keep firewall SSH service by default (avoid lockout); optional removal via flag
# - Remove audit hardening rules
# - Stop/disable AppArmor if present (optional remove packages via flag)
# - Remove Salt schedule 'nightly_pkg_update'
# - Optionally remove Salt roots config
#
# Usage:
#   sudo bash scripts/reset_hardening.sh [--firewall-remove-ssh] [--remove-apparmor-pkgs] [--clean-roots]
#
# After reset, you can re-apply with:
#   sudo bash scripts/apply_hardening.sh

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root: sudo bash $0 [options]" >&2
  exit 1
fi

FIREWALL_REMOVE_SSH=false
REMOVE_APPARMOR_PKGS=false
CLEAN_ROOTS=false

for arg in "$@"; do
  case "$arg" in
    --firewall-remove-ssh) FIREWALL_REMOVE_SSH=true ;;
    --remove-apparmor-pkgs) REMOVE_APPARMOR_PKGS=true ;;
    --clean-roots) CLEAN_ROOTS=true ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

info() { echo -e "[reset] $*"; }
warn() { echo -e "[reset][WARN] $*" >&2; }

vendor_sshd_cfg="/usr/etc/ssh/sshd_config"
etc_sshd_cfg="/etc/ssh/sshd_config"

info "1/6 Reverting SSH configuration (restore vendor defaults if available)"
if [[ -f "$vendor_sshd_cfg" ]]; then
  # On SUSE, removing /etc copy allows vendor defaults in /usr/etc to apply
  if [[ -f "$etc_sshd_cfg" ]]; then
    rm -f "$etc_sshd_cfg"
    info "Removed $etc_sshd_cfg to use vendor defaults from $vendor_sshd_cfg"
  else
    info "$etc_sshd_cfg not present; vendor defaults already in effect"
  fi
else
  if [[ -f "$etc_sshd_cfg" ]]; then
    warn "Vendor default not found at $vendor_sshd_cfg; preserving existing $etc_sshd_cfg"
  else
    warn "No SSH config found; leaving as-is"
  fi
fi
if systemctl list-unit-files | grep -q '^sshd\.service'; then
  systemctl try-reload-or-restart sshd || warn "sshd reload/restart failed"
fi

info "2/6 Reverting firewall changes"
if systemctl is-active --quiet firewalld; then
  if $FIREWALL_REMOVE_SSH; then
    if firewall-cmd --permanent --query-service=ssh >/dev/null 2>&1; then
      firewall-cmd --permanent --remove-service=ssh || warn "Failed to remove ssh service from firewalld"
      info "Removed ssh service from firewalld (permanent)"
    else
      info "ssh service not present in firewalld permanent config"
    fi
    firewall-cmd --reload || warn "firewalld reload failed"
  else
    info "Keeping ssh allowed in firewall (default safe behavior)"
  fi
else
  info "firewalld not active; skipping"
fi

info "3/6 Removing audit hardening rules"
if [[ -f /etc/audit/rules.d/hardening.rules ]]; then
  rm -f /etc/audit/rules.d/hardening.rules
  info "Deleted /etc/audit/rules.d/hardening.rules"
fi
if command -v augenrules >/dev/null 2>&1; then
  augenrules --load || warn "augenrules load failed"
fi
if systemctl list-unit-files | grep -q '^auditd\.service'; then
  systemctl restart auditd || warn "auditd restart failed"
fi

info "4/6 Stopping/Disabling AppArmor if present"
if [[ -f /usr/lib/systemd/system/apparmor.service || -f /lib/systemd/system/apparmor.service ]]; then
  systemctl disable --now apparmor || true
  info "AppArmor disabled"
  if $REMOVE_APPARMOR_PKGS; then
    if command -v zypper >/dev/null 2>&1; then
      zypper --non-interactive remove -y apparmor-parser apparmor-utils apparmor-profiles || warn "Failed removing AppArmor packages"
    fi
  fi
else
  info "AppArmor unit not found; skipping"
fi

info "5/6 Removing Salt schedule 'nightly_pkg_update' (if exists)"
if command -v salt-call >/dev/null 2>&1; then
  salt-call --local schedule.delete nightly_pkg_update || info "Schedule not present"
  salt-call --local schedule.list || true
else
  info "salt-call not found; skipping schedule cleanup"
fi

info "6/6 Cleaning Salt roots config (optional)"
if $CLEAN_ROOTS; then
  if [[ -f /etc/salt/minion.d/roots.conf ]]; then
    rm -f /etc/salt/minion.d/roots.conf
    info "Removed /etc/salt/minion.d/roots.conf"
  else
    info "No roots.conf found"
  fi
else
  info "Keeping /etc/salt/minion.d/roots.conf for convenience"
fi

info "Verification snapshot after reset:"
set +e
systemctl status sshd --no-pager 2>/dev/null | sed -n '1,6p'
sshd -T 2>/dev/null | egrep 'permitrootlogin|passwordauthentication' || true
if systemctl is-active --quiet firewalld; then
  firewall-cmd --get-default-zone 2>/dev/null || true
  firewall-cmd --list-all --zone=public 2>/dev/null || true
fi
auditctl -l 2>/dev/null || true
set -e

info "Reset complete. To re-apply hardening: sudo bash scripts/apply_hardening.sh"
