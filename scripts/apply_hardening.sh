#!/usr/bin/env bash
set -euo pipefail

# Run this script with: sudo bash scripts/apply_hardening.sh
# It will configure Salt to use this project as roots and apply the hardening states in masterless mode.
# Optional: pass --skip-updates to skip the updates state (faster demo when network is slow).

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root: sudo bash $0" >&2
  exit 1
fi

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SALT_ROOT="$PROJECT_ROOT/salt"
PILLAR_ROOT="$PROJECT_ROOT/salt/pillar"

SKIP_UPDATES=false
for arg in "$@"; do
  case "$arg" in
    --skip-updates) SKIP_UPDATES=true ;;
    *) ;;
  esac
done

echo "[1/6] Ensuring prerequisites (salt-minion, firewalld, audit) ..."
if command -v zypper >/dev/null 2>&1; then
  # Non-interactive install; ignore if already installed
  zypper --non-interactive install -y salt-minion firewalld audit || true
else
  echo "zypper not found. Please install salt-minion, firewalld, and audit manually." >&2
fi

if ! command -v salt-call >/dev/null 2>&1; then
  echo "salt-call not found (salt-minion package missing). Install it and re-run." >&2
  exit 1
fi

echo "[2/6] Writing Salt file_roots and pillar_roots to /etc/salt/minion.d/roots.conf ..."
mkdir -p /etc/salt/minion.d
cat > /etc/salt/minion.d/roots.conf <<EOF
file_roots:
  base:
    - $SALT_ROOT
    - $SALT_ROOT/states
pillar_roots:
  base:
    - $PILLAR_ROOT
EOF

# Quick sanity: required files must exist
if [[ ! -f "$SALT_ROOT/top.sls" ]]; then
  echo "Expected top file not found: $SALT_ROOT/top.sls" >&2
  exit 1
fi
if [[ ! -f "$SALT_ROOT/states/ssh/init.sls" ]]; then
  echo "Expected state not found: $SALT_ROOT/states/ssh/init.sls" >&2
  exit 1
fi

echo "[3/6] Showing top data (should list ssh, firewall, updates, apparmor, audit, services) ..."
salt-call --local state.show_top || true

echo "[4/6] Applying SSH state first (generates host keys, configures and starts sshd) ..."
salt-call --local -l info state.apply ssh

echo "[5/6] Applying full hardening (firewall, updates schedule, apparmor (if present), audit, services) ..."
if $SKIP_UPDATES; then
  echo "[5/6] --skip-updates detected: applying modules without 'updates' (ssh, firewall, apparmor, audit, services) ..."
  salt-call --local -l info state.apply ssh,firewall,apparmor,audit,services
else
  salt-call --local -l info state.apply
fi

echo "[6/6] Verification snapshot:"
set +e
systemctl status sshd --no-pager || true
sshd -T 2>/dev/null | egrep 'permitrootlogin|passwordauthentication' || true
firewall-cmd --get-default-zone 2>/dev/null || true
firewall-cmd --list-all --zone=public 2>/dev/null || true
auditctl -l 2>/dev/null || true
set -e

echo "\nDone. If you later add SSH keys, set password_auth: false in pillar and re-run:"
echo "  $ sudo salt-call --local state.apply ssh"
