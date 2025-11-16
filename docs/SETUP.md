# Setup and Usage (openSUSE)

This guide helps you run the hardening states on openSUSE Leap/Tumbleweed. You can run master and minion on the same host for a quick demo.

## 1) Install prerequisites
```
sudo zypper refresh
sudo zypper install -y salt-master salt-minion firewalld apparmor apparmor-utils audit
```

## 2) Place states and pillars
Use standard Salt roots on the master.
```
sudo mkdir -p /srv/salt /srv/pillar
sudo cp -r salt/states/* /srv/salt/
sudo cp salt/top.sls /srv/salt/top.sls
sudo cp -r salt/pillar/* /srv/pillar/
```

Alternatively, set file_roots/pillar_roots in `/etc/salt/master` to point to this project's `salt/` folder.

## 3) Enable services
```
sudo systemctl enable --now salt-master
sudo systemctl enable --now salt-minion
```
If minion is remote: set `master: <MASTER_IP>` in `/etc/salt/minion` on the minion and enable the minion service there.

## 4) Accept minion keys
```
sudo salt-key -L
sudo salt-key -A -y
sudo salt '*' test.ping
```

## 5) Review security defaults (important)
Edit `/srv/pillar/hardening.sls`:
- `hardening:ssh:permit_root_login: 'no'`
- `hardening:ssh:password_auth: true` (start with true to avoid lockout; switch to false after keys work)
- Firewall defaults allow only `ssh` in the `public` zone.

## 6) Apply states
Apply everything via `top.sls`:
```
sudo salt '*' state.apply
```
Or apply specific modules:
```
sudo salt '*' state.apply ssh
sudo salt '*' state.apply firewall
sudo salt '*' state.apply updates
sudo salt '*' state.apply apparmor
sudo salt '*' state.apply audit
sudo salt '*' state.apply services
```

## 7) Verify
```
# SSH
sudo sshd -T | egrep 'permitrootlogin|passwordauthentication'

# Firewall
sudo firewall-cmd --get-default-zone
sudo firewall-cmd --list-all --zone=public

# AppArmor
sudo aa-status

# Audit rules
sudo auditctl -l
```

## 8) After enabling SSH keys
Set `hardening:ssh:password_auth: false` in `/srv/pillar/hardening.sls`, then:
```
sudo salt '*' state.apply ssh
```

## 9) Updates schedule
The minion scheduler runs nightly updates (default 02:00 with splay). Check:
```
sudo salt-call schedule.list
```

## 10) Notes
- Commands above assume master/minion on the same host. For remote minions, repeat installation on each and point `master:` to the master IP.
- For RHEL/Debian systems, many states still work; package names may differ slightly. The base set is openSUSE-first.
