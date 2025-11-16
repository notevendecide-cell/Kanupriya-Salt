openssh-pkg:
  pkg.installed:
    - name: openssh

ssh-generate-host-keys:
  cmd.run:
    - name: ssh-keygen -A
    - unless: test -f /etc/ssh/ssh_host_rsa_key
    - require:
      - pkg: openssh-pkg

sshd-config:
  file.managed:
    - name: /etc/ssh/sshd_config
    - source: salt://ssh/sshd_config.j2
    - template: jinja
    - user: root
    - group: root
    - mode: '0600'
    - require:
      - pkg: openssh-pkg

sshd-service:
  service.running:
    - name: sshd
    - enable: True
    - reload: True
    - watch:
      - file: sshd-config
    - require:
      - cmd: ssh-generate-host-keys
