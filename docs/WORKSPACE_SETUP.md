
---

## 2) `.github/CODEOWNERS`

> Put this file on the **default branch (`main`)**. GitHub reads CODEOWNERS from `.github/`, repo root, or `docs/` (in that order). [4](https://microsoft.sharepoint-df.com/teams/OfficeMonoRepoTraining/SitePages/Introduction--I'm-New-to-Git-and-Azure-DevOps.aspx?web=1)

```text
# CODEOWNERS
# Format: <pattern> <owner1> <owner2>
# Owners can be users (@username) or teams (@org/team)

# Default owners (optional)
* @org/platform-owners

# Project folder ownership boundaries
/projects/git-essentials/ @org/git-essentials-owners
/projects/copilot/        @org/copilot-owners
/projects/data-factory/   @org/data-factory-owners
/projects/rti/            @org/rti-owners
/projects/kusto-db/       @org/kusto-db-owners

# Shared area ownership (optional)
#/shared/                 @org/platform-owners

# GitHub workflow / repo admin ownership (optional)
#/.github/                @org/devops-owners