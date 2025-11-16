# Multi-Linux Server Hardening with Salt (openSUSE-first)

Automated server hardening using Salt. Focus: openSUSE/SLES, with cross-distro-friendly states. Modules: SSH, firewall, updates (zypper), AppArmor, auditd, and insecure services removal. Includes pillars, exports, and a ready-to-run setup guide.

## Repository layout
```
salt/
  top.sls
  states/
    ssh/
    firewall/
    updates/
    apparmor/
    audit/
    services/
  pillar/
    top.sls
    hardening.sls
exports/
docs/
```

## Quick start
- Read docs/SETUP.md and follow the "Minimal demo (single host)" path.
- Apply: `sudo salt '*' state.apply` (uses `salt/top.sls`).
- Tweak defaults in `salt/pillar/hardening.sls`.

More details in docs/SETUP.md and docs/SYNOPSIS.md.
