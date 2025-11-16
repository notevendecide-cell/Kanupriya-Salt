audit-pkg:
  pkg.installed:
    - name: audit

audit-hardening-rules:
  file.managed:
    - name: /etc/audit/rules.d/hardening.rules
    - source: salt://audit/hardening.rules.j2
    - template: jinja
    - user: root
    - group: root
    - mode: '0640'

augenrules-load:
  cmd.run:
    - name: augenrules --load
    - onchanges:
      - file: audit-hardening-rules

auditd-service:
  service.running:
    - name: auditd
    - enable: True
    - require:
      - pkg: audit-pkg
      - file: audit-hardening-rules
