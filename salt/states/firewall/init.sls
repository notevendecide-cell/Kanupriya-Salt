firewalld-pkg:
  pkg.installed:
    - name: firewalld

firewalld-service:
  service.running:
    - name: firewalld
    - enable: True

{% set fw = pillar.get('hardening', {}).get('firewall', {}) %}
{% set zone = fw.get('zone', 'public') %}
{% set services = fw.get('services', ['ssh']) %}
{% set ports = fw.get('ports', []) %}

firewalld-set-default-zone:
  cmd.run:
    - name: firewall-cmd --set-default-zone={{ zone }}
    - unless: test "$(firewall-cmd --get-default-zone)" = "{{ zone }}"
    - require:
      - service: firewalld-service

{% for svc in services %}
firewalld-add-service-{{ svc }}:
  cmd.run:
    - name: firewall-cmd --permanent --add-service={{ svc }}
    - unless: firewall-cmd --permanent --query-service={{ svc }}
    - require:
      - service: firewalld-service
{% endfor %}

{% for p in ports %}
firewalld-add-port-{{ p }}:
  cmd.run:
    - name: firewall-cmd --permanent --add-port={{ p }}
    - unless: firewall-cmd --permanent --query-port={{ p }}
    - require:
      - service: firewalld-service
{% endfor %}

firewalld-reload:
  cmd.run:
    - name: firewall-cmd --reload
    - require:
      - service: firewalld-service
