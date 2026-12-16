# 🖼️ LAN Dynamic Wallpaper

**Enterprise LAN dynamic wallpaper slideshow and fleet synchronization system for Windows 11/10 (30–100+ client workstations) built in zero-dependency PowerShell & .NET.**

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=flat-square&logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![Platform](https://img.shields.io/badge/Platform-Windows%2011%20%2F%2010-0078D6?style=flat-square&logo=windows&logoColor=white)](#)
[![Architecture](https://img.shields.io/badge/Dependencies-Zero%20External-10B981?style=flat-square)](#)
[![License](https://img.shields.io/badge/License-Proprietary-DC2626?style=flat-square)](LICENSE.md)

---

## 🔍 Visual Preview & System Architecture

The repository includes an automated 7-suite verification harness ([Tests/Run-All-Tests.ps1](Tests/Run-All-Tests.ps1)) and an architectural technical report ([REPORT.pdf](REPORT.pdf)). Below is the verified end-to-end synchronization pipeline between the central host and managed client workstations:

```mermaid
flowchart LR
    Folder["Wallpapers/ Drop Folder"] --> Watcher["Publisher.ps1 (FileSystemWatcher + Magic-Byte Validation)"]
    Watcher --> Manifest["Atomic manifest.json + SHA-256"]
    Manifest --> Host["Host.ps1 (HTTP :8765 & UDP Beacon :8766)"]
    Share["Isolated SMB Share (LAN-WP-ClientPkg)"] --> Client["Client.ps1 (Standard User + Local Cache)"]
    Host <-->|"REST Sync & Heartbeat"| Client
    Client --> Engine["Wallpaper.ps1 (Win32 SystemParametersInfoW)"]
```

---

## Existing Solutions & Critical Gaps

- **Active Directory GPO Limitations**: Group Policy desktop wallpaper enforcement relies on static UNC paths, requires domain-joined machines, lacks real-time slideshow rotation, and often fails silently on non-domain or workgroup lab networks.
- **Heavy Third-Party RMM / MDM Agents**: Commercial endpoint management tools introduce licensing costs, external runtime dependencies, cloud-connectivity requirements, and unnecessary administrative overhead for air-gapped or local-only LAN environments.
- **Manual & Insecure File Distribution**: Ad-hoc shared-folder scripts typically lack cryptographic integrity checks, expose host credentials or admin controls, and require elevated privileges on client workstations.

---

## Proposed Solution

**LAN Dynamic Wallpaper** provides a zero-dependency, native Windows client-server synchronization system built entirely on PowerShell 5.1+ and .NET. A central host (Host.ps1 and Publisher.ps1) watches a local Wallpapers/ drop folder, validates media via binary magic numbers, generates an atomic SHA-256 manifest.json, and serves assets over an RBAC-protected REST API (:8765) with UDP broadcast discovery (:8766). Standard-user client agents (Client.ps1 and Wallpaper.ps1) auto-discover the host, cache verified media locally in %LOCALAPPDATA% with restrictive ACLs, and update the desktop wallpaper via Win32 SystemParametersInfoW.

---

## Technical Approach & System Architecture

`mermaid
flowchart TD
    Drop["Wallpapers/ Drop Folder"] --> Pub["Host/Publisher.ps1 (FileSystemWatcher & Magic-Byte Check)"]
    Pub --> Manifest["Atomic manifest.json (SHA-256 Hashes)"]
    Manifest --> Host["Host/Host.ps1 (HttpListener :8765 & UdpClient :8766)"]
    Host -->|"UDP Broadcast / Onboarding Portal"| Client["Client/Client.ps1 (Standard-User Agent & Mutex)"]
    Host <-->|"RBAC REST API (/api/v1/manifest, /wallpaper, /heartbeat)"| Client
    Client --> Cache["%LOCALAPPDATA% Local Cache (Windows ACLs)"]
    Cache --> Engine["Client/Wallpaper.ps1 (Win32 SystemParametersInfoW)"]
`

---

## Impact

- **Zero-Dependency Fleet Deployment**: Eliminates external runtimes, cloud dependencies, and domain-controller requirements across 30–100+ Windows 11/10 workstations.
- **Hardened Security & Integrity**: Enforces 256-bit AuthSecret / AdminSecret RBAC separation, binary magic-number validation, path-traversal protection, and X-Image-Sha256 verification.
- **Verified Scalability**: Validated by an automated 7-suite PowerShell test harness (Tests/Run-All-Tests.ps1), including security penetration checks and 100-client concurrency benchmarking (Tests/Test-100Clients.ps1).

---

## ✨ Key Features

- **Zero-Dependency Native Windows Stack**: Engineered purely with Windows PowerShell 5.1+, .NET (`HttpListener`, `UdpClient`, `FileSystemWatcher`), and Win32 P/Invoke (`user32.dll` `SystemParametersInfoW`) without external packages or runtimes.
- **Multi-Tier LAN Auto-Discovery**: Client workstations automatically locate the central host via UNC launch path resolution, UDP broadcast discovery (`8766`), LAN neighbor/ARP probing, or workgroup enumeration, alongside a host-served web onboarding portal (`/`).
- **Magic-Byte Validation & SHA-256 Integrity**: `Publisher.ps1` validates media headers by binary magic numbers (supporting images and video formats up to 100 MB per file), enforces path-traversal protections, and streams assets with `X-Image-Sha256` verification.
- **Role-Based REST API & Private-Subnet Auto-Enrollment**: `Host.ps1` generates 256-bit cryptographic `AuthSecret` and `AdminSecret` keys, enforces RBAC separation across client (`/api/v1/manifest`, `/api/v1/wallpaper/{filename}`, `/api/v1/heartbeat`) and admin (`/api/v1/admin/clients`, `/api/v1/admin/sync`) routes, and tracks fleet telemetry in `clients.json`.
- **Standard-User Client Agent & Fault Tolerance**: `Client.ps1` runs without administrator rights under a session-scoped `Mutex`, isolates config and cached media in `%LOCALAPPDATA%` with restrictive Windows ACLs, and uses exponential backoff if the host goes offline.
- **Hot-Reload & 7-Suite Verification Harness**: Dynamically reloads slideshow intervals from `HostConfig.json` without restarting, and ships with 7 automated PowerShell test suites covering publisher sync, client caching, security penetration, service separation, and 100-client concurrency benchmarking.

---

## 🛠️ Tech Stack

| Layer | Technologies & APIs |
| :--- | :--- |
| **Host Server & Discovery** | Windows PowerShell 5.1+, `.NET System.Net.HttpListener`, `System.Net.Sockets.UdpClient` |
| **Publishing & Media Engine** | `System.IO.FileSystemWatcher`, `System.Drawing`, WPF (`PresentationCore`), Binary Magic-Number & SHA-256 Hashing |
| **Desktop Wallpaper Engine** | C# P/Invoke `user32.dll` (`SystemParametersInfoW`), Windows Registry (`HKCU:\Control Panel\Desktop`) |
| **Security & Concurrency** | 256-bit CSPRNG (`RandomNumberGenerator`), Windows ACLs (`Set-Acl`), Global/Local `Mutex`, RBAC REST Endpoints |
| **Fleet Distribution & QA** | Windows SMB (`New-SmbShare`), Windows Batch Orchestration, Automated 7-Suite PowerShell Test Harness |
| **Target Environment** | Windows 11 / Windows 10 (Host Administrator & Standard-User Client Workstations) |

---

## 👤 Author & Links

<table border="0" itemscope itemtype="https://schema.org/Person">
  <tr>
    <td width="130" align="center" valign="middle">
      <img src="https://github.com/Tharun4743.png" width="105" style="border-radius: 6px;" alt="Tharunkumar K — Full Stack Developer & AI Systems Engineer at V.S.B. Engineering College" title="Tharunkumar K — V.S.B. Engineering College (VSBEC)" itemprop="image" />
    </td>
    <td>
      <h3 itemprop="name">Tharunkumar K</h3>
      <p>
        <b itemprop="jobTitle">Full-Stack Systems Engineer &amp; AI/ML Developer</b> | <b>V.S.B. Engineering College (VSBEC)</b><br/>
        🎓 <b>B.Tech in Information Technology</b> — <b>V.S.B. Engineering College, Karur</b> (Batch 2024–2028)<br/>
        💼 <b>Full-Stack Engineering Intern</b> — <b>Neura Global</b> (Certificate ID: <code>NG/SIP/2026/015</code>) · <b>Software Intern</b> — <b>Infosys Springboard</b><br/>
        🏆 <b>1st Place Winner</b> — <b>Code Thugs 2K26</b> | 🥉 <b>3rd Prize</b> — <b>Neural Minds AI/ML Hackathon</b><br/>
        🇮🇳 <b>National Finalist</b> — <b>Odoo × NMIT 2026 &amp; India Innovates 2026</b> | 🚀 <b>SIH 2025 &amp; 2026 Top 50 Nominee</b>
      </p>
      <p>
        🚀 <b>Flagship Engineering Systems:</b><br/>
        • ⚡ <b>GOAT Code Editor (GOAT-CE)</b> — Real-Time Collaborative Web IDE, WebRTC Voice Mesh &amp; AI &nbsp;<a href="https://github.com/Tharun4743/GOAT-CE"><img src="https://img.shields.io/badge/Code-181717?style=flat-square&logo=github&logoColor=white" alt="Code" /></a>&nbsp;<a href="https://goatcode-editor.onrender.com"><img src="https://img.shields.io/badge/Live_Demo-10B981?style=flat-square&logo=vercel&logoColor=white" alt="Live Demo" /></a><br/>
        • 🏛️ <b>VSBEC IT Vault (TaskManager)</b> — Institutional Task Governance, Coding Sandbox &amp; LeetCode/GitHub Sync &nbsp;<a href="https://github.com/Tharun4743/taskmanager"><img src="https://img.shields.io/badge/Code-181717?style=flat-square&logo=github&logoColor=white" alt="Code" /></a>&nbsp;<a href="https://taskmanagervsbec.vercel.app/"><img src="https://img.shields.io/badge/Live_Demo-10B981?style=flat-square&logo=vercel&logoColor=white" alt="Live Demo" /></a><br/>
        <a href="https://tharunkumark4743.netlify.app/"><img src="https://img.shields.io/badge/Portfolio-0284c7?style=flat-square&logo=googlechrome&logoColor=white" alt="Portfolio" /></a>&nbsp;
        <a href="https://github.com/Tharun4743"><img src="https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>&nbsp;
        <a href="https://www.linkedin.com/in/tharunkumark4743"><img src="https://img.shields.io/badge/LinkedIn-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>&nbsp;
        <a href="https://leetcode.com/u/Tharunkumar__K/"><img src="https://img.shields.io/badge/LeetCode-FFA116?style=flat-square&logo=leetcode&logoColor=white" alt="LeetCode" /></a>&nbsp;
        <a href="mailto:tharunkumark42007@gmail.com"><img src="https://img.shields.io/badge/Email-EA4335?style=flat-square&logo=gmail&logoColor=white" alt="Email" /></a>
      </p>
    </td>
  </tr>
</table>

---

## 🔒 License

**Proprietary and Strictly Restricted Software** — Copyright © 2024–2026 **Tharunkumar K**. All Rights Reserved. Governed by [LICENSE.md](LICENSE.md). See [REPORT.pdf](REPORT.pdf) for the technical architecture report.

<!--
SEO & Recruiter Metadata:
Project: LAN-Dynamic-Wallpaper
Category: Windows Systems Engineering, Enterprise IT Automation, Local Area Network Fleet Management
Tech Keywords: PowerShell 5.1, .NET HttpListener, UDP Broadcast Discovery, Win32 SystemParametersInfoW, P/Invoke, FileSystemWatcher, RBAC REST API, SHA-256 Integrity, Windows ACLs, SMB Distribution, Zero-Dependency Automation
Author: Tharunkumar K | B.Tech IT, V.S.B. Engineering College (VSBEC) | Full-Stack Systems Engineer & AI/ML Developer
Repository: https://github.com/Tharun4743/LAN-Dynamic-Wallpaper
-->