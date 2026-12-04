# Copilot Instructions

R project for pharmacometric modelling (mrgsolve simulation, PKNCA non-compartmental analysis, tidyverse). It has no tests or linter config. The environment is managed by [rig](https://github.com/r-lib/rig) (`rproj.toml`).

## Layout

- `data/xyz222-pk.csv`: PK analysis data set. Its yspec data specification is `data/spec/xyz222-pk.yml`. Update the spec when the data columns change.
- `scripts/eda/eda-pk.R`: EDA script. It checks the data against the spec and writes pmtables tables (`.tex`, `.pdf`) to `scripts/eda/tables/` and pmplots figures saved with mrggsave (`.pdf`, `.png`) to `scripts/eda/figures/`. Run it from the project root with `rig run --rscript scripts/eda/eda-pk.R`.
- NCA scripts in `scripts/nca/`: `nca-data.R` provides the shared PKNCA analysis; `t-nca-pk.R` generates parameter tables; `g-nca-pk.R` generates lambda-z fit figures; `nca-pk.R` runs all three stages. Run the combined workflow with `rig run --rscript scripts/nca/nca-pk.R`, or run either output script independently. Tables go to `scripts/nca/tables/`, figures to `scripts/nca/figures/`, and raw PKNCA results to `scripts/nca/output/nca-parameters.csv`. Table PDF previews use a 9-inch text width with 1 cm vertical and 0.7 cm horizontal border. BLQ concentration records are set to zero for NCA. Subjects with AUC extrapolated > 20%, adjusted R-squared < 0.9, or span ratio < 2 (or unavailable) are flagged, not excluded. PKNCA unit conversion needs the `units` package.

## R conventions

R code conventions are in `.github/instructions/r.instructions.md`: `fs` for files and directories, tidyverse style, `cli` for console output, and pmtables/pmplots/mrggsave for outputs. Keep table and figure generation in separate `t-*.R` and `g-*.R` scripts, with shared analysis code factored separately. New R files start with the header from the `r-file-header` skill.

## Environment

- Requires R >= 4.5. Dependencies are declared in `rproj.toml` (`mrgsolve`, `PKNCA`, `tidyverse`, `patchwork`, `yspec`, `fs`, `cli`, `pmtables`, `pmplots`, `mrggsave`, `units`). `yspec`, `pmtables`, `pmplots` and `mrggsave` come from the MPN snapshot repository declared in `rproj.toml`, not CRAN.
- Packages are installed into the project-local library `.rvenv/` (git-ignored, machine-specific, safe to delete). Rebuild it with `rig proj sync`.
- `.Renviron` sets `R_LIBS_USER=.rvenvlib` and `R_DEFAULT_PACKAGES=rvenv,...`. `.rvenvlib` holds the committed `rvenv` shim package, which points R at `.rvenv`.
  - Don't edit the block between `# rig rvenv start` and `# rig rvenv end` in `.Renviron` or `.gitignore`. rig rewrites it. Put custom settings outside it, and never set `R_LIBS_USER` or `R_DEFAULT_PACKAGES` after it.
  - `R --vanilla` ignores `.Renviron`, so the project library won't load. Run `rig run --rscript script.R` or `rig run` without `--vanilla`, from the project root or a subdirectory.
- Add new dependencies to `[dependencies]` in `rproj.toml` by running `rig proj add <package_name>`, then run `rig proj sync`. Don't use `install.packages()` ad hoc.
