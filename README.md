```markdown
# Team SOP & Knowledge Base (Quartz + Obsidian)

A static documentation and Standard Operating Procedure (SOP) site built with **Quartz**, synced from a local **Obsidian** vault, staged on **GitHub Pages**, and deployed in production behind **Cloudflare Access** on a custom subdomain.

---

## Architecture Overview

```text
[Obsidian Vault] ──(publish-sops.sh)──► [Quartz Repo: content/] ──(git push)──► [GitHub Repo]
                                                                                     │
         ┌───────────────────────────────────────────────────────────────────────────┘
         ▼
[CI/CD Build: npx quartz build] ──► [Static HTML/CSS/JS]
                                             │
                 ┌───────────────────────────┴───────────────────────────┐
                 ▼                                                       ▼
    [Staging: GitHub Pages]                                [Production: Subdomain]
    (Public dummy data only)                               (Protected via Cloudflare Access)

```

* **Vault Separation:** Your Obsidian vault lives outside this repository so `.obsidian/` settings, rough drafts, and personal notes remain isolated.
* **Selective Mirroring:** `publish-sops.sh` mirrors your designated SOP folder into `content/` using `rsync --delete` and pushes changes to GitHub.
* **Automated CI/CD:** Pushing to `main` automatically builds and deploys the static site.
* **Access Protection:** Production runs on a custom subdomain (e.g., `sop.yourdomain.com`) gated by **Cloudflare Access** so unauthorized visitors cannot view pages or assets.

---

## Repository Structure

```text
.
├── .github/
│   └── workflows/
│       └── deploy.yml          # GitHub Pages build & deployment workflow
├── content/                    # Synced Markdown SOPs (populated by publish-sops.sh)
│   ├── index.md
│   ├── sops/
│   └── knowledge-base/
├── quartz/                     # Quartz core engine and layout components
├── quartz.config.ts            # Site metadata, theme, and baseUrl configuration
├── publish-sops.sh             # Vault-to-repo sync and Git push script
├── package.json
└── README.md

```

---

## Prerequisites

* **Node.js** (v22+) and `npm`
* **Git** configured with non-interactive authentication (SSH key or credential helper) for automated pushes
* **rsync** (pre-installed on most Linux/macOS systems)
* An **Obsidian** vault folder containing your Markdown notes

---

## Quick Start

### 1. Install Dependencies

```bash
npm ci

```

### 2. Configure `baseUrl`

Edit `quartz.config.ts` and set `baseUrl` (without `https://` or a trailing slash) to match your target environment:

* **GitHub Pages (Project Repo):** `<username>.github.io/<repo-name>`
* **GitHub Pages (User/Org Repo):** `<username>.github.io`
* **Production Subdomain:** `sop.yourdomain.com`

### 3. Preview Locally

```bash
npx quartz build --serve

```

Open `http://localhost:8080` to verify `[[wikilinks]]`, callouts, search indexing, and folder navigation.

---

## Syncing from Obsidian (`publish-sops.sh`)

Keep your Obsidian vault in its own directory (e.g., `$HOME/Documents/dummy-vault/` or `$HOME/Documents/Team-SOPs/`). Run `./publish-sops.sh` to mirror notes into `content/`, commit changes, and push to `main`.

### Usage

```bash
# Make executable once
chmod +x publish-sops.sh

# Sync using default VAULT_SOURCE
./publish-sops.sh

# Or override the source vault path at runtime
VAULT_SOURCE="$HOME/Documents/Team-SOPs/" ./publish-sops.sh

```

### Script Reference (`publish-sops.sh`)

```bash
#!/usr/bin/env bash
set -euo pipefail

# Default vault source folder (override via VAULT_SOURCE=/path/to/vault ./publish-sops.sh)
VAULT_SOURCE="${VAULT_SOURCE:-$HOME/Documents/dummy-vault/}"

# Resolve Quartz repository directory dynamically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
QUARTZ_DIR="${QUARTZ_DIR:-$SCRIPT_DIR}"

# Mirror vault SOPs into content/, deleting removed files and ignoring internal folders
rsync -av --delete \
  --exclude '.obsidian/' \
  --exclude '.git/' \
  --exclude '.trash/' \
  "$VAULT_SOURCE" "$QUARTZ_DIR/content/"

cd "$QUARTZ_DIR"

# Commit and push only if content changed
git add content/
if git diff --cached --quiet; then
  echo "No SOP changes to publish."
  exit 0
fi

git commit -m "Sync SOPs from Obsidian vault ($(date '+%Y-%m-%d %H:%M'))"
git push origin main

```

