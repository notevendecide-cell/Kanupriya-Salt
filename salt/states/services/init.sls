{% set svc = pillar.get('hardening', {}).get('services', {}) %}
{% set remove_pkgs = svc.get('remove_packages', ['telnet','telnet-server','rsh','rlogin','tftp','tftp-server','xinetd','vsftpd','avahi','cups']) %}

remove-insecure-packages:
  pkg.removed:
    - pkgs: {{ remove_pkgs }}
