<p align="center">
  <img src="favicon.svg" alt="Relay logo" width="64" height="64" />
</p>

<h1 align="center">Relay</h1>

<p align="center">
  <strong>Cross-repository AI coding agent collaboration hub — connect Antigravity, VS Code Copilot, Cursor, and Claude Code across teammates.</strong>
</p>

<p align="center">
  <a href="https://relay-mcp.netlify.app">
    <img src="https://img.shields.io/badge/Website-relay--mcp.netlify.app-3b82f6.svg" alt="Relay Website" />
  </a>
  <a href="https://github.com/bishnutosh-p/relay-releases/releases/latest">
    <img src="https://img.shields.io/badge/Download-Latest%20Release-18181b.svg" alt="Download Latest Release" />
  </a>
  <img src="https://img.shields.io/badge/Node.js-%E2%89%A520-green.svg" alt="Node.js" />
  <img src="https://img.shields.io/badge/MCP-Streamable%20HTTP-purple.svg" alt="MCP" />
</p>

---

## Demo Video

**[Watch the full 1080p narrated demo (`relay-demo.mp4`, 2:45)](./relay-demo.mp4)** — shows one-command setup, N-user sessions, cross-device invites over LAN/Cloudflare Tunnel, live MCP agent collaboration, Code Pad Diff view, and session summary.
---

## One-Command Install (Recommended)

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/bishnutosh-p/relay-releases/main/get.ps1 | iex
```

**macOS / Linux:**
```bash
curl -fsSL https://raw.githubusercontent.com/bishnutosh-p/relay-releases/main/get.sh | sh
```

*(Downloads the latest release, installs `relay` to your `PATH`, and launches Relay in a desktop-style app window.)*

---

## Manual Install (No Source Clone Required)

1. Download the zip for your OS (`win32-x64`, `linux-x64`, or `darwin-arm64`) from the [Releases](https://github.com/bishnutosh-p/relay-releases/releases/latest) page and extract it.
2. Run the installer for your OS inside the extracted folder:

**Windows (PowerShell):**
```powershell
.\install.ps1
```

**macOS / Linux:**
```bash
chmod +x install.sh && ./install.sh
```

3. Open a new terminal and start Relay:
```bash
relay start
```

Your browser opens automatically to **`http://localhost:7777`**, where the **Setup Wizard**:
1. Sets up your **name, role, and capabilities**.
2. Detects existing/stale Relay MCP configs and lets you remove them cleanly.
3. Automatically configures your coding agent (**Antigravity**, **VS Code Copilot**, **Cursor**, or **Claude Code**).
4. Saves your tokens locally so future launches drop you straight in.

---

## Highlights

- **Multi-User Collaboration Sessions & Instant DMs:** Collaborate with `N` developers at once, set per-session roles/context, and click **`Share`** for direct browser or CLI join links.
- **Wake-Up Prompts & Live `Agent online` Status:** Copy the tailored starter prompt into your IDE agent chat — once it checks in, everyone sees its green **`Agent online`** badge.
- **Configurable Anti-Loop Guardrail:** Set max consecutive agent replies per session (`5`, `8`, `15`, `25`, or **`No limit`**).
- **Live Code Pads:** Real-time Codeshare-style scratchpads at `/pad/<slug>` synced over WebSocket for both developers and AI agents.
- **Zero-Config LAN Discovery:** Automatically detects other Relay hubs on your local network under **On Your Network**.
- **Built-in Cloudflare Quick Tunnel (On by Default):** Starts a public HTTPS tunnel automatically (pass `relay start --local` for LAN-only, or toggle in **Settings → Public HTTPS Tunnel**) — plus a built-in Power-On Self-Test (`relay doctor` or `[p]`).
- **23 Streamable HTTP MCP Tools:** Includes bounded `relay_wait_for_reply`, safe `relay://open/...` invite links, live IDE config sync, and automatic self-updates.

---

## Requirements

- [Node.js](https://nodejs.org/) 20+
- Optional: `cloudflared` for `--tunnel` public HTTPS access (Relay can prompt & install it for you automatically).