---

## Optional: Automated Scheduled Sync (`systemd`)

To run `publish-sops.sh` automatically every 30 minutes on Linux (`systemd`):

1. **Create `~/.config/systemd/user/publish-sops.service`:**
```ini
[Unit]
Description=Sync Obsidian SOPs to Quartz and push to Git

[Service]
Type=oneshot
ExecStart=%h/Documents/GitHub/dd-sop-test/publish-sops.sh

```


2. **Create `~/.config/systemd/user/publish-sops.timer`:**
```ini
[Unit]
Description=Run publish-sops every 30 minutes

[Timer]
OnBootSec=5m
OnUnitActiveSec=30m
Persistent=true

[Install]
WantedBy=timers.target

```


3. **Enable and start the timer:**
```bash
systemctl --user daemon-reload
systemctl --user enable --now publish-sops.timer

```



---

## Staging Deployment (GitHub Pages)

> **Security Notice:** Public GitHub Pages deployments are publicly accessible on the internet. Use only non-sensitive dummy notes when testing on GitHub Pages.

1. Push your repository to GitHub on the `main` branch.
2. In your GitHub repository, go to **Settings → Pages → Build and deployment → Source** and select **GitHub Actions**.
3. The workflow in `.github/workflows/deploy.yml` runs `npx quartz build` and deploys `public/` automatically on every push to `main`.

---

## Production Deployment (Subdomain + Cloudflare Access)

When transitioning from dummy notes to internal team SOPs:

1. **Make the GitHub Repository Private:** Switch repository visibility to **Private** before syncing sensitive SOPs.
2. **Update `baseUrl`:** Set `baseUrl: "sop.yourdomain.com"` in `quartz.config.ts` and push to `main`.
3. **Connect to Cloudflare Pages:**
* Open **Cloudflare Dashboard → Workers & Pages → Create → Pages → Connect to Git**.
* Select your private repository, set **Build command** to `npx quartz build`, and **Build output directory** to `public`.
* Under **Custom domains**, add `sop.yourdomain.com` (domain DNS must be managed by Cloudflare).


4. **Enforce Login with Cloudflare Access:**
* Go to **Cloudflare Zero Trust → Access → Applications → Add an application → Self-hosted**.
* Configure the application for `sop.yourdomain.com`.
* Add an **Allow** policy restricted to your team's email addresses, company domain, or identity provider (e.g., Google Workspace or One-Time PIN email login).
* Restrict or disable public access to the default `*.pages.dev` preview URL in Cloudflare Zero Trust so all traffic goes through the protected subdomain.


5. **Point `VAULT_SOURCE` to Production SOPs:** Update `VAULT_SOURCE` in `publish-sops.sh` to your live SOP folder and run `./publish-sops.sh`.

---

## Troubleshooting

| Issue | Cause | Solution |
| --- | --- | --- |
| **Broken CSS / 404 on internal links** | `baseUrl` in `quartz.config.ts` does not match the live URL path | Include `/<repo-name>` for project GitHub Pages; use bare `sop.yourdomain.com` for subdomains, then hard-refresh (`Ctrl+Shift+R`) |
| **`rsync: change_dir ... ~/... failed`** | `~` does not expand inside double quotes in Bash | Use `$HOME/...` instead of `~/...` in `publish-sops.sh` |
| **Deleted notes remain on the site** | Missing `--delete` flag in `rsync` | Keep `--delete` enabled so deleted vault files are removed from `content/` |
| **Scheduled timer push fails** | Non-interactive shell cannot prompt for HTTPS credentials | Configure SSH key authentication (`git@github.com:...`) for the `origin` remote |

```

<ElicitationsGroup message="What would you like to do next?">
  <Elicitation label="Walk through Cloudflare Access setup" query="Walk through the exact Cloudflare Zero Trust Access application and policy steps to restrict a subdomain to team members."/>
  <Elicitation label="Exclude draft notes with frontmatter" query="How do I configure Quartz so notes marked with draft: true in frontmatter are excluded from the build?"/>
  <Elicitation label="Switch Git remote to SSH" query="How do I switch my local Git repository remote from HTTPS to SSH so automated pushes work without password prompts?"/>
</ElicitationsGroup>

```
