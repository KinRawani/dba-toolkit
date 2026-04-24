# 🛠️ DBA Toolkit

A collection of production-grade scripts, queries, and automation tools built from real-world experience managing MySQL, PostgreSQL, and SQL Server databases at enterprise scale.

---

## 👩‍💻 About

**Kinnari Rawani** — Database Administrator with 4+ years of production experience at Tata Consultancy Services.  
Specializing in high availability, disaster recovery, performance tuning, replication, and backup automation.

📧 kin.rawani.14@gmail.com  
🔗 [LinkedIn](https://www.linkedin.com/in/kinnarirawani-6830b420b)

---

## 📁 Repository Structure

```plaintext
dba-toolkit/
├── mysql/
│   ├── health-checks/        # DB health, process list, connection monitoring
│   ├── replication/          # Master-slave lag monitoring, replication status
│   ├── backup/               # mysqldump & xtrabackup automation scripts
│   └── performance/          # Slow query analysis, index checks, EXPLAIN helpers
│
├── postgresql/
│   ├── health-checks/        # DB size, bloat, connection stats
│   ├── replication/          # Streaming replication lag monitoring
│   ├── backup/               # pg_dump automation scripts
│   └── performance/          # Query analysis, vacuum monitoring
│
├── sqlserver/
│   ├── health-checks/        # Job status, blocking queries, disk usage
│   ├── backup/               # Backup verification and scheduling scripts
│   └── performance/          # Index fragmentation, wait stats analysis
│
└── shell-scripts/            # Linux automation for DBA operations
```
---

## 🔧 What's Inside

| Category | Description |
|---|---|
| Health Checks | Scripts to monitor DB status, connections, replication lag, and disk usage |
| Backup Automation | Shell scripts for scheduled backups with retention and alerting |
| Replication Monitoring | Master-slave and streaming replication health checks |
| Performance Tuning | Slow query detection, index analysis, wait stats |
| DR Automation | Scripts used in disaster recovery validation and failover testing |

---

## 🌐 Technologies

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14+-blue)
![SQL Server](https://img.shields.io/badge/SQL%20Server-2019-red)
![Linux](https://img.shields.io/badge/Linux-Shell%20Scripting-yellow)
![Jenkins](https://img.shields.io/badge/CI%2FCD-Jenkins-orange)

---

## ⚠️ Usage Note

All scripts are sanitized versions of production tooling. Hostnames, credentials, and client-specific details have been removed. Test in a non-production environment before use.

---

## 📌 Status

🚧 Actively building — new scripts added regularly as part of ongoing cloud and automation upskilling.
