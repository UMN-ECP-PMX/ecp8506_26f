# Copilot Instructions

This repository is an R project (pharmacometrics: `PKNCA` for non-compartmental analysis, `nlmixr2` for population PK/PD modelling). It currently contains only environment scaffolding managed by [rig](https://github.com/r-lib/rig); there are no tests or lint configs yet.

## Environment

- Requires R >= 4.5. Dependencies are declared in `rproj.toml` (`[dependencies]`) and pinned in `rproj.lock`.
- Project library lives in `.rvenv/` (git-ignored, machine-specific, safe to delete and rebuild). The committed `rvenv` shim package is in `.rvenvlib/`.
- Install packages only with `rig proj add <package_name>`, and always run `rig proj sync` after each installation. Never use `install.packages()` or edit `rproj.toml` by hand to add packages.
- Restore the library on a fresh checkout with `rig proj sync`.
- Start R from the project root (or a subdirectory) so `.Renviron` is picked up. `R --vanilla` ignores `.Renviron`, so the project library won't be found — don't use it.

## Conventions

- Put all R programs/scripts in `scripts/`. Put all deliverables (reports, tables, figures, datasets for hand-off, etc.) in `deliv/`. Create these folders if missing, and don't place scripts or deliverables in the project root.
- `.Renviron` lines between `# rig rvenv start` / `# rig rvenv end` (and the matching block in `.gitignore`) are rewritten by rig; put custom settings outside those markers. Never set `R_LIBS_USER` or `R_DEFAULT_PACKAGES` after that block — it breaks the project setup.
- `.Renviron` is committed, so keep paths in it relative.
