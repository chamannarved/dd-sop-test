1. Architecture OverviewPlaintext[Obsidian Vault] ──(rsync script)──► [Quartz Repo: content/] ──(git push)──► [GitHub Repo]
                                                                                   │
       ┌───────────────────────────────────────────────────────────────────────────┘
       ▼
[CI/CD Build: npx quartz build] ──► [Static HTML/CSS/JS]
                                           │
               ┌───────────────────────────┴───────────────────────────┐
               ▼                                                       ▼
  [Staging: GitHub Pages]                                [Production: Subdomain]
  (Public dummy data only)                               (Protected via Cloudflare Access)
Vault Separation: Your Obsidian vault lives outside the Quartz repository so .obsidian/ settings, drafts, and personal notes stay isolated.Selective Mirroring: A portable shell script syncs only your designated SOP folder into quartz/content/ and pushes changes to GitHub.Automated Deployment: Pushing to main triggers an automated static site build (npx quartz build) for either GitHub Pages (free staging) or Cloudflare Pages (production).Edge Authentication: In production, Cloudflare Access sits in front of your custom subdomain (sop.yourdomain.com) so outsiders hit a login wall before reaching any HTML or assets.2. Repository & Folder LayoutPlaintextdd-sop-test/                        # Quartz repository root
├── .github/
│   └── workflows/
│       └── deploy.yml              # GitHub Pages CI/CD build & deploy
├── content/                        # Synced Markdown SOPs (populated by script)
│   ├── index.md
│   ├── sops/
│   └── knowledge-base/
├── quartz/                         # Quartz core engine & theme files
├── quartz.config.ts                # Site title, theme, and baseUrl configuration
├── publish-sops.sh                 # Sync + commit + push automation script
└── package.json
3. Initial Quartz Setup3.1 Clone & InstallBashgit clone https://github.com/jackyzha0/quartz.git dd-sop-test
cd dd-sop-test
npm ci
3.2 Configure baseUrl (quartz.config.ts)Set baseUrl without https:// or a trailing slash to match your deployment target:GitHub Pages (Project Repo): "<username>.github.io/<repo-name>"Production Subdomain: "sop.yourdomain.com"3.3 Local Preview VerificationBashnpx quartz build --serve
Open http://localhost:8080 to verify [[wikilinks]], callouts, search, and folder navigation.4. Vault Sync & Git Automation (publish-sops.sh)Save this script in your Quartz repository root and make it executable (chmod +x publish-sops.sh):Bash#!/usr/bin/env bash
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
Optional: Scheduled Auto-Sync (systemd User Timer)~/.config/systemd/user/publish-sops.serviceIni, TOML[Unit]
Description=Sync Obsidian SOPs to Quartz and push to Git

[Service]
Type=oneshot
ExecStart=%h/Documents/GitHub/dd-sop-test/publish-sops.sh
~/.config/systemd/user/publish-sops.timerIni, TOML[Unit]
Description=Run publish-sops every 30 minutes

[Timer]
OnBootSec=5m
OnUnitActiveSec=30m
Persistent=true

[Install]
WantedBy=timers.target
Enable the timer:Bashsystemctl --user daemon-reload
systemctl --user enable --now publish-sops.timer
5. Staging Deployment: GitHub PagesSecurity Rule: Public GitHub Pages sites have no login wall. Use only non-sensitive dummy notes during GitHub Pages testing.5.1 GitHub Actions Workflow (.github/workflows/deploy.yml)YAMLname: Deploy Quartz site to GitHub Pages

on:
  push:
    branches:
      - main
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: "pages"
  cancel-in-progress: false

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: "22"
          cache: "npm"

      - name: Install dependencies
        run: npm ci

      - name: Build Quartz site
        run: npx quartz build

      - name: Setup GitHub Pages
        uses: actions/configure-pages@v5

      - name: Upload Pages artifact
        uses: actions/upload-pages-artifact@v3
        with:
          path: "public"

  deploy:
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    needs: build
    runs-on: ubuntu-latest
    steps:
      - name: Deploy to GitHub Pages
        id: deployment
        uses: actions/deploy-pages@v4
5.2 Repository ConfigurationPush your local repository to GitHub on the main branch.Open Settings → Pages → Build and deployment → Source and select GitHub Actions.Verify green build and deploy steps under the Actions tab.6. Production Migration: Custom Subdomain + Cloudflare AccessWhen moving from dummy notes to real team SOPs:Switch Repository Visibility: Make your GitHub repository Private before syncing real company SOPs.Update baseUrl: Change baseUrl in quartz.config.ts to "sop.yourdomain.com" and push to main.Deploy via Cloudflare Pages:In Cloudflare Dashboard → Workers & Pages → Create → Pages → Connect to Git, select your private Quartz repository.Set Build command to npx quartz build and Build output directory to public.Under Custom domains, add sop.yourdomain.com (requires domain DNS hosted on Cloudflare).Enforce Login with Cloudflare Access:Open Cloudflare Zero Trust → Access → Applications → Add an application → Self-hosted.Set the application domain to sop.yourdomain.com.Create an Allow policy restricting access to approved team email addresses, your company email domain, or an SSO provider (such as Google Workspace or One-Time PIN email verification).Lock down or disable direct public access to the *.pages.dev preview URL in Cloudflare Zero Trust so visitors cannot bypass the custom domain policy.Update VAULT_SOURCE: Point VAULT_SOURCE in publish-sops.sh to your production team SOPs folder and run ./publish-sops.sh.7. Verification & Troubleshooting ReferenceSymptomCauseFixUnstyled page / 404 on CSS & linksbaseUrl in quartz.config.ts does not match deployment pathUpdate baseUrl (include /<repo-name> for project GitHub Pages; omit for subdomains), push, and hard-refresh (Ctrl+Shift+R)rsync: change_dir ... ~/... failed~ does not expand inside double quotes in BashUse $HOME/... instead of ~/... in publish-sops.shDeleted vault notes still appear onlinersync missing --delete flagKeep --delete in rsync so removed notes are pruned from content/Timer/cron push fails silentlyNon-interactive shell cannot prompt for Git passwordConfigure SSH key authentication (git@github.com:...) for the origin remote
