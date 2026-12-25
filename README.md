# OracleSecLab – Vulnerable Oracle Web Application
### Enterprise Oracle Database Security & Penetration Testing Practice Lab

<p align="center">
  <a href="#tech-stack"><img src="https://img.shields.io/badge/PHP-8.3-777BB4?style=for-the-badge&logo=php&logoColor=white" alt="PHP 8.3" /></a>
  <a href="#tech-stack"><img src="https://img.shields.io/badge/Oracle_DB-XE_21c_%7C_23c_Free-F80000?style=for-the-badge&logoColor=white" alt="Oracle Database" /></a>
  <a href="#tech-stack"><img src="https://img.shields.io/badge/Apache-2.4-D22128?style=for-the-badge&logo=apache&logoColor=white" alt="Apache 2.4" /></a>
  <a href="#tech-stack"><img src="https://img.shields.io/badge/Ubuntu-22.04_LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white" alt="Ubuntu Linux" /></a>
  <a href="#tech-stack"><img src="https://img.shields.io/badge/Python-3.x-3776AB?style=for-the-badge&logo=python&logoColor=white" alt="Python 3" /></a>
  <a href="docs/DOCKER_GUIDE.md"><img src="https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white" alt="Docker Compose" /></a>
  <a href="k8s/README.md"><img src="https://img.shields.io/badge/Kubernetes-Multi--tenant-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white" alt="Kubernetes" /></a>
  <a href="https://github.com/Khanh1916/oracle-sec-lab/pkgs/container/oracle-sec-lab-web"><img src="https://img.shields.io/badge/GHCR-oracle--sec--lab--web-181717?style=for-the-badge&logo=github&logoColor=white" alt="GHCR package" /></a>
  <a href="https://github.com/Khanh1916/oracle-sec-lab/actions/workflows/docker-publish.yml"><img src="https://img.shields.io/github/actions/workflow/status/Khanh1916/oracle-sec-lab/docker-publish.yml?branch=master&style=for-the-badge&logo=githubactions&logoColor=white&label=Image%20Build" alt="Image build status" /></a>
  <a href="#vulnerability--ctf-challenge-matrix"><img src="https://img.shields.io/badge/OWASP-Top_10_2021-00599C?style=for-the-badge&logo=owasp&logoColor=white" alt="OWASP Top 10" /></a>
  <a href="#vulnerability--ctf-challenge-matrix"><img src="https://img.shields.io/badge/Vulnerabilities-SQLi_%7C_Logic_%7C_Supply_Chain_%7C_PL%2FSQL-blueviolet?style=for-the-badge" alt="Vulnerabilities" /></a>
  <a href="#license--attribution"><img src="https://img.shields.io/badge/License-MIT-success?style=for-the-badge" alt="License MIT" /></a>
</p>

<p align="center"><strong>English</strong> · <a href="README.vi.md">Tiếng Việt</a></p>

> **LEGAL & ETHICAL DISCLAIMER:**  
> This application is deliberately vulnerable and is intended solely for educational, penetration testing, and security training purposes in private, isolated lab environments. Do **NOT** deploy this application to public internet-facing servers or production infrastructure.

---

## Overview

**OracleSecLab** is an enterprise-modeled web application designed specifically for **Oracle Database Security** research, penetration testing practice, and CTF (Capture The Flag) competitions. 

While many popular vulnerable web applications (like DVWA, WebGoat, or Juice Shop) focus on MySQL, PostgreSQL, or SQLite, **Oracle Database** has unique architectural characteristics, SQL dialect specifics (`DUAL`, `ROWNUM`, `FETCH FIRST`, `USER_TABLES`, `SYS_CONTEXT`), and distinct security challenges. 

This project simulates a realistic university portal (**FPT Student Portal**), featuring complete academic workflows alongside four intentional, deeply layered vulnerabilities.

---

## How to Play

There are two roles, and they start in different places:

