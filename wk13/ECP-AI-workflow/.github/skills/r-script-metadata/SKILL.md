---
name: r-script-metadata
description: Add a metadata header (project, path, author, date created) to every R program generated or edited in this project. Use whenever you create a new .R file, or when asked to add/update/check metadata on R scripts.
---

# R script metadata

Every R program created in this project must begin with this header as its first lines:

```r
# ------------------------------------------------------------------
# Project:  <project name>
# Path:     <path of the script relative to the project root>
# Author:   <author>
# Created:  <YYYY-MM-DD>
# ------------------------------------------------------------------
```

## Field rules

- **Project**: `name` under `[project]` in `rproj.toml` (fallback: project root folder name).
- **Path**: path relative to the project root, e.g. `scripts/g-dv-time.R`.
- **Author**: `git config user.name`; if unset, the `$USER` full name (GECOS field); if still unknown, ask the user.
- **Created**: the date the file was first generated, ISO format. Never change it on later edits.

## Workflow

1. When writing a new R program, include the header at the top (before `library()` calls).
2. For existing scripts that lack a header, or to verify a project, run from the project root:

   ```sh
   Rscript .github/skills/r-script-metadata/add-metadata.R            # all scripts/*.R
   Rscript .github/skills/r-script-metadata/add-metadata.R scripts/g-x.R
   ```

   The helper is idempotent: files that already have a `# Project:` header are skipped, so existing
   `Created` dates are preserved. For files without a header, `Created` uses the file's modification time.
3. Scripts go in `scripts/`, per the project conventions.
