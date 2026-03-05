


# Workspace Setup (One Workspace per Project Folder, all on `main`)

## Goal
Each Fabric workspace connects to:
- Branch: `main`
- Folder: `projects/<project>`

Fabric Git integration is workspace-level, and workspace folder structure is mirrored to Git and back.  
Important: commit folder changes before updating from Git to avoid workspace folder structure being overwritten.

## Pre-reqs
- GitHub repo exists and contains `projects/<project>` folders (folders appear once items exist)
- A GitHub fine-grained token with **Contents: read and write** for this repo

## Steps (repeat for each workspace)
1. Create workspace (example: `WS - RTI`)
2. Workspace settings → Git integration → select **GitHub**
3. Choose:
   - Repo: `<org>/<repo>`
   - Branch: `main`
   - Folder: `projects/rti`
4. Click **Connect and sync**

### Initial Sync behavior
- If workspace or Git folder is empty, Fabric copies content from the non-empty side.
- If both have content, choose the sync direction.

## Folder structure safety
If the workspace has folders but Git doesn’t, Fabric treats it as a difference.
Commit folder changes before updating from Git.

## Recommended mapping
- WS - Git-Essentials → `projects/git-essentials`
- WS - Copilot → `projects/copilot`
- WS - Data Factory → `projects/data-factory`
- WS - RTI → `projects/rti`
- WS - Kusto DB → `projects/kusto-db`