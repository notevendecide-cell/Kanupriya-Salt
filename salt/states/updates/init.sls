system-packages-updated:
  module.run:
    - name: pkg.refresh_db

system-packages-upgraded:
  pkg.uptodate:
    - refresh: False
    - only_upgrade: True

{% set upd = pillar.get('hardening', {}).get('updates', {}) %}
{% set schedule_enabled = upd.get('schedule_enabled', True) %}
{% set schedule_time = upd.get('schedule_time', '02:00') %}
{% set parts = schedule_time.split(':') %}
{% set hh = parts[0] if parts|length > 0 else '02' %}
{% set mm = parts[1] if parts|length > 1 else '00' %}

/etc/salt/minion.d/30-hardening-schedule.conf:
  file.managed:
    - user: root
    - group: root
    - mode: '0644'
    - contents: |
        schedule:
          nightly_pkg_update:
            function: pkg.uptodate
            cron: '{{ mm }} {{ hh }} * * *'
            splay: 600
            enabled: {{ schedule_enabled }}
            jid_include: True
            maxrunning: 1
            kwargs:
              refresh: False
              only_upgrade: True

schedule-reload:
  module.run:
    - name: schedule.reload
    - onchanges:
      - file: /etc/salt/minion.d/30-hardening-schedule.conf