* **Players / students — you attack the running portal, you do *not* clone this repo.**
  Ask whoever runs the lab for its URL, open `/dbs401-oracle-app`, and sign in with a
  student account (e.g. `student1` / `Student@123`). Everything you need is reachable
  through the web app over HTTP — work the four challenges in the
  [challenge matrix](#vulnerability--ctf-challenge-matrix) and capture flags of the
  form `DBS401{...}`. Note: the repository ships with an answer key and patched
  sources, so cloning it would spoil the challenges — stick to the URL.
* **Hosts / instructors — you deploy the lab and hand players only the URL.**
  Follow [Quick Start & Installation](#quick-start--installation) to stand up an
  instance. On Docker or Kubernetes, set `RANDOMIZE_FLAGS=1` so every instance gets
  different flags, and for multi-team events give each team an isolated copy (one
  Docker host each, or one Kubernetes namespace each). Full flags and step-by-step
  solutions are in [`docs/ANSWER_KEY.md`](docs/ANSWER_KEY.md) — keep that for yourself.

---

## Demo

A realistic academic portal with four intentional vulnerabilities (the screenshots cover challenges 1–3):

| Student dashboard | Challenge 1 — Oracle UNION SQL injection |
|:---:|:---:|
| ![Student dashboard](docs/images/01-dashboard.jpg) | ![UNION SQL injection in search.php extracting a flag fragment](docs/images/02-challenge1-sqli.jpg) |
| **Challenge 2 — negative-quantity logic flaw** | **Challenge 3 — supply-chain poisoning** |
| ![store.php revealing the flag after a negative-quantity exploit](docs/images/03-challenge2-logic.jpg) | ![admin.php revealing the flag after manifest poisoning](docs/images/04-challenge3-supplychain.jpg) |

> The flags shown are per-instance random values from a `RANDOMIZE_FLAGS=1` run, not the real answers.

---

## Tech Stack

| Component | Technology | Description |
|:---|:---|:---|
| **Backend Language** | PHP 8.3+ | Server-side scripting runtime with session management |
| **Database Engine** | Oracle Database XE 21c / 23c Free | Enterprise RDBMS running on Pluggable Database (`XEPDB1` / `FREEPDB1`) |
| **Database Driver** | PHP OCI8 & Oracle Instant Client 21c | Native C-level Oracle Call Interface extension |
| **Web Server** | Apache 2.4 (`mod_php`, `mod_rewrite`) | HTTP server with directory alias & access control |
| **Operating System** | Ubuntu 22.04 / 24.04 LTS | Linux target environment |
| **Exploit Tooling** | Python 3 (`requests`, `urllib3`) | Automated PoC exploits and flag assembly decoders |
| **Security Standards** | OWASP Top 10 (A01: BAC, A03: Injection, A08: Software & Data Integrity Failures) | Realistic enterprise attack chains and secure remediations |
| **Containerization** | Docker & Docker Compose | One-command, cross-platform lab (no manual Oracle install) |
| **Orchestration** | Kubernetes (optional) | Multi-tenant deployment: one isolated instance per student/team for CTF events |
| **CI/CD** | GitHub Actions + GHCR | Runs the E2E tests on every push, then builds and publishes `ghcr.io/khanh1916/oracle-sec-lab-web` |

---

## Repository Structure

The application is a flat multi-page PHP app: every page at the repo root is
served under `/dbs401-oracle-app/<page>.php` and shares `config.php` + the
`inc_*.php` includes. The paths are a fixed contract — challenge URLs, the
Apache alias, `.htaccess` rules, the docs and the e2e tests all depend on
them. For a quick mental model, the root files group by role as follows.

| Group | Files | Role |
|-------|-------|------|
| **Entry & auth** | `index.php` · `login.php` · `logout.php` · `dashboard.php` | Landing, role-based redirect, bcrypt login/session, role dashboard |
| **Student pages** | `profile.php` · `schedule.php` · `exams.php` · `attendance.php` · `courses.php` · `grades.php` · `tuition.php` · `transcript.php` · `notifications.php` · `audit.php` | Everyday portal features (safe, parameterized queries) |
| **CTF challenge pages** | `search.php` (V1) · `store.php` (V2) · `partner_config.php` + `admin.php` (V3) · `course_lookup.php` (V4) · `secret_check.php` (decoy) | The intentionally-vulnerable endpoints — see the challenge matrix below |
| **Shared includes & config** | `config.php` · `lang.php` · `inc_head.php` · `inc_navbar.php` · `inc_footer.php` | DB/connection + login guard, EN/VI dictionary, page head, sidebar + footer shell (blocked from direct web access) |
| **Assets & server config** | `style.css` · `assets/fonts/` · `favicon.svg` · `.htaccess` | UI stylesheet (+ dark theme), self-hosted fonts and icons, favicon, Apache hardening |

Everything else is non-web tooling kept out of the document root by
`.htaccess`: `database/` (DDL, seed, provisioning), `secure_versions/`
(the patched solutions), `docs/`, `tools/`, `tests/`, `k8s/` and `docker/`.

Full tree:

```
oracle-sec-lab/
├── .github/workflows/
│   ├── docker-publish.yml      # CI: run E2E, then build & publish the image to GHCR
│   └── e2e.yml                 # CI: end-to-end tests against the full stack
├── config.php                  # Database connection (OCI8) & global configuration
├── index.php                   # Portal landing & role redirection
├── login.php                   # Authentication (bcrypt, session management)
├── logout.php                  # Session destruction & cookie cleanup
├── dashboard.php               # Student / Faculty / Admin dashboard & notice board
├── courses.php                 # Academic course catalog & registration (Enroll/Drop)
├── schedule.php                # Weekly class timetable & room schedule
├── exams.php                   # Examination schedule (dates, rooms, seats; bilingual)
├── attendance.php              # Attendance tracker (per-course %, 80% rule, session log)
├── grades.php                  # Faculty grading portal & roster scoring
├── tuition.php                 # Tuition fee billing, e-Invoices & virtual accounts
├── search.php                  # [VULN 1] Oracle SQL Injection (UNION-based)
├── course_lookup.php           # [VULN 4] Oracle PL/SQL Injection (EXECUTE IMMEDIATE)
├── profile.php                 # Full profile: details, edit contact & change password
├── notifications.php           # Notification Center (read/unread announcements)
├── handbook.php                # Student handbook (regulations, policies, lab usage)
├── support.php                 # Help & support contacts
├── store.php                   # [VULN 2] Business Logic Flaw (Negative Quantity)
├── transcript.php              # Official academic transcript record viewer
├── audit.php                   # Comprehensive security audit trail & event logger
├── partner_config.php          # [VULN 3A] Hidden partner configuration (Broken Access Control)
├── admin.php                   # [VULN 3B] Admin panel & Supply Chain update trigger
├── secret_check.php            # Secret key API (Legacy decoy challenge)
├── inc_head.php                # Shared document head (title, stylesheet, favicon)
├── inc_navbar.php              # Shared navbar: nav + campus, VI/EN switch, dark-mode toggle
├── inc_footer.php              # Shared site footer
├── lang.php                    # Bilingual (EN/VI) dictionary for the portal shell
├── style.css                   # Responsive UI stylesheet (incl. dark theme)
├── assets/fonts/               # Self-hosted Roboto + Remix Icon (UI works offline)
├── database/
│   ├── schema.sql              # Oracle DDL schema definition
│   ├── schema_portal.sql       # Notification, exam & attendance tables (called by schema.sql)
│   ├── seed.sql                # Seed data, courses, enrollments & fragmented flags
│   ├── seed_portal.sql         # Rows for the portal tables (called by seed.sql)
│   ├── vault.sql               # Challenge 4 schema: DBS401_VAULT (run as SYS after seed.sql)
│   ├── fix_refs.sql            # Post-seed verification report (read-only integrity checks)
│   ├── init_passwords.php      # Password hash generator (bcrypt cost 12)
│   ├── create_oracle_user.sql  # Creates the lab database user (run as SYSDBA)
│   ├── reset_db.sql            # Empties every table & restarts identities (then reseed)
│   ├── upgrade_v1.0.0.sql      # Adds the portal tables to a database from v1.0.0
│   └── apply_dynamic_flags.php # Per-instance flag generator (RANDOMIZE_FLAGS=1)
├── secure_versions/
│   ├── search_secure.php       # Patched Vuln 1 (Bind variables & character whitelist)
│   ├── store_secure.php        # Patched Vuln 2 (Server-side positive quantity validation)
│   ├── partner_config_secure.php # Patched Vuln 3A (Strict RBAC & approved URL allowlist)
│   ├── admin_update_secure.php # Patched Vuln 3B (update-source allowlist; signature check noted as conceptual)
│   ├── transcript_secure.php   # IDOR-protected transcript viewer
│   ├── course_lookup_secure.php # Patched Vuln 4 (calls the fixed function)
│   ├── course_lookup_secure.sql # The fixed function: static SQL, invoker's rights
│   └── secret_check_secure.php # Parameterized secret verification API
├── tools/
│   ├── exploit_flag3_local.py  # Fully automated PoC exploit for Vulnerability 3
│   ├── decode_helper.py        # Multi-stage flag decoding & assembly utility
│   └── verify_setup.php        # Pre-flight environment & challenge verification
├── docs/
│   ├── ARCHITECTURE.md         # Comprehensive system & data flow architecture
│   ├── DEPLOYMENT_GUIDE.md     # Step-by-step deployment guide for Ubuntu Linux
│   ├── ANSWER_KEY.md           # Official challenge walkthrough & solution guide
│   ├── DOCKER_GUIDE.md         # Docker Compose deployment & usage guide
│   └── ORACLE_PAYLOAD_CHEATSHEET.md # Oracle-specific SQL injection reference
├── docker/
│   ├── Dockerfile              # PHP 8.3 + Apache + OCI8 web image (+ partner :8081)
│   ├── entrypoint.sh           # Waits for DB, imports schema/seed, inits passwords
│   ├── apache-app.conf         # /dbs401-oracle-app alias (mirrors VM setup)
│   ├── apache-partner.conf     # Partner manifest vhost on port 8081 (Challenge 3)
│   └── partner-api/manifest.json # Baseline partner manifest (identical to setup.sh)
├── k8s/
│   ├── configmap.yaml          # Non-secret DB connection settings
│   ├── secret.yaml             # Lab credentials (well-known defaults)
│   ├── oracle-statefulset.yaml # Oracle 23c Free + PersistentVolume + probes
│   ├── oracle-service.yaml     # Headless Service (stable DNS "oracle")
│   ├── web-deployment.yaml     # PHP/Apache portal (same image as Docker)
│   ├── web-service.yaml        # ClusterIP for the portal & partner manifest
│   ├── networkpolicy.yaml      # Only the web pod of the same namespace reaches Oracle
│   ├── ingress.yaml            # Optional per-team hostnames
│   ├── kustomization.yaml      # Base bundle for one instance
│   └── README.md               # Why K8s + single & multi-team deployment
├── docker-compose.yml          # One-command lab: Oracle 23c Free + web app
├── setup.sh                    # Automated VM installation & deployment script
├── tests/
│   ├── e2e_challenges.py       # End-to-end test: all 4 challenges stay solvable, no shortcuts
│   ├── e2e_docs.py             # Runs the documented payloads so the docs can't drift from the app
│   ├── e2e_portal.py           # Regression test for the ordinary portal pages
│   ├── secure_versions.sh      # Checks that the patched pages work & refuse the attacks
│   └── reset_db.sh             # Checks reset_db.sql (wipes & reseeds the lab)
├── CONTRIBUTING.md             # How to contribute (keep the vulns intentional)
├── SECURITY.md                 # Security policy (the vulns are by design)
├── LICENSE                     # MIT License terms and copyright
└── README.md                   # This repository documentation
```

---

## Vulnerability & CTF Challenge Matrix

The application features **4 core vulnerabilities** with multi-step CTF flags, alongside multiple decoys to challenge automated scanners:

| Challenge | Vulnerability Type | Vulnerable Endpoint | Difficulty (Bug) | Flag Complexity | Flag Format |
|:---|:---|:---|:---:|:---:|:---|
| **Challenge 1** | Oracle UNION SQL Injection | `search.php?q=` | Easy | Very Hard | `DBS401{...}` |
| **Challenge 2** | Insecure Business Logic | `store.php` (POST) | Hard | Very Hard | `DBS401{...}` |
| **Challenge 3** | Access Control & Supply Chain | `partner_config.php` + `admin.php` | Hard | Very Hard | `DBS401{...}` |
| **Challenge 4** | Oracle PL/SQL Injection (`EXECUTE IMMEDIATE`) | `course_lookup.php` | Medium | Hard | `DBS401{...}` |

> Flag values are intentionally omitted here so the challenges stay solvable. Instructors can find the full flags and step-by-step solutions in [`docs/ANSWER_KEY.md`](docs/ANSWER_KEY.md).

### Summary of Challenges:
1. **Challenge 1 – Fragmented Oracle SQL Injection:**
   * Vulnerable parameter `?q=` at `search.php` uses string concatenation.
   * Weak DDL blacklist (`DROP`, `ALTER`) can be easily bypassed using `UNION SELECT`.
   * Flag 1 is split across three distinct tables with different encodings:
     * **Part A (Hex):** In table `FLAGS` (`FL1_PART_A`).
     * **Part B (Reverse String):** In table `AUDIT_LOGS` (`metadata_note`).
     * **Part C (Base64):** In table `CONFIG_STORE` (`sys_alpha_marker`).
2. **Challenge 2 – Credits Manipulation (Negative Quantity):**
   * Course material store (`store.php`) validates `credits >= cost`, but forgets to validate `quantity > 0`.
   * Ordering a negative quantity (`-20,000`) converts deduction into credit addition (`credits - (-2,000,000) = credits + 2,000,000`).
   * Accumulating credits allows purchasing the restricted "Exam Leak 2024 (CLASSIFIED)" item to reveal Flag 2.
3. **Challenge 3 – Supply Chain Poisoning via Broken Access Control:**
   * Hidden endpoint `partner_config.php` fails to enforce admin authorization, allowing any student to overwrite `CONFIG_STORE.update_url`.
   * When an administrator checks for updates (`admin.php?check_updates=1`), the server fetches an attacker-controlled JSON manifest.
   * If the manifest version is higher than `APP_VERSION`, `admin.php` combines the manifest's hex fragment with a server-side hardcoded suffix, revealing Flag 3.
4. **Challenge 4 – Oracle PL/SQL Injection (`EXECUTE IMMEDIATE`):**
   * `course_lookup.php` passes the course code as a **bind variable**, yet the stored function `FN_COURSE_LOOKUP` builds its query by string concatenation inside `EXECUTE IMMEDIATE` — so the injection lands in PL/SQL, not at the PHP call site. Binding at the app boundary does not protect a vulnerable stored program.
   * The function returns a single value via `... INTO`, so a naive `UNION SELECT` against the decoy-laden `PLSQL_VAULT` raises `TOO_MANY_ROWS`; the attacker must return exactly one row.
   * Flag 4 lives in `PLSQL_VAULT` (`label='CHALLENGE_4'`), owned by a separate schema (`DBS401_VAULT`). The app user cannot read that table, so the Challenge 1 injection alone does not solve this one: the way in is the vulnerable function.

---

## Application Modules

The application is structured as a full-featured university portal:
* **Academic Services:**
  * **Course Catalog & Registration (`courses.php`):** Browse curriculum, enroll in open courses, and drop courses before midterm.
  * **Weekly Class Timetable (`schedule.php`):** Interactive weekly schedule grid (Monday–Saturday, Slots 1–4) with classroom allocation.
  * **Examination Schedule (`exams.php`):** Per-student exam timetable (date, time, room, seat, form) with upcoming/completed status; institution-wide calendar for staff.
  * **Attendance Tracker (`attendance.php`):** Per-course attendance percentage, the 80% eligibility rule with warnings, and a session log; per-course aggregate for staff.
  * **Faculty Grading Portal (`grades.php`):** Instructors can view student class rosters and publish official grades.
  * **Tuition & Billing (`tuition.php`):** Credit-based fee calculation, e-Invoices, and virtual bank account integration.
  * **Transcript Viewer (`transcript.php`):** Secure transcript lookup with reference IDs.
* **Student Account:**
  * **Profile (`profile.php`):** View account & academic details, edit contact information, and change password (bcrypt).
  * **Notification Center (`notifications.php`):** DB-backed campus announcements with per-user read/unread state and a live navbar bell.
* **Administrative Services:**
  * **User Management (`admin.php`):** Full CRUD for students, teachers, and admins with cascade integrity.
  * **Security Audit Trail (`audit.php`):** System and user action audit log with IP and metadata tracking.
* **Campus Life:**
  * **Material Store (`store.php`):** Academic books and digital guides exchange.
  * **Student Directory (`search.php`):** Peer lookup.

### Portal Experience

The portal is wrapped in a modern app shell (purely cosmetic — no challenge logic depends on it):

* **Collapsible left sidebar + minimal top header:** grouped navigation (Study / Finance / Teaching / Administration / Utilities / Account) with an icon-rail collapse (persisted per user), off-canvas on mobile.
* **Bilingual interface (English / Tiếng Việt):** cookie-based i18n (`lang.php` + `t()`), applied across every portal page, the shared shell, dates/weekdays, and notification tags.
* **Light / Dark mode:** a no-flash theme toggle persisted per user.
* **Per-student home campus:** each student has a fixed primary campus (Hà Nội, Đà Nẵng, Cần Thơ, TP. Hồ Chí Minh, Quy Nhơn) shown read-only in the header.

---

## Pre-configured Accounts

| Username | Password | Role | Description |
|:---|:---|:---:|:---|
| `admin` | `Admin@DBS401!2024` | **Admin** | Full system administration, user management, update trigger |
| `teacher1` | `Teacher@123` | **Teacher** | Faculty instructor, course grading portal, student search |
| `student1` | `Student@123` | **Student** | Active student with 150 credits, enrolled in core courses |
| `student2` | `Student@123` | **Student** | Active student with 50 credits |
| `student3` | `Student@123` | **Student** | Active student with 200 credits |

---

## Quick Start & Installation

### Prerequisites
* **Operating System:** Ubuntu 22.04 / 24.04 LTS
* **RAM:** Minimum 4GB (Oracle XE requires ~2GB)
* **Storage:** Minimum 20GB free disk space
* **Core Components:** Apache2, PHP 8.3+ with OCI8 extension, Oracle Database XE 21c (or Oracle 23c Free), Python 3.

### Option A — Docker Compose (recommended, cross-platform)
The fastest way to run the full lab (Oracle + portal) with **no manual Oracle
installation**. Works on Linux, macOS, and Windows with Docker Desktop:
```bash
git clone https://github.com/Khanh1916/oracle-sec-lab.git
cd oracle-sec-lab
docker compose pull        # prebuilt web image from GHCR
docker compose up -d
```
Then open **http://localhost:8080/dbs401-oracle-app**. The first start takes a
few minutes while Oracle initializes. The web image is prebuilt by CI and
published to [GHCR](https://github.com/Khanh1916/oracle-sec-lab/pkgs/container/oracle-sec-lab-web);
to build it yourself instead, use `docker compose up -d --build` (~10–15 min).
Reset the lab anytime with `docker compose down -v`. All vulnerabilities, flags,
and seed data are identical to the VM setup — see [docs/DOCKER_GUIDE.md](docs/DOCKER_GUIDE.md).

> Needs Docker Compose v2 and ~4 GB free RAM. Images are `linux/amd64`.

### Option B — Automated VM Setup (Ubuntu)
Clone the repository and execute the installer with administrative privileges:
```bash
git clone https://github.com/Khanh1916/oracle-sec-lab.git /var/www/html/dbs401-oracle-app
cd /var/www/html/dbs401-oracle-app
sudo bash setup.sh
```

### Manual Database Import
If setting up Oracle Database manually:
```bash
# Connect as sysdba and create the database user
sqlplus sys/YOUR_SYS_PASSWORD@localhost:1539/XEPDB1 as sysdba << 'EOF'
CREATE USER dbs401_user IDENTIFIED BY dbs401_pass;
GRANT CONNECT, RESOURCE, CREATE SESSION TO dbs401_user;
GRANT CREATE TABLE, CREATE SEQUENCE, CREATE VIEW TO dbs401_user;
ALTER USER dbs401_user QUOTA UNLIMITED ON USERS;
EXIT;
EOF

# Import schema and seed data
sqlplus dbs401_user/dbs401_pass@localhost:1539/XEPDB1 @database/schema.sql
sqlplus dbs401_user/dbs401_pass@localhost:1539/XEPDB1 @database/seed.sql

# Create the Challenge 4 schema (as sysdba)
sqlplus sys/YOUR_SYS_PASSWORD@localhost:1539/XEPDB1 as sysdba @database/vault.sql dbs401_user

# Generate bcrypt password hashes
php database/init_passwords.php
```

### Option C — Kubernetes (multi-team CTF)
Kubernetes is **not** about making the lab lighter — on one machine, use Docker
Compose. Its purpose is running **many isolated instances at once** on shared
infrastructure: one vulnerable copy per student or team, each in its own
namespace, so one team's exploit can never affect another's database or flags.
It also gives mass provisioning/teardown, self-healing pods, per-namespace
resource quotas, and multi-node scheduling for CTF events and classrooms.

```bash
# Deploy one instance (the web image is pulled from GHCR automatically)
kubectl create namespace oracle-sec-lab
kubectl apply -k k8s/ -n oracle-sec-lab
kubectl port-forward -n oracle-sec-lab svc/web 8080:80 8081:8081
```
Full per-team instructions, Ingress, and quotas: [k8s/README.md](k8s/README.md).

### Accessing the Portal
* **Docker:** `http://localhost:8080/dbs401-oracle-app`
* **VM Local:** `http://127.0.0.1/dbs401-oracle-app`
* **VM LAN:** `http://<SERVER-IP>/dbs401-oracle-app`

---

## Testing & Verification Tools

The `tools/` directory provides utilities to verify, exploit, and decode challenges:

```bash
# 1. Pre-flight verification (ensures environment & files are intact)
php tools/verify_setup.php

# 2. Automated Exploit for Challenge 3 (Supply Chain Poisoning)
#    VM: target on port 80. On Docker add: --target-port 8080 --attacker-host host.docker.internal
python3 tools/exploit_flag3_local.py --target-host 127.0.0.1 --target-port 80

# 3. Decode & Assemble all CTF flags
python3 tools/decode_helper.py --assemble
```

---

## Secure Versions & Remediation

Each vulnerable endpoint has a corresponding hardened implementation in `secure_versions/`. Apache blocks that folder, so read the files as source code:

| Vulnerable Endpoint | Secure Implementation | Defense Mechanisms Applied |
|:---|:---|:---|
| `search.php` | `secure_versions/search_secure.php` | Parameterized queries with bind variables (`:kw`), input length constraint, strict regex whitelist (`^[\p{L}\p{N}\s\-_.]+$`). |
| `store.php` | `secure_versions/store_secure.php` | Server-side positive-integer validation: rejects a quantity of 0 or less (`$qty > 0`). |
| `partner_config.php` | `secure_versions/partner_config_secure.php` | Role-based authorization (`$_SESSION['role'] === 'admin'`), strict domain allowlist. |
| `admin.php` | `secure_versions/admin_update_secure.php` | Update URL whitelist verification, rejection of untrusted third-party manifest payloads. |
| `course_lookup.php` | `secure_versions/course_lookup_secure.php` + `course_lookup_secure.sql` | Fix the stored function: static SQL (no concatenation) or bound `EXECUTE IMMEDIATE ... USING`, invoker's rights. |

---

## Technical Documentation

For in-depth architectural and exploitation details, consult the `docs/` directory:
* [System Architecture](docs/ARCHITECTURE.md) – Component interactions, network topology, and RBAC matrix.
* [Deployment Guide](docs/DEPLOYMENT_GUIDE.md) – Complete step-by-step installation instructions for Oracle XE and OCI8 on Ubuntu.
* [Challenge Solution Guide](docs/ANSWER_KEY.md) – Complete walkthroughs, SQL payloads, and decoy explanations.
* [Oracle SQLi Cheatsheet](docs/ORACLE_PAYLOAD_CHEATSHEET.md) – Reference sheet for Oracle-specific injection techniques.
* [Step-by-step Writeup](https://khanh1916.github.io/notes/2026/10/20/oracle-sec-lab-walkthrough.html) ⚠️ **spoilers** – a black-box walkthrough of all four challenges on the companion blog (try them yourself first).

---

## Authors & Maintainers

* **Nguyen Nam Khanh** (a.k.a. Cao Thanh Lam) – Project Architecture, Security Research & Full-Stack / CTF Engineering
* **Nguyen Huu Phuc** – Initial Codebase & Foundation Architecture
* **Nguyen Cong Tien** – Penetration Testing & Quality Assurance (QA)
* **Nguyen Hai Anh** – Technical Documentation & Knowledge Base

---

## Contributing & Security

- **Contributing:** see [CONTRIBUTING.md](CONTRIBUTING.md). The one rule to
  remember — the challenge vulnerabilities are intentional; don't "fix" them in
  the main app (patched copies live in [`secure_versions/`](secure_versions/)).
- **Security:** the documented weaknesses are by design and should **not** be
  reported. For issues that go beyond the intended challenges (container escape,
  host exposure, tooling bugs), see [SECURITY.md](SECURITY.md).

---

## License & Attribution

This project is licensed under the **MIT License** – see the [LICENSE](LICENSE) file for complete details.

Copyright (c) 2026 **Nguyen Nam Khanh** (a.k.a. Cao Thanh Lam), **Nguyen Huu Phuc**, **Nguyen Cong Tien**, **Nguyen Hai Anh**. Released for database security education and offensive/defensive research.
