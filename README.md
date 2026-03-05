# Fabric + Power BI Projects — Single Repo, Multiple Projects

## Overview

This repository implements a **single GitHub repository** strategy for managing multiple Microsoft Fabric / Power BI (PBIP) projects, with each project isolated in its own folder under `projects/`. One Fabric workspace is connected to each folder, enabling per-project Git integration while sharing one repo.

Core principles of this approach:

- **Fabric's Git integration is workspace-level** — each workspace syncs with one branch and one folder.
- **No Git submodules** — Fabric does not support submodules; all projects live as subfolders within one repo.
- **Trunk-based development** — workspaces stay connected to `main`; feature work is done on short-lived feature branches.
- **Sparse checkout** — developers can clone only the single project folder they need, avoiding downloading the entire repo.

---

## Repository Layout

```text
projects/
  git-essentials/     # WS - Git-Essentials
  copilot/            # WS - Copilot
  data-factory/       # WS - Data Factory
  rti/                # WS - RTI
  kql/                # WS - Kusto DB
docs/
  WORKSPACE_SETUP.md              # Step-by-step workspace Git connection guide
  github_for_multiple_fabric_projects.pdf   # Full lab guide (source for this README)
scripts/
  clone-one-project.sh    # Bash: sparse-clone a single project folder
  clone-one-project.ps1   # PowerShell: sparse-clone a single project folder
```

---

## Workspace–Git Mapping

Each Fabric workspace connects to the `main` branch and its own project subfolder:

| Workspace | Branch | Git Folder |
|---|---|---|
| WS - Git-Essentials | `main` | `projects/git-essentials` |
| WS - Copilot | `main` | `projects/copilot` |
| WS - Data Factory | `main` | `projects/data-factory` |
| WS - RTI | `main` | `projects/rti` |
| WS - Kusto DB | `main` | `projects/kql` |

> See [docs/WORKSPACE_SETUP.md](docs/WORKSPACE_SETUP.md) for step-by-step connection instructions.

---

## Labs

This repo is organized around four hands-on labs. The full PDF guide is at [`docs/github_for_multiple_fabric_projects.pdf`](docs/github_for_multiple_fabric_projects.pdf).

---

### Lab 1 — Repository Structure Setup

**Objective:** Create the GitHub repository and set up the folder structure for all projects on the `main` branch.

**Key steps:**

1. Create a GitHub repository (e.g., `fabric-central`) and add a `projects/` directory with one subfolder per project:
   ```text
   projects/git-essentials/
   projects/copilot/
   projects/data-factory/
   projects/rti/
   projects/kql/
   ```
2. Add at least one file per folder — Git does not track empty directories. A `.gitkeep` or a simple `README.md` is sufficient:
   ```bash
   echo "# Git Essentials Project" > projects/git-essentials/README.md
   # repeat for each folder, or touch projects/<folder>/.gitkeep
   ```
3. Commit and push the structure to `main`:
   ```bash
   git add projects/
   git commit -m "Initial project folders structure"
   git push origin main
   ```

**Additional considerations:**

- **Branch protection:** Require pull requests and reviews on `main` to enforce collaboration best practices.
- **Personal Access Token (PAT):** Fabric requires a fine-grained PAT with **Contents: read and write** access to connect workspaces to GitHub.
- **No submodules:** Fabric Git integration does not support Git submodules — keep all projects as plain subfolders.
- **Path length:** Combined item paths inside the workspace must stay under 250 characters.

---

### Lab 2 — Connect Fabric Workspaces to Repo Folders

**Objective:** Connect each Fabric workspace to `main` and its corresponding project folder.

**Prerequisites:**
- A Fabric workspace created for each project.
- Workspace admin privileges.
- The fine-grained PAT from Lab 1.

**Steps (repeat for each workspace):**

1. In the Fabric workspace, go to **Settings → Git integration**.
2. Select **GitHub** as the provider and enter:
   - **Repository URL:** `https://github.com/<YourOrg>/fabric-central.git`
   - **Branch:** `main`
   - **Folder:** the project's subfolder (e.g., `projects/rti`)
3. Provide the GitHub PAT when prompted.
4. **Initial sync direction:**
   - If one side is empty, Fabric copies content from the populated side automatically.
   - If both sides have content, choose **Commit** (workspace → Git) or **Update** (Git → workspace).
5. Verify connection — the workspace shows a Git status icon and the GitHub repo reflects the workspace contents.

**Important tips:**

| Tip | Detail |
|---|---|
| One workspace per folder | Each workspace only touches its own folder; other projects are unaffected. |
| Commit folder changes first | Always commit workspace folder structure changes before pulling from Git to avoid overwrites. |
| Empty folders disappear | Fabric does not track empty directories — use `.gitkeep` or a README placeholder. |
| Folder mirroring | The workspace's subfolder hierarchy is preserved in Git and vice versa. |

---

### Lab 3 — Feature Branches and Collaboration Workflow

**Objective:** Use feature branches for isolated development, keeping `main` stable and production-ready.

**Key idea:** Fabric workspaces remain connected to `main` for day-to-day use. All development happens on short-lived feature branches named after the project they target (e.g., `feature/rti-add-eventhouse-dashboard`).

**Workflow:**

1. **Create a feature branch** from `main`:
   ```bash
   git checkout -b feature/rti-add-eventhouse-dashboard main
   git push -u origin feature/rti-add-eventhouse-dashboard
   ```

