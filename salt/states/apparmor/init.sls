apparmor-packages:
  pkg.installed:
    - pkgs:
      - apparmor-parser
      - apparmor-utils
      - apparmor-profiles

{% if salt['file.file_exists']('/usr/lib/systemd/system/apparmor.service') or salt['file.file_exists']('/lib/systemd/system/apparmor.service') %}
apparmor-service:
  service.running:
    - name: apparmor
    - enable: True
{% endif %}
