<#
.SYNOPSIS
  Clone a GitHub repo and check out only one project folder using sparse checkout.

.PARAMETER RepoUrl
  The repo URL (e.g., https://github.com/org/repo.git)

.PARAMETER Project
  The project folder name under /projects (e.g., rti, copilot, data-factory)

.PARAMETER Directory
  Optional local directory name (defaults to repo name + "-" + project)
#>

param(
  [Parameter(Mandatory=$true)][string]$RepoUrl,
  [Parameter(Mandatory=$true)][string]$Project,
  [Parameter(Mandatory=$false)][string]$Directory = ""
)

# Derive a default directory name
if ([string]::IsNullOrWhiteSpace($Directory)) {
  $repoName = ($RepoUrl.Split('/')[-1]).Replace('.git','')
  $Directory = "$repoName-$Project"
}

Write-Host "Cloning (no checkout) into $Directory ..."
git clone --no-checkout $RepoUrl $Directory
cd $Directory

Write-Host "Enabling sparse checkout..."
git sparse-checkout init --cone

Write-Host "Setting sparse paths to projects/$Project ..."
git sparse-checkout set "projects/$Project"

Write-Host "Checking out main..."
git checkout main

Write-Host "Done. Working tree contains only projects/$Project"