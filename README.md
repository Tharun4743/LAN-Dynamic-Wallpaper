# LAN-Dynamic-Wallpaper — PowerShell LAN Wallpaper Sync

[![PowerShell](https://img.shields.io/badge/Shell-PowerShell-5391FE?style=flat-square&logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![Windows](https://img.shields.io/badge/Platform-Windows-0078D6?style=flat-square&logo=windows&logoColor=white)](#)

A **PowerShell (`.ps1`) and Batch (`.bat`)** utility suite (`Host.ps1`, `Client.ps1`, `Publisher.ps1`, `Wallpaper.ps1`) for synchronizing dynamic desktop wallpapers across Windows machines on a local area network.

---

## ⚙️ Technical Approach & System Architecture

```mermaid
flowchart LR
    Publisher["Publisher.ps1 / Host.ps1"] --> LAN["Local Area Network"]
    LAN --> Client["Client.ps1"]
    Client --> Wallpaper["Wallpaper.ps1 (Windows Desktop)"]
```

---

## 🔒 License

Governed by [LICENSE.md](LICENSE.md). • [Technical Report](REPORT.pdf)