2. **Option A — Isolated Fabric workspace (recommended for complex changes):**
   - Create a temporary workspace (e.g., "RTI Feature - Add Dashboard").
   - Connect it to the feature branch and the same folder (`projects/rti`).
   - Make changes and commit from this workspace to the feature branch.
   - Delete or disconnect the temporary workspace after merging.

3. **Option B — Work locally with PBIP files:**
   - Sparse-clone the repo (see Lab 4) to get only `projects/rti`.
   - Switch to the feature branch and edit PBIP/notebook files in VS Code or Power BI Desktop.
   - Commit and push to the feature branch from your local environment.

4. **Open a Pull Request** targeting `main`. The PR diff will be scoped to your project folder. Assign CODEOWNERS reviewers automatically (see [Additional Resources](#additional-resources) below).

5. **Merge and sync:**
   - After the PR is approved and merged, go to the primary workspace (e.g., "WS - RTI") and click **Update from Git** to pull the latest `main` changes.
   - All other workspaces remain unaffected.

6. **Clean up:** Delete the feature branch and any temporary workspaces.

**Filtering history by project:**
```bash
git log -- projects/rti
```

---

### Lab 4 — Sparse Checkout: Clone Only One Project Folder

**Objective:** Allow developers to work on a single project locally without downloading the entire monorepo.

**Why sparse checkout?** A standard `git clone` fetches all files. With sparse checkout, Git records the full history in `.git` but only populates the working directory with the paths you specify. This is especially useful for PBIP workflows.

**Prerequisites:** Git 2.25+ (2.27+ recommended for full `sparse-checkout` support).

**Steps (manual):**

```bash
# 1. Clone without checking out any files
git clone --filter=blob:none --no-checkout https://github.com/<YourOrg>/fabric-central.git
cd fabric-central

# 2. Enable cone-mode sparse checkout
git sparse-checkout init --cone

# 3. Set the folder you want
git sparse-checkout set projects/rti

# 4. Check out main
git checkout main
```

After these steps your working directory contains **only** `projects/rti`. Other project folders are absent.

**Helper scripts** in this repo wrap the above steps:

```bash
# Bash (Linux/macOS)
./scripts/clone-one-project.sh https://github.com/<org>/repo.git rti

# PowerShell (Windows)
.\scripts\clone-one-project.ps1 -RepoUrl https://github.com/<org>/repo.git -Project rti
```

**Working in sparse mode:**

```bash
# Add another project folder later
git sparse-checkout add projects/data-factory

# Return to a full checkout
git sparse-checkout disable
git checkout main
```

**PBIP workflow:**

1. After sparse-cloning, open `projects/<your-project>` in VS Code or Power BI Desktop (Developer Mode).
2. Make changes to PBIP files.
3. Commit and push to a feature branch, then open a PR as described in Lab 3.
4. After merge, update the Fabric workspace from Git.

---

## Additional Resources

The following supplemental files and templates improve collaboration and enforce best practices.

### CODEOWNERS

Define per-project code owners so PRs automatically request reviews from the right people. Create `.github/CODEOWNERS`:

```text
/projects/git-essentials/  @usernameGitEssentials
/projects/copilot/         @usernameCopilot
/projects/data-factory/    @usernameDataFactory
/projects/rti/             @usernameRTI
/projects/kql/             @usernameKustoDB
```

Enable **"Require review from Code Owners"** in GitHub branch protection for `main`.

### Pull Request Template

Create `.github/pull_request_template.md` to standardize PR descriptions:

```markdown
## Summary
Describe the changes and why they're needed.

## Scope
- [ ] Changes are **only** in one project folder (`projects/<project-name>/...`)
- [ ] If changes span multiple projects, explain why and notify all project owners.

## Testing
- [ ] Verified working in Fabric workspace or local PBIP.
- [ ] Added or updated documentation as needed.
```

### CI Scope Guard (GitHub Actions)

Optional workflow to prevent accidental cross-project changes. Create `.github/workflows/ci-scope.yml`:

```yaml
name: Validate Project Scope
on:
  pull_request:
    branches: [main]
jobs:
  scope:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }
      - name: Check changed folders
        run: |
          CHANGED=$(git diff --name-only origin/main...HEAD | grep '^projects/')
          UNIQUE_FOLDERS=$(echo "$CHANGED" | cut -d/ -f2 | sort -u)
          COUNT=$(echo "$UNIQUE_FOLDERS" | wc -w)
          echo "Folders changed: $UNIQUE_FOLDERS"
          if [ $COUNT -gt 1 ]; then
            echo "Error: PR touches multiple project folders ($UNIQUE_FOLDERS)."
            exit 1
          fi
```

This fails any PR that unintentionally modifies more than one project folder.

### .gitignore

Prevent committing unsupported binary files:

```gitignore
# Only PBIP (folder-based) projects are source-controlled — exclude PBIX/PBIT
*.pbix
*.pbit

# Common OS/IDE files
.DS_Store
*.user
.sass-cache/
*.vs/
```

---

## Prerequisites

- GitHub fine-grained PAT with **Contents: read and write** permission for this repo
- Git 2.25+ (2.27+ recommended)
- Microsoft Fabric with workspace admin rights

## Getting Started

1. **Clone the repo** — full clone or sparse (see Lab 4 / scripts above)
2. **Create a Fabric workspace** per project if not already done
3. **Connect each workspace to Git** — Settings → Git Integration → GitHub, set branch to `main` and folder to `projects/<project>`
4. **Click Connect and sync** — Fabric mirrors the folder into the workspace
5. **Develop on feature branches**, merge via PR, then click **Update from Git** in the workspace

For full setup details see [docs/WORKSPACE_SETUP.md](docs/WORKSPACE_SETUP.md).
