---
name: r-file-header
description: Add a standard metadata header to the top of every new R script (.R, .Rmd, .qmd) in this project. The header records the file name, purpose, author, date, source directory, input data with its yspec spec, outputs and how to run the file. Use when creating any R file, or when asked to add or refresh the header on an existing R file.
---

# R file header

Every R file created in this project must start with the metadata header below. 
Write the header before any code, including `library()` calls.

## Steps

1. **Author.** Run `git config user.name`. If it's empty, use the full name from `getent passwd "$USER" | cut -d: -f5`, then `$USER`. Never invent a name.
2. **Date.** Use today's date in `YYYY-MM-DD` format. On an existing file, keep `Created` and set `Modified` to today.
3. **Source directory.** Use the file's directory relative to the project root (the folder containing `rproj.toml`), for example `scripts/eda`. Never use an absolute path.
4. **Data.** List every data file the script reads, with its relative path, and its yspec spec from `data/spec/` if one exists. Describe the data in one line, for example the study, design and number of subjects. Write `None` if the script reads no data.
5. **Outputs.** List the output directories or files the script writes. Write `None` if it writes nothing.
6. **Purpose.** Write one or two sentences on what the script does and why.
7. **Run.** Give the command to run the script from the project root: `rig run --rscript <path>`.
8. Fill in every field. Don't leave a `<placeholder>` in the file.

## Template for `.R` files

```r
# ------------------------------------------------------------------------------
# File:        <file name, e.g. eda-pk.R>
# Project:     ai-assisted-model
# Purpose:     <one or two sentences>
# Author:      <author>
# Created:     <YYYY-MM-DD>
# Modified:    <YYYY-MM-DD>
# Source dir:  <relative directory, e.g. scripts/eda>
# Data:        <relative data path>
#                - Spec: <relative yspec path, or "none">
#                - Description: <one-line description of the data>
# Outputs:     <relative output paths, or "None">
# Run:         rig run --rscript <relative file path>
# R:           >= 4.5; packages managed by rig (rproj.toml)
# ------------------------------------------------------------------------------
```

List more than one data file or output as further indented `-` lines under the field.

## `.Rmd` and `.qmd` files

Put the same fields in the YAML front matter. Use `title`, `author` and `date`, and add the rest under a `params` or a top-level `metadata` key:

```yaml
---
title: "<title>"
author: "<author>"
date: "<YYYY-MM-DD>"
metadata:
  file: <file name>
  project: ai-assisted-model
  purpose: <one or two sentences>
  modified: <YYYY-MM-DD>
  source_dir: <relative directory>
  data:
    - path: <relative data path>
      spec: <relative yspec path, or none>
      description: <one-line description>
  outputs:
    - <relative output path>
---
```

## Example

```r
# ------------------------------------------------------------------------------
# File:        eda-pk.R
# Project:     <project-name> 
# Purpose:     Exploratory analysis of the XYZ222 PK data set. 
#              
# Author:      Mutaz Jaber
# Created:     2026-12-03
# Modified:    2026-12-03
# Source dir:  scripts/eda
# Data:          - Path: data/xyz222-pk.csv
#                - Spec: data/spec/xyz222-pk.yml
#                - Description: single oral dose PK, 12 subjects, 144 records
# Outputs:     deliv/eda/tables/ (.tex, .pdf)
#              deliv/eda/figures/ (.pdf, .png)
# Run:         rig run --rscript scripts/eda/eda-pk.R
# R:           >= 4.5; packages managed by rig (rproj.toml)
# ------------------------------------------------------------------------------
```
