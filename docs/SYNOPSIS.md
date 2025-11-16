# Project Synopsis: Multi-Linux Server Hardening with Salt

- Title: Multi-Linux Server Hardening with Salt
- Author: Kanupriya Vishwakarma (B2255R10106221)
- Degree: B.Tech CSE, 7th Semester, AKS University, Satna (M.P.)
- Guide/HOD: Dr. Chandra Shekhar Gautam
- Submission Type: Project Synopsis Report (11 pages)

## Abstract
This project automates Linux server hardening using Salt (SaltStack), focusing on SUSE Linux Enterprise Server (SLES) and openSUSE. Tasks include disabling unnecessary services, configuring AppArmor, applying firewalld rules, automating updates via zypper, and enforcing strong authentication using Salt states. With Salt’s master–minion architecture, these tasks apply consistently across multiple servers (Ubuntu, CentOS, RHEL). The solution targets repeatability, scalability, and centralized security, aligning with CIS/NIST.

## Introduction
SUSE Linux is widely adopted for stability and support. Manual hardening across many hosts is error-prone; Salt defines hardening as code. Using Salt, admins enforce SSH restrictions, AppArmor enforcement, zypper-based patching, and firewalld configuration. The framework secures SUSE-first and extends to heterogeneous fleets, improving compliance and reducing misconfiguration.

## Objectives
- Automate SUSE Linux hardening with Salt states/formulas.
- Implement AppArmor profiles for access control.
- Secure SSH: disable root login; prefer keys; limit access.
- Manage firewalld to restrict ports/services.
- Automate zypper-based patching and updates.
- Extend for multi-distro compatibility.
- Align with CIS/NIST.
- Deliver a reusable, centrally managed enterprise solution.

## Feasibility Study
- Technical: Salt integrates with zypper, AppArmor, firewalld; adapts to other distros.
- Economic: Open-source stack; optional SUSE Manager.
- Operational: Central master ensures consistency and lowers effort.
- Time: Modular states allow delivery within academic timeline.

## Modules of Project
1. Access & Authentication (SSH, sudo, password policy)
2. AppArmor (profiles enforcement)
3. Patch Management (zypper, scheduler)
4. Service Management (disable insecure daemons)
5. Firewall & Network (firewalld automation)
6. Logging & Auditing (journald/syslog, auditd)
7. Compliance (CIS checks; optional OpenSCAP)

## Hardware & Software Requirements
Hardware: i3+, 4 GB RAM (8 GB recommended for VMs), 20 GB free disk, 1024×768 display, keyboard/mouse, internet/SSH.
Software: openSUSE Leap/SLES; Salt master+minion; YAML; zypper, firewalld, AppArmor, Git, optional OpenSCAP; VS Code/vim.

## Project Planning
- W1–2: Requirements, baseline, lab setup
- W3–4: SSH/sudo/service states
- W5: Firewall + updates
- W6: Logging/audit/compliance
- W7: Testing/validation
- W8: Documentation/submission

## Future Scope
Integrate with SUSE Manager; multi-cloud provisioning (AWS/Azure/GCP); OpenSCAP/Lynis scanning; ELK/Grafana monitoring; Salt reactors for auto-remediation; policy-as-code and AI/ML for anomaly detection.

## References
- SUSE Documentation (2025)
- Salt Project Docs (2025)
- CIS Benchmarks (2025)
- OpenSCAP Project (2025)
- NIST Guidelines (2024)
