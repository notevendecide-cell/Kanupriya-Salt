hardening:
  ssh:
    permit_root_login: 'no'
    password_auth: true
    allow_groups: []
  firewall:
    zone: public
    services:
      - ssh
    ports: []
  updates:
    schedule_enabled: true
    schedule_time: '02:00'
  audit:
    enabled: true
  services:
    remove_packages:
      - telnet
      - telnet-server
      - rsh
      - rlogin
      - tftp
      - tftp-server
      - xinetd
      - vsftpd
      - avahi
      - cups
