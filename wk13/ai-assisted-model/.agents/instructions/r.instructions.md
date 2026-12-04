---
applyTo: "**/*.R,**/*.r,**/*.Rmd,**/*.qmd"
---

# R coding conventions

Start every new R file with the metadata header defined in the `r-file-header` skill (`.github/skills/r-file-header/SKILL.md`).

## Files and directories: use `fs`

Use `fs` for all path, file and directory operations. Don't use the base R equivalents.

| Task | Use | Not |
|------------------------|------------------------|------------------------|
| Build paths | `fs::path("a", "b", ext = "csv")` | `file.path()`, `paste0()` |
| Create directories | `fs::dir_create()` (creates parents, no error if it already exists) | `dir.create()` |
| Check existence | `fs::file_exists()`, `fs::dir_exists()` | `file.exists()`, `dir.exists()` |
| List files | `fs::dir_ls(path, glob = "*.csv")` | `list.files()` |
| Copy, move, delete | `fs::file_copy()`, `fs::file_move()`, `fs::file_delete()`, `fs::dir_delete()` | `file.copy()`, `file.rename()`, `unlink()` |
| Path parts | `fs::path_file()`, `fs::path_dir()`, `fs::path_ext()`, `fs::path_ext_remove()`, `fs::path_ext_set()` | `basename()`, `dirname()`, `tools::file_ext()` |
| Temporary files | `fs::file_temp()`, `fs::path_temp()` | `tempfile()`, `tempdir()` |

-   Write paths relative to the project root. Scripts run from the root (`rig run --rscript scripts/...`). Don't use `setwd()`.
-   Define output directories once at the top of a script and create them with `fs::dir_create()`.

## Style: tidyverse

-   Follow the [tidyverse style guide](https://style.tidyverse.org/): snake_case names, two-space indent, `<-` for assignment, spaces around operators, lines under 80 characters.
-   Use the native pipe `|>`, not `%>%`.
-   Use anonymous functions as `\(x)`, not `function(x)` or `~ .x` lambdas.
-   Manipulate data with dplyr and tidyr verbs (`mutate()`, `filter()`, `summarise(.by = )`, `pivot_longer()`). Don't use base subsetting such as `df[df$x > 1, ]`, `aggregate()` or `apply()`.
-   Iterate with purrr (`map()`, `map_dbl()`, `list_rbind()`), not `for` loops or `lapply()`/`sapply()`.
-   Read and write data with readr (`read_csv()`, `write_csv()`), not `read.csv()`/`write.csv()`.
-   Handle strings with stringr (`str_detect()`, `str_glue()`) and factors with forcats.
-   Use tibbles, not `data.frame()`.
-   Keep table and figure generation in separate scripts named `t-*.R` and `g-*.R`, respectively; share analysis code where needed.
-   Build tables with pmtables (`pt_cont_long()`, `pt_data_inventory()`, `stable()`). Save them with `stable_save()` (`.tex`) and preview with `st2pdf()`.
-   Build plots with pmplots (`dv_time()`, `cont_cont()`, `cont_hist()`), using `yspec::axis_col_labs()` for axis labels. Fall back to ggplot2 for anything pmplots doesn't cover. Combine plots with patchwork.
-   Save figures with `mrggsave::mrggsave()`, not `ggsave()`. Set `options(mrg.script = "<file>.R", mrggsave.dir = <dir>)` at the top of the script.
-   Load packages with `library()` at the top of the script. Call rarely used packages with `pkg::fun()`.

## Console output: `cli`

Use `cli` for all user-facing messages. Don't use `print()`, `cat()`, `message()`, `warning()` or `stop()`.

| Purpose                 | Use                                          |
|-------------------------|----------------------------------------------|
| Section headings        | `cli::cli_h1()`, `cli::cli_h2()`             |
| Information or progress | `cli::cli_alert_info()`, `cli::cli_inform()` |
| Success                 | `cli::cli_alert_success()`                   |
| Warnings                | `cli::cli_warn()`                            |
| Errors                  | `cli::cli_abort()`                           |
| Lists                   | `cli::cli_ul()`, `cli::cli_bullets()`        |

-   Use cli inline markup with glue interpolation: `{.file {path}}`, `{.path {dir}}`, `{.val {x}}`, `{.var {col}}`, `{.fn fun}`, and `{n} subject{?s}` for pluralisation.
-   Validate inputs and preconditions with `if (...) cli::cli_abort(...)`, not `stopifnot()`.
-   To show a tibble in the console, print it explicitly with `print()` after a `cli` heading. Data objects are the only exception to the no-`print()` rule.

## Example

``` r
library(tidyverse)

if (!fs::file_exists("rproj.toml")) {
  cli::cli_abort("Run this script from the project root.")
}

out_dir <- fs::path("scripts", "eda", "tables")
fs::dir_create(out_dir)

data <- read_csv(fs::path("data", "xyz222-pk.csv"), show_col_types = FALSE)
cli::cli_alert_info(
  "Read {nrow(data)} record{?s} for {n_distinct(data$ID)} subject{?s}."
)

summary_tbl <- data |>
  filter(EVID == 0) |>
  summarise(cmax = max(DV), .by = ID)

out_file <- fs::path(out_dir, "cmax", ext = "csv")
write_csv(summary_tbl, out_file)
cli::cli_alert_success("Wrote {.file {out_file}}.")
```
